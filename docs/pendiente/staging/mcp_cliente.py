#!/usr/bin/env python3
# Copyright (C) 2026 Seges
# License AGPL-3.0 or later (https://www.gnu.org/licenses/agpl-3.0)
"""Cliente MCP de la réplica para S-20 (SSE) y el paso 4 de S-19 (Streamable HTTP, sin Origin).

Se lanza desde la copia de las tandas ($STG_TRABAJO/tandas), con la contraseña sin eco:

    python3 -I mcp_cliente.py            # MODO=sse (por defecto): S-20, cliente SSE real
    MODO=http python3 -I mcp_cliente.py  # S-19, paso 4: cliente sin Origin por POST /mcp
    CLAVE_VACIA=1 [MODO=…] python3 -I mcp_cliente.py   # prueba sin clave: espera 401, sin #RES

Cada modo: initialize, notifications/initialized, tools/list y tools/call de relaxaicode con
``result = 1 + 1`` (Python en Odoo con rollback; no llama al proveedor de IA). En sse: GET /mcp/sse,
evento ``endpoint`` (JSON {"url": …}, el formato del fabricante desde R17, o texto), misma procedencia
y ruta /mcp/message o /mcp/<agente>/message (session_store.py:130-133: sin agente en la ruta, el de
/mcp es pns_ai_mcp); las peticiones van por POST a esa URL (202) y las respuestas llegan por el flujo,
que se cierra al final. La clave (cabecera X-MCP-API-Key, main.py:449) se pide con getpass y solo
vive en memoria: ni argv, ni entorno, ni archivos, ni procesos hijos. En pantalla y en la salida
(salidas/tmcp-<modo>-<fecha>.txt, con su huella en indice.txt): códigos HTTP, recuentos, booleanos y
una línea #RES por modo; nunca la clave, la URL de mensajes (lleva el id de sesión) ni los cuerpos.
Sin dependencias nuevas: biblioteca estándar y requests del sistema.
"""

import getpass
import hashlib
import json
import os
import queue
import re
import socket
import sys
import threading
import time
import warnings
from datetime import datetime, timezone
from urllib.parse import parse_qs, urljoin, urlsplit

warnings.filterwarnings("ignore")  # RequestsDependencyWarning de las versiones del sistema
import requests  # noqa: E402

TANDAS = os.path.dirname(os.path.abspath(__file__))
AGENTE = "seges_stg_mcp_cliente"
CODIGO = "result = 1 + 1"
ESPERA = 60  # segundos para cada respuesta
F = 0
LINEAS = []


def sal(texto=""):
    print(texto, flush=True)
    LINEAS.append(texto)


def ok(etiq):
    sal("OK      " + etiq)


def info(texto):
    sal("INFO    " + texto)


def falla(texto):
    global F
    F += 1
    sal("FALLO   " + texto)


def chk(etiq, obtenido, esperado):
    if obtenido == esperado:
        ok(etiq)
    else:
        falla("%s: esperado [%s], obtenido [%s]" % (etiq, esperado, obtenido))
    return obtenido == esperado


class Corte(Exception):
    pass


def corte(que):
    if F:
        raise Corte(que)


# --- parámetros: stg.env (solo las variables que hacen falta) y huellas de las tandas ---
def leer_env(ruta):
    vals = {"HOME": os.path.expanduser("~")}
    sust = re.compile(r"\$\{?([A-Za-z_][A-Za-z0-9_]*)\}?")
    with open(ruta, encoding="utf-8") as f:
        for linea in f:
            m = re.match(r"^([A-Z_][A-Z0-9_]*)=(.*)$", linea.strip())
            if not m:
                continue
            v = m.group(2).strip()
            if len(v) >= 2 and v[0] == v[-1] and v[0] in "\"'":
                v = v[1:-1]
            vals[m.group(1)] = sust.sub(lambda x: vals.get(x.group(1), ""), v)
    return vals


