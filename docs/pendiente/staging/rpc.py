# Copyright (C) 2026 Seges
# License AGPL-3.0 or later (https://www.gnu.org/licenses/agpl-3.0)
"""JSON-RPC de t8 PARTE=sinmodelo y de t8b (función ``llamar`` de comun.sh).

``python3 -I rpc.py cuerpo``: escribe el cuerpo de ``/web/dataset/call_kw`` con
``RPC_MODELO``, ``RPC_METODO``, ``RPC_ARGS`` y ``RPC_KWARGS`` (JSON). La cadena
``@ARCHIVO@`` se sustituye por el archivo de importación en base64, que se arma
aquí según ``RPC_ARCHIVO`` (los valores llegan por el entorno, nunca por argv):

- ``usuario``: ``[{"login": RPC_LOGIN, "last_mcp_client_label": …,
  "is_ai_external_url": RPC_FLAG == "1"}]``; la etiqueta llega en ``RPC_ETIQ``
  con un prefijo: ``N`` = nula, ``S<texto>`` = ese texto;
- ``proveedor``: ``[{"name": RPC_NOMBRE, "temperature": float(RPC_TEMP)}]``;
- ``roto``: un texto que no es JSON ni ZIP.

``python3 -I rpc.py resumen <tipo>``: lee la respuesta por la entrada estándar
y escribe una línea sin valores de la copia:

- ``OK|id|<id>``, ``OK|ids|<ids>``, ``OK|dict|<n claves>``, ``OK|bool|<True/False>``;
- ``OK|accion|<type>|<res_model>|<res_id>|<form_view_ref>``;
- ``OK|vista|<arch si/no>|<etiqueta raíz>|<clase de la pantalla>``;
- ``OK|lectura|<n>|<creados>|<actualizados>|<saltados>|<errores vacío/no vacío>``;
- ``EXC|<excepción>|<1.ª línea del mensaje, 160 caracteres>``; ``ERR|<motivo>``.
"""

import base64
import json
import os
import sys
import xml.etree.ElementTree as ET

PANTALLAS = ("o_pns_import_preview", "o_pns_op_result")


def archivo():
    tipo = os.environ.get("RPC_ARCHIVO", "")
    if tipo == "usuario":
        etiq = os.environ["RPC_ETIQ"]
        fila = {
            "login": os.environ["RPC_LOGIN"],
            "last_mcp_client_label": None if etiq.startswith("N") else etiq[1:],
            "is_ai_external_url": os.environ["RPC_FLAG"] == "1",
        }
        datos = json.dumps([fila]).encode()
    elif tipo == "proveedor":
        fila = {"name": os.environ["RPC_NOMBRE"], "temperature": float(os.environ["RPC_TEMP"])}
        datos = json.dumps([fila]).encode()
    elif tipo == "roto":
        datos = b"seges_stg t8b: esto no es JSON ni un ZIP\n"
    else:
        raise SystemExit("RPC_ARCHIVO desconocido: " + tipo)
    return base64.b64encode(datos).decode()


def poner(valor, b64):
    if valor == "@ARCHIVO@":
        return b64()
    if isinstance(valor, list):
        return [poner(v, b64) for v in valor]
    if isinstance(valor, dict):
        return {k: poner(v, b64) for k, v in valor.items()}
    return valor


def cuerpo():
    cache = {}

    def b64():
        if "x" not in cache:
            cache["x"] = archivo()
        return cache["x"]

    args = poner(json.loads(os.environ.get("RPC_ARGS") or "[]"), b64)
    kwargs = poner(json.loads(os.environ.get("RPC_KWARGS") or "{}"), b64)
    print(json.dumps({
        "jsonrpc": "2.0", "method": "call", "id": 1,
        "params": {"model": os.environ["RPC_MODELO"], "method": os.environ["RPC_METODO"],
                   "args": args, "kwargs": kwargs},
    }))


def vacio(valor):
    return "vacío" if valor in (None, False, "", [], {}) else "no vacío"


def resumen(tipo):
    try:
        resp = json.loads(sys.stdin.read() or "null")
    except ValueError:
        return "ERR|respuesta no JSON"
    if not isinstance(resp, dict):
        return "ERR|respuesta vacía"
    if resp.get("error"):
        data = resp["error"].get("data") or {}
        nombre = (data.get("name") or resp["error"].get("message") or "?").split(".")[-1]
        texto = (data.get("message") or "").strip().splitlines()
        return "EXC|%s|%s" % (nombre, (texto[0] if texto else "")[:160].replace("|", "/"))
    r = resp.get("result")
    if tipo == "id":
        n = r[0] if isinstance(r, list) and len(r) == 1 else r
        return "OK|id|%s" % n if isinstance(n, int) else "ERR|id inesperado"
    if tipo == "ids":
        ids = sorted(x["id"] if isinstance(x, dict) else x for x in (r or []))
        return "OK|ids|" + ",".join(str(i) for i in ids)
    if tipo == "claves":
        return "OK|dict|%s" % len(r) if isinstance(r, dict) else "ERR|no es un dict"
    if tipo == "bool":
        return "OK|bool|%s" % bool(r)
    if tipo == "accion":
        if not isinstance(r, dict):
            return "ERR|no es una acción"
        ctx = r.get("context") or {}
        return "OK|accion|%s|%s|%s|%s" % (r.get("type"), r.get("res_model"), r.get("res_id"),
                                          ctx.get("form_view_ref") or "-")
    if tipo == "vista":
        arch = (((r or {}).get("views") or {}).get("form") or {}).get("arch") or ""
        if not arch:
            return "OK|vista|no|-|-"
        raiz = ET.fromstring(arch)
        clases = (raiz.get("class") or "").split()
        clase = next((c for c in clases if c in PANTALLAS), "otra")
        return "OK|vista|si|%s|%s" % (raiz.tag, clase)
    if tipo == "lectura":
        filas = r or []
        f = filas[0] if filas else {}
        return "OK|lectura|%s|%s|%s|%s|%s" % (
            len(filas), f.get("result_created"), f.get("result_updated"),
            f.get("result_skipped"), vacio(f.get("result_errors")))
    return "OK|%s" % type(r).__name__


if __name__ == "__main__":
    if sys.argv[1:2] == ["cuerpo"]:
        cuerpo()
    elif sys.argv[1:2] == ["resumen"]:
        print(resumen(sys.argv[2] if len(sys.argv) > 2 else ""))
    else:
        raise SystemExit("uso: rpc.py cuerpo | resumen <tipo>")