def huellas_mal():
    malas = 0
    with open(os.path.join(TANDAS, "huellas.txt"), encoding="utf-8") as f:
        for linea in f:
            partes = linea.rstrip("\n").split("  ", 1)
            if len(partes) != 2:
                continue
            try:
                with open(os.path.join(TANDAS, partes[1]), "rb") as g:
                    h = hashlib.sha256(g.read()).hexdigest()
            except OSError:
                h = ""
            malas += h != partes[0]
    return malas


# --- utilidades HTTP (sin valores en pantalla) ---
def acao(resp):
    """Cabeceras Access-Control-Allow-Origin: número y si la única es «*» (sin Origin)."""
    vals = resp.raw.headers.getlist("Access-Control-Allow-Origin") if resp.raw is not None else []
    return len(vals), (len(vals) == 1 and vals[0].strip() == "*")


def cuerpo_jsonrpc(resp):
    """El objeto JSON-RPC de una respuesta en JSON o en SSE (primera línea data:); None si no hay."""
    tipo = resp.headers.get("Content-Type", "")
    texto = resp.text or ""
    if tipo.startswith("text/event-stream"):
        for linea in texto.splitlines():
            if linea.startswith("data:"):
                texto = linea[5:].strip()
                break
    try:
        return json.loads(texto)
    except ValueError:
        return None


def tiene_dos(valor):
    """True si el resultado lleva el 2 de «1 + 1» (en un JSON o como número suelto en el texto)."""
    if isinstance(valor, bool):
        return False
    if isinstance(valor, (int, float)):
        return valor == 2
    if isinstance(valor, str):
        try:
            return tiene_dos(json.loads(valor))
        except ValueError:
            return re.search(r"(?<![\d.])2(?![\d.])", valor) is not None
    if isinstance(valor, dict):
        return any(tiene_dos(v) for v in valor.values())
    if isinstance(valor, list):
        return any(tiene_dos(v) for v in valor)
    return False


def error_en_contenido(result):
    """isError o un JSON con "error": true en el texto (main.py:1301-1315)."""
    if not isinstance(result, dict):
        return True
    if result.get("isError"):
        return True
    for item in result.get("content") or []:
        if isinstance(item, dict) and item.get("type") == "text":
            try:
                d = json.loads(item.get("text") or "")
            except ValueError:
                continue
            if isinstance(d, dict) and (d.get("error") is True or d.get("success") is False):
                return True
    return False


def revisar_respuestas(r_init, r_list, r_call):
    """Comprobaciones comunes de initialize, tools/list y tools/call. Devuelve el nº de herramientas."""
    res = (r_init or {}).get("result") or {}
    chk("initialize: result con serverInfo", bool(res.get("serverInfo")), True)
    chk("initialize: sin error", "error" in (r_init or {"error": 1}), False)
    tools = ((r_list or {}).get("result") or {}).get("tools") or []
    nombres = sorted(t.get("name", "?") for t in tools if isinstance(t, dict))
    info("tools/list: %d herramientas (%s)" % (len(nombres), ", ".join(nombres) or "ninguna"))
    chk("tools/list: relaxaicode visible", "relaxaicode" in nombres, True)
    rc = (r_call or {}).get("result")
    chk("tools/call relaxaicode: sin error (isError ni «error»: true)", error_en_contenido(rc), False)
    chk("tools/call relaxaicode: resultado 2", tiene_dos(rc), True)
    return len(nombres)


def peticion(metodo, ident, params):
    d = {"jsonrpc": "2.0", "method": metodo, "params": params}
    if ident is not None:
        d["id"] = ident
    return d


def p_initialize(version):
    return {"protocolVersion": version, "capabilities": {},
            "clientInfo": {"name": AGENTE, "version": "1"}}


P_CALL = {"name": "relaxaicode", "arguments": {"code": CODIGO}}


# --- MODO=http: POST /mcp (Streamable HTTP, era «legacy» 2025-06-18), sin Origin ---
def modo_http(base, clave, prueba):
    url = base + "/mcp"
    ver = "2025-06-18"
    cab = {"Content-Type": "application/json", "Accept": "application/json, text/event-stream",
           "X-MCP-API-Key": clave, "X-MCP-Agent": AGENTE}
    s = requests.Session()
    s.trust_env = False  # sin proxies ni .netrc del entorno
    sal("== 3. POST /mcp (sin Origin)")
    r = s.post(url, headers=cab, json=peticion("initialize", 1, p_initialize(ver)), timeout=ESPERA)
    n, estrella = acao(r)
    info("initialize: HTTP %d" % r.status_code)
    chk("Access-Control-Allow-Origin: una sola, «*» (cliente sin Origin)", (n, estrella), (1, True))
    if prueba:
        chk("sin clave: HTTP 401", r.status_code, 401)
        return None
    chk("initialize: HTTP 200", r.status_code, 200)
    corte("initialize")
    r_init = cuerpo_jsonrpc(r)
    sid = r.headers.get("Mcp-Session-Id")
    info("Mcp-Session-Id recibido: %s" % ("si" if sid else "no"))
    cab["MCP-Protocol-Version"] = ver
    if sid:
        cab["Mcp-Session-Id"] = sid
    r = s.post(url, headers=cab, json=peticion("notifications/initialized", None, {}), timeout=ESPERA)
    chk("notifications/initialized: HTTP 202", r.status_code, 202)
    r = s.post(url, headers=cab, json=peticion("tools/list", 2, {}), timeout=ESPERA)
    chk("tools/list: HTTP 200", r.status_code, 200)
    r_list = cuerpo_jsonrpc(r)
    r = s.post(url, headers=cab, json=peticion("tools/call", 3, P_CALL), timeout=ESPERA)
    chk("tools/call: HTTP 200", r.status_code, 200)
    r_call = cuerpo_jsonrpc(r)
    s.close()
    sal("== 4. Respuestas")
    nt = revisar_respuestas(r_init, r_list, r_call)
    return "http (POST /mcp, sin Origin): ACAO 1 (*); initialize 200, initialized 202, " \
           "tools/list %d, tools/call relaxaicode = 2" % nt


# --- MODO=sse: GET /mcp/sse + POST a la URL del evento endpoint ---
def lector(resp, cola):
    """Hilo: eventos SSE del flujo a la cola (tipo, data); None al acabar."""
    evento, datos = "message", []
    try:
        for crudo in resp.iter_lines(chunk_size=1):
            linea = crudo.decode("utf-8", "replace") if isinstance(crudo, bytes) else crudo
            if linea == "":
                if datos:
                    cola.put((evento, "\n".join(datos)))
                evento, datos = "message", []
            elif linea.startswith(":"):
                continue
            elif linea.startswith("event:"):
                evento = linea[6:].strip()
            elif linea.startswith("data:"):
                datos.append(linea[5:].lstrip())
    except Exception:  # el cierre del socket corta la lectura
        pass
    cola.put(None)


def esperar(cola, que, ident=None):
    """El siguiente evento «endpoint» o la respuesta con ese id; cuenta lo demás."""
    fin = time.monotonic() + ESPERA
    while True:
        try:
            e = cola.get(timeout=max(0.1, fin - time.monotonic()))
        except queue.Empty:
            return None
        if e is None:
            return None
        tipo, data = e
        if que == "endpoint" and tipo == "endpoint":
            return data
        if que == "message" and tipo == "message":
            try:
                d = json.loads(data)
            except ValueError:
                continue
            if isinstance(d, dict) and d.get("id") == ident:
                return d
        if time.monotonic() > fin:
            return None


def url_mensajes(base, data):
    """(URL, formato) del evento endpoint: JSON {"url": …} o texto (relativo al de /mcp/sse)."""
    try:
        d = json.loads(data)
        if isinstance(d, dict) and isinstance(d.get("url"), str):
            return urljoin(base + "/mcp/sse", d["url"]), "json"
    except ValueError:
        pass
    return urljoin(base + "/mcp/sse", data.strip()), "texto"


def modo_sse(base, clave, prueba):
    cab_k = {"X-MCP-API-Key": clave, "X-MCP-Agent": AGENTE}
    sal("== 3. GET /mcp/sse (sin Origin)")
    s = requests.Session()
    s.trust_env = False
    resp = s.get(base + "/mcp/sse", headers=dict(cab_k, Accept="text/event-stream"),
                 stream=True, timeout=(10, ESPERA + 30))
    n, estrella = acao(resp)
    info("flujo: HTTP %d" % resp.status_code)
    chk("Access-Control-Allow-Origin: una sola, «*» (cliente sin Origin)", (n, estrella), (1, True))
    if prueba:
        chk("sin clave: HTTP 401", resp.status_code, 401)
        resp.close()
        s.close()
        return None
    chk("flujo: HTTP 200", resp.status_code, 200)
    chk("flujo: text/event-stream",
        resp.headers.get("Content-Type", "").startswith("text/event-stream"), True)
    if F:
        resp.close()
        corte("flujo")
    conn = getattr(resp.raw, "connection", None) or getattr(resp.raw, "_connection", None)
    sock = getattr(conn, "sock", None)
    cola = queue.Queue()
    hilo = threading.Thread(target=lector, args=(resp, cola), daemon=True)
    hilo.start()
    post = requests.Session()
    post.trust_env = False
    try:
        data = esperar(cola, "endpoint")
        chk("evento endpoint recibido", data is not None, True)
        corte("evento endpoint")
        url, formato = url_mensajes(base, data)
        info("formato del evento endpoint: %s" % formato)
        u, b = urlsplit(url), urlsplit(base)
        chk("URL de mensajes: misma procedencia", (u.scheme, u.netloc) == (b.scheme, b.netloc), True)
        m = re.fullmatch(r"/mcp/(?:([A-Za-z0-9_.-]+)/)?message", u.path)
        chk("URL de mensajes: ruta /mcp/message o /mcp/<agente>/message", m is not None, True)
        agente = (m.group(1) if m else None) or "-"
        info("agente en la ruta de mensajes: %s" % agente)
        chk("URL de mensajes: con session", "session" in parse_qs(u.query), True)
        corte("URL de mensajes")
        cab = dict(cab_k, **{"Content-Type": "application/json"})
        sal("== 4. POST a la URL de mensajes (respuestas por el flujo)")
        res = {}
        for ident, metodo, params in ((1, "initialize", p_initialize("2024-11-05")),
                                      (None, "notifications/initialized", {}),
                                      (2, "tools/list", {}), (3, "tools/call", P_CALL)):
            r = post.post(url, headers=cab, json=peticion(metodo, ident, params), timeout=ESPERA)
            chk("%s: HTTP 202" % metodo, r.status_code, 202)
            if ident is not None and r.status_code == 202:
                res[metodo] = esperar(cola, "message", ident)
                chk("%s: respuesta por el flujo" % metodo, res[metodo] is not None, True)
            corte(metodo)
        sal("== 5. Respuestas")
        nt = revisar_respuestas(res.get("initialize"), res.get("tools/list"), res.get("tools/call"))
    finally:
        post.close()
        if sock is not None:
            try:
                sock.shutdown(socket.SHUT_RDWR)
            except OSError:
                pass
        resp.close()
        s.close()
        hilo.join(5)
        sal("== 6. Flujo cerrado (hilo lector terminado: %s)" % ("si" if not hilo.is_alive() else "no"))
    chk("hilo lector terminado", hilo.is_alive(), False)
    return "sse (GET /mcp/sse, sin Origin): ACAO 1 (*); endpoint %s, mismo origen y %s; " \
           "initialize, initialized, tools/list %d y tools/call relaxaicode = 2 por el flujo; " \
           "cerrado" % (formato, u.path, nt)


def guardar(trabajo, nombre):
    salidas = os.path.join(trabajo, "salidas")
    os.makedirs(salidas, mode=0o700, exist_ok=True)
    for _ in range(4):
        ruta = os.path.join(salidas, "%s-%s.txt" % (nombre, datetime.now().strftime("%Y%m%d-%H%M%S")))
        if not os.path.exists(ruta):
            break
        time.sleep(1)
    else:
        print("Ya existe %s: vuelve a lanzarlo" % ruta)
        return
    texto = "\n".join(LINEAS) + "\n"
    fd = os.open(ruta, os.O_WRONLY | os.O_CREAT | os.O_EXCL, 0o600)
    with os.fdopen(fd, "w", encoding="utf-8") as f:
        f.write(texto)
    with open(os.path.join(salidas, "indice.txt"), "a", encoding="utf-8") as f:
        f.write("%s  %s\n" % (hashlib.sha256(texto.encode("utf-8")).hexdigest(),
                              os.path.basename(ruta)))
    print("Guardado en %s" % ruta)


def main():
    modo = os.environ.get("MODO", "sse").strip() or "sse"
    prueba = os.environ.get("CLAVE_VACIA", "").strip() == "1"
    env = leer_env(os.environ.get("STG_ENV") or os.path.join(TANDAS, "stg.env"))
    trabajo, base = env.get("STG_TRABAJO", ""), env.get("STG_URL", "").rstrip("/")
    caso = {"sse": "S-20.cliente", "http": "S-19.cliente"}.get(modo)
    nombre = "tmcp-%s%s" % (modo, "-prueba" if prueba else "")
    sal("#STG tanda=tmcp modo=%s%s fecha=%s url=%s" % (
        modo, " PRUEBA (clave vacía)" if prueba else "",
        datetime.now(timezone.utc).strftime("%Y-%m-%dT%H:%M:%SZ"), base))
    resumen = None
    try:
        sal("== 1. Comprobaciones previas")
        chk("MODO conocido (sse o http)", caso is not None, True)
        chk("lanzado desde $STG_TRABAJO/tandas", TANDAS == os.path.join(trabajo, "tandas"), True)
        chk("huellas de las tandas", huellas_mal(), 0)
        chk("STG_URL local (http://127.0.0.1:…)", base.startswith("http://127.0.0.1:"), True)
        corte("comprobaciones previas")
        sal("== 2. Clave MCP de U")
        if prueba:
            clave = ""
            info("CLAVE_VACIA=1: se envía la cabecera vacía; se espera 401 en la primera petición")
        else:
            clave = getpass.getpass("Clave MCP de seges_stg_u (sin eco): ").strip()
            chk("clave escrita", bool(clave), True)
            corte("clave")
        resumen = (modo_sse if modo == "sse" else modo_http)(base, clave, prueba)
        clave = None
    except Corte as e:
        sal("== tmcp: %d FALLO(S) en «%s». No se ha seguido: revisa la salida." % (F, e))
    except requests.RequestException as e:
        falla("error de red: %s" % type(e).__name__)
    if not prueba and caso and resumen is not None:
        sal("#RES|%s|%s|%s" % (caso, "OK" if F == 0 else "FALLA", resumen))
    elif not prueba and caso and F:
        sal("#RES|%s|FALLA|%s: ver la salida" % (caso, modo))
    if F == 0:
        sal("== tmcp: TODO OK.%s" % (" Prueba sin clave: 401 y salida limpia." if prueba
                                     else " Pasa la línea #RES al documento (te_traer.sh)."))
    else:
        sal("== tmcp: %d FALLO(S). No sigas: revisa la salida." % F)
    if trabajo and os.path.isdir(trabajo):
        guardar(trabajo, nombre)
    return 0 if F == 0 else 1


if __name__ == "__main__":
    sys.exit(main())
