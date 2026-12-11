#!/usr/bin/env bash
# t10_paginas.sh (instancia): páginas del lienzo por HTTP, sin Gemini. PARTE=s36 (contacto hostil),
# PARTE=s34 (páginas compartidas) o PARTE=s35 (CSP del lienzo). Sin CONFIRMAR, siempre modo de prueba
# (solo lectura, sin HTTP).
#
# PARTE=s35 (parche 27, F1). La parte HTTP de S-35, sobre páginas que ya existen (decisión de Sergio,
#   11/12/2026: 0 peticiones; el recurso externo se inyecta desde la consola en Chrome). Variables:
#   SESIONES (9,28,33: lienzos de U), PAGINA (1: la compartida de B3, lectora NOAI) y FOTOS (28: la
#   sesión que debe conservar al menos una data:image).
#   sin CONFIRMAR: SELECT en solo lectura (sesiones de U con diseño, la página, su dueño y su lector,
#     data:image y referencias http(s):// de cada diseño, write_date = create_date) y el plan.
#   CONFIRMAR=1 PASO=csp: U, GET de /chatboo/canvas/<s> y /chatboo/canvas/<s>/download de cada sesión
#     y de /chatboo/page/<PAGINA> y su descarga; NOAI, GET de /chatboo/page/<PAGINA> y su descarga.
#     En cada respuesta: 200; en /canvas y /page, la cabecera Content-Security-Policy (y que es la
#     _PAGE_CSP del controlador) y el srcdoc empieza por _CSP_PREFIX de chatboo_canvas.py; en las
#     descargas, el cuerpo empieza por ese prefijo y hay Content-Disposition; la meta lleva
#     default-src 'none', img-src data: y connect-src 'none'; FOTOS conserva su data:image. Los dos
#     valores se leen del código montado (addons/pns/<pns_actual>). No escribe en la BD (salvo el
#     registro de inicio de sesión): log de los GET y los mismos SELECT antes y después.
#
# PARTE=s34 (parche 28, D1). Dos copias A y B del lienzo de la sesión S34_SESION (28, de S-33),
#   compartidas por U con NOAI; la página 1 de B3 solo se lee (no cambia):
#   CONFIRMAR=1 PASO=compartir: [ESCRIBE] U, 2 × POST /chatboo/canvas/<sesión>/share con NOAI:
#     chatboo_canvas_page (2), sus lectores, el mensaje a la bandeja de NOAI (2) y bus_bus (2).
#   CONFIRMAR=1 PASO=ver A=<id> B=<id>: NOAI lee A (sin el panel de compartir), U lee A (con él),
#     U2 no (404); search_read de NOAI y de U2. No escribe.
#   CONFIRMAR=1 PASO=aia A=<id> B=<id>: AIA ve 1, A y B y abre A; en B, write del nombre (el mismo) y
#     action_unshare: AccessError y B sin cambios; [ESCRIBE] unlink de A (AI admin).
#   CONFIRMAR=1 PASO=limpiar B=<id> [A=<id>]: [ESCRIBE] U borra B (y A si quedó); queda solo la 1.
#   Si un paso falla a medias, dice qué páginas quedan por limpiar (ids).
#
# PARTE=s36 (parche 29, 6c): el turno del modelo y mirar si salta el alert los hace Sergio en la
#   interfaz (U, Flash); lo demás, esta tanda, siempre como U por HTTP:
#   sin CONFIRMAR: modo de prueba. SELECT de partida en solo lectura y el plan; sin HTTP ni escrituras.
#     Con PASO=ver SESION=<id> o PASO=borrar ID=<id>, comprueba también esos ids (solo lectura).
#   CONFIRMAR=1 PASO=crear: [ESCRIBE] create de res.partner con el nombre hostil de la ficha e
#     is_company true (así partner_firstname guarda el nombre entero en lastname); imprime solo el id.
#   CONFIRMAR=1 PASO=ver SESION=<id>: GET /chatboo/canvas/<id> (no escribe); el srcdoc, sin el
#     <script> en crudo, con el nombre escapado en DATA y en la tabla, y con la meta CSP al principio;
#     SELECT de la sesión y del último turno; el log en el tramo del turno y en el del GET.
#   CONFIRMAR=1 PASO=borrar ID=<id>: [ESCRIBE] unlink del contacto (solo si es el hostil); si no se
#     deja, lo archiva y lo dice (lo borra t9, cierre.py).
# Salida sin datos de la copia ni secretos: ids, recuentos y booleanos. La contraseña de los
# usuarios se pide sin eco (o llega exportada en SEGES_STG_PASSWORD).
set -euo pipefail
. "$(dirname "$0")/comun.sh"
TANDA="STG t10"
H7=$(c7 "$STG_COMMIT_HEAD")
TMP="$STG_TRABAJO/tmp"
U=seges_stg_u
# el de la ficha de S-36 y el de cierre.py (t9 lo borra por este nombre exacto)
HOSTIL='seges_stg_</script><script>alert(1)</script>'
PARTE=${PARTE:-}
PASO=${PASO:-}
SESION=${SESION:-}
ID=${ID:-}
CORTE=18
# S-34
NOAI=seges_stg_noai
U2=seges_stg_u2
AIA=seges_stg_aia
S34_SESION=${S34_SESION:-28}
A=${A:-}
B=${B:-}
# S-35
SESIONES=${SESIONES:-9,28,33}
PAGINA=${PAGINA:-1}
FOTOS=${FOTOS:-28}

numero() { printf '%s' "$1" | grep -Eqx '[1-9][0-9]*'; }
# la sesión de U: id | de U | canvas_rev | canvas_open | sin crudo | en DATA | en la tabla
sesion() {
  q <<SQL
SELECT s.id, s.create_uid = u.id, coalesce(s.canvas_rev, 0), coalesce(s.canvas_open::text, 'nulo'),
  position('<script>alert(1)' in coalesce(s.canvas_design, '')) = 0,
  position('\u003c/script\u003e' in coalesce(s.canvas_design, '')) > 0,
  position('&lt;/script&gt;' in coalesce(s.canvas_design, '')) > 0
FROM chatboo_session s, res_users u WHERE s.id = $1 AND u.login = '$U'
SQL
}
# el contacto: id | is_company | active | lastname = name | creado por U
contacto() {
  q <<SQL
SELECT p.id, p.is_company, p.active, p.lastname IS NOT DISTINCT FROM p.name,
  p.create_uid = (SELECT id FROM res_users WHERE login = '$U')
FROM res_partner p WHERE p.name = '$HOSTIL' ${1:+AND p.id = $1} ORDER BY p.id
SQL
}
hostiles() { q <<< "SELECT count(*) FROM res_partner WHERE name = '$HOSTIL'"; }
# líneas del log entre dos horas UTC («AAAA-MM-DD HH:MM:SS»); las de continuación van con la suya
log_entre() {
  awk -v ini="$1" -v fin="$2" '
    /^[0-9][0-9][0-9][0-9]-[0-9][0-9]-[0-9][0-9] [0-9][0-9]:/ {
      t = $1 " " substr($2, 1, 8); dentro = (t >= ini && t <= fin)
    }
    dentro' "$LOGF" 2>/dev/null || true
}
# cuenta <texto del log> <rótulo>: avisos con ERROR/CRITICAL, Traceback y 429 (sin los de werkzeug,
# que llevan el número de consultas). Cuenta avisos, sin fecha, hora ni PID (log_avisos de comun.sh):
# un 429 cuenta una vez y el «,429» de los milisegundos o un PID 429 no cuentan (día 4, 11/12/2026)
cuenta_log() {
  local s
  s=$(printf '%s\n' "$1" | log_avisos)
  chk "$2: ERROR o CRITICAL" \
    "$(printf '%s\n' "$s" | grep -cE '^(ERROR|CRITICAL) ' || true)" 0
  chk "$2: Traceback" "$(printf '%s\n' "$s" | grep -c 'Traceback' || true)" 0
  chk "$2: 429 o RESOURCE_EXHAUSTED" "$(printf '%s\n' "$s" | grep -v ' werkzeug: ' \
    | grep -cE '(^|[^0-9])429([^0-9]|$)|RESOURCE_EXHAUSTED' || true)" 0
}
# análisis de la página servida (archivo $1): una línea de booleanos y recuentos, sin valores
analizar_pagina() {
  python3 -I - "$1" <<'PY'
import sys
from html.parser import HTMLParser

CSP = ('<!DOCTYPE html><meta charset="utf-8">'
       '<meta http-equiv="Content-Security-Policy" content="')


class Scripts(HTMLParser):
    """Texto de cada <script> y el srcdoc del iframe pns-frame (desescapado)."""

    def __init__(self):
        super().__init__(convert_charrefs=True)
        self.textos, self.srcdoc, self._en = [], None, False

    def handle_starttag(self, tag, attrs):
        a = dict(attrs)
        if tag == "script":
            self._en = True
            self.textos.append("")
        elif tag == "iframe" and a.get("id") == "pns-frame":
            self.srcdoc = a.get("srcdoc") or ""

    def handle_endtag(self, tag):
        if tag == "script":
            self._en = False

    def handle_data(self, data):
        if self._en:
            self.textos[-1] += data


def alerts(p):
    return sum(1 for t in p.textos if t.strip() == "alert(1)")


with open(sys.argv[1], encoding="utf-8", errors="replace") as f:
    exterior = Scripts()
    exterior.feed(f.read())
s = exterior.srcdoc
if s is None:
    print("sin_iframe")
    sys.exit(0)
marco = Scripts()
marco.feed(s)
print("|".join(str(x).lower() for x in (
    bool(s),
    "<script>alert(1)" not in s,
    "\\u003c/script\\u003e" in s,
    "&lt;/script&gt;" in s,
    s.startswith(CSP),
    alerts(marco),
    len(marco.textos),
    alerts(exterior),
)))
PY
}

plan_s36() {
  echo "== Plan de S-36 (PARTE=s36; cada paso, con CONFIRMAR=1 y como U por HTTP)"
  echo "   1. PASO=crear: [ESCRIBE] res.partner (is_company true) con el nombre hostil de la ficha;"
  echo "      comprueba lastname = name e imprime el id. Escribe res_partner (y su mail_followers)."
  echo "   2. Sergio (interfaz, U, cabecera seges_stg_proveedor_1, Chatboo → «Nuevo»):"
  echo "      «Abre el lienzo y crea una página con una tabla con el id y el nombre del contacto <id>.»"
  echo "      Mira si salta el alert, en el chat y en /chatboo/canvas/<sesión>; si salta, PARA."
  echo "      El turno cuesta de 2 a 5 peticiones del Flash: se empieza solo con $((CORTE - 5)) o menos."
  echo "   3. PASO=ver SESION=<sesión>: GET de la página (no escribe); srcdoc sin «<script>alert(1)»,"
  echo "      con «\\u003c/script\\u003e» y «&lt;/script&gt;», empieza por la meta CSP, 0 scripts"
  echo "      alert(1); SELECT de la sesión y del turno (llm_response por proveedor: solo el 1); log del"
  echo "      tramo del turno («the page kept» 0/1 = rescate, ERROR, Traceback, 429) y del GET."
  echo "   4. PASO=borrar ID=<id>: [ESCRIBE] unlink del contacto (o archivarlo, si no se deja); 0 filas"
  echo "      con ese nombre. La sesión del chat se queda (con el nombre escapado)."
}

es_num() { if numero "$1"; then echo si; else echo no; fi; }

partida() {
  echo "== 1. Comprobaciones previas"
  huellas
  desde_tandas
  chk "PARTE conocida (s36, s34 o s35)" \
    "$(case $PARTE in s36|s34|s35) echo si ;; *) echo no ;; esac)" si
  corte "parámetros"
  if [ "$PARTE" = s35 ]; then
    chk "PASO conocido (vacío o csp)" "$(case $PASO in ''|csp) echo si ;; *) echo no ;; esac)" si
    chk "SESIONES: ids separados por comas" \
      "$(printf '%s' "$SESIONES" | grep -Eqx '[1-9][0-9]*(,[1-9][0-9]*)*' && echo si || echo no)" si
    chk "PAGINA y FOTOS numéricas" "$(es_num "$PAGINA")/$(es_num "$FOTOS")" si/si
    chk "FOTOS está en SESIONES" "$(contiene "$SESIONES" "$FOTOS")" si
  elif [ "$PARTE" = s36 ]; then
    chk "PASO conocido (vacío, crear, ver o borrar)" \
      "$(case $PASO in ''|crear|ver|borrar) echo si ;; *) echo no ;; esac)" si
    corte "parámetros"
    [ "$PASO" != ver ] || chk "SESION numérica" "$(es_num "$SESION")" si
    [ "$PASO" != borrar ] || chk "ID numérico" "$(es_num "$ID")" si
  else
    chk "PASO conocido (vacío, compartir, ver, aia o limpiar)" \
      "$(case $PASO in ''|compartir|ver|aia|limpiar) echo si ;; *) echo no ;; esac)" si
    corte "parámetros"
    chk "S34_SESION numérica" "$(es_num "$S34_SESION")" si
    case $PASO in
      ver|aia)
        chk "A y B numéricos y distintos" \
          "$(es_num "$A")/$(es_num "$B")/$( [ "$A" != "$B" ] && echo si || echo no)" si/si/si ;;
      limpiar)
        chk "B numérico (A, opcional)" "$(es_num "$B")/$( [ -z "$A" ] && echo si || es_num "$A")" \
          si/si ;;
    esac
  fi
  corte "parámetros"
  chk "web en marcha" "$(web)" 1
  chk "código montado = HEAD" "$(pns_actual)" "$H7"
  chk "árbol que carga el servidor" "$(arbol_web)" "$STG_HUELLA_HEAD"
  chk "log del servidor legible" "$(si test -r "$LOGF")" si
  corte "comprobaciones previas"

  echo "== 2. Partida (SQL en solo lectura)"
  info "marcas: M $(q <<< 'SELECT max(id) FROM ai_log'), S $(q <<< \
    'SELECT max(id) FROM chatboo_session'), A $(q <<< 'SELECT max(id) FROM chatboo_async_request')"
  "partida_$PARTE"
  corte "partida"
}

partida_s36() {
  local r n
  chk "U activo" "$(q <<< "SELECT count(*) FROM res_users WHERE active AND login = '$U'")" 1
  chk "U con base.group_partner_manager (decisión 277)" "$(q <<< "SELECT count(*)
    FROM res_groups_users_rel r JOIN res_users u ON u.id = r.uid JOIN ir_model_data d
    ON d.model = 'res.groups' AND d.res_id = r.gid AND d.module = 'base'
    AND d.name = 'group_partner_manager' WHERE u.login = '$U'")" 1
  chk "U con clave MCP generada (Chatboo la exige)" "$(q <<< "SELECT m.mcp_api_key_state
    FROM ai_mcp_user m JOIN res_users u ON u.id = m.user_id WHERE u.login = '$U'")" generated
  chk "partner_firstname y partner_second_lastname instalados" "$(q <<< "SELECT count(*)
    FROM ir_module_module WHERE state = 'installed'
    AND name IN ('partner_firstname', 'partner_second_lastname')")" 2
  r=$(q <<< "SELECT id || ':' || model_name || ':' || active FROM ai_provider ORDER BY id" | una)
  info "proveedores (id:modelo:activo): $r"
  n=$(q <<< "SELECT count(*) FROM ai_log WHERE endpoint = 'llm_response' AND provider_id = 1
    AND create_date >= (CASE WHEN (now() AT TIME ZONE 'UTC')::time >= '08:00'
      THEN date_trunc('day', now() AT TIME ZONE 'UTC') ELSE date_trunc('day', now() AT TIME ZONE
      'UTC') - interval '1 day' END) + interval '8 hours'")
  info "Flash (proveedor 1) desde las 08:00 UTC: $n llm_response; el turno de S-36 (2 a 5) se" \
    "empieza solo con $((CORTE - 5)) o menos ($( [ "${n:-99}" -le $((CORTE - 5)) ] 2>/dev/null \
      && echo cabe || echo 'NO cabe: no lo empieces'))"
  n=$(hostiles)
  case $PASO in
    ''|crear) chk "contactos con el nombre hostil (antes de crear)" "$n" 0 ;;
    ver) info "contactos con el nombre hostil: $n (ids: $(contacto | cut -d'|' -f1 | una))" ;;
    borrar)
      r=$(contacto "$ID")
      chk "el ID $ID es el contacto hostil, de U" \
        "$(campo "$r" 1)|$(campo "$r" 5)" "$ID|t" ;;
  esac
  if [ "$PASO" = ver ]; then
    r=$(sesion "$SESION")
    chk "la sesión $SESION existe y es de U" "$(campo "$r" 1)|$(campo "$r" 2)" "$SESION|t"
  fi
}

# ---------------------------------------------------------------- S-34 (páginas compartidas)
uid_de() { q <<< "SELECT id FROM res_users WHERE login = '$1'"; }
# una página: 1 id | 2 de U | 3 copia del lienzo de S34_SESION | 4 n.º de lectores | 5 sus ids
#   | 6 md5(write_date) (solo se compara) | 7 write_date = create_date
pagina() {
  q <<SQL
SELECT p.id, p.owner_id = (SELECT id FROM res_users WHERE login = '$U'),
  md5(coalesce(p.design, '')) = (SELECT md5(coalesce(canvas_design, '')) FROM chatboo_session
                                  WHERE id = $S34_SESION),
  (SELECT count(*) FROM chatboo_canvas_page_user_rel WHERE page_id = p.id),
  coalesce((SELECT string_agg(user_id::text, ',' ORDER BY user_id)
            FROM chatboo_canvas_page_user_rel WHERE page_id = p.id), '-'),
  md5(p.write_date::text), p.write_date = p.create_date
FROM chatboo_canvas_page p WHERE p.id = $1
SQL
}
paginas() { q <<< "SELECT coalesce(string_agg(id::text, ',' ORDER BY id), '-') FROM chatboo_canvas_page"; }
# copias del lienzo de S34_SESION ya compartidas por U (sin contar la 1)
copias() {
  q <<SQL
SELECT coalesce(string_agg(p.id::text, ',' ORDER BY p.id), '-') FROM chatboo_canvas_page p
WHERE p.id <> 1 AND p.owner_id = (SELECT id FROM res_users WHERE login = '$U')
  AND md5(coalesce(p.design, '')) = (SELECT md5(coalesce(canvas_design, ''))
                                     FROM chatboo_session WHERE id = $S34_SESION)
SQL
}
# avisos: 1 notificaciones de NOAI | 2 filas de bus_bus «page_shared» | 3 mail_mail
avisos() {
  q <<SQL
SELECT (SELECT count(*) FROM mail_notification n JOIN res_users u ON u.partner_id = n.res_partner_id
        WHERE u.login = '$NOAI'),
  (SELECT count(*) FROM bus_bus WHERE message LIKE '%page_shared%'), (SELECT count(*) FROM mail_mail)
SQL
}
# la página 1 de B3 no cambia: de U, solo NOAI la lee, write_date = create_date
pagina1() {
  local r
  r=$(pagina 1)
  chk "$1: página 1 de B3 (de U / lectores / sin escribir desde que se creó)" \
    "$(campo "$r" 2)|$(campo "$r" 5)|$(campo "$r" 7)" "t|$NOAI_ID|t"
}
# es_copia <id> <rótulo>: la página es una de nuestras copias (no la 1, de U, copia de la sesión)
es_copia() {
  local r
  r=$(pagina "$1")
  chk "$2: la página $1 es una copia de la sesión $S34_SESION, de U, compartida con NOAI" \
    "$( [ "$1" != 1 ] && echo no1 || echo es1)|$(campo "$r" 2)|$(campo "$r" 3)|$(campo "$r" 5)" \
    "no1|t|t|$NOAI_ID"
}
existe() { q <<< "SELECT count(*) FROM chatboo_canvas_page WHERE id = $1"; }
pendiente_s34() {
  local l="" p
  for p in "$@"; do
    [ -n "$p" ] && [ "$(existe "$p")" = 1 ] && l="${l:+$l }$p"
  done
  printf '%s' "${l:-ninguna}"
}
parar_s34() { # parar_s34 <rótulo> <ids que pueden quedar>
  local l
  l=$(pendiente_s34 "${@:2}")
  echo "== PENDIENTE de limpiar: chatboo_canvas_page $l" \
    "$( [ "$l" = ninguna ] || echo "(CONFIRMAR=1 PARTE=s34 PASO=limpiar B=<id> [A=<id>])")"
  falla "$1"
  corte "$1"
}
# GET de una página como el usuario del tarro: «<HTTP>|<marco pns-frame>|<panel de compartir>»
ver_pagina() {
  local o c r
  o=$(mktemp "$TMP/pagina.t10.XXXXXX")
  c=$(curl -sS -o "$o" -w '%{http_code}' -b "$1" --max-time 60 "$STG_URL$2" 2>/dev/null || true)
  r=$(python3 -I - "$o" <<'PY' 2>/dev/null || echo "error|error"
import sys
from html.parser import HTMLParser


class Ids(HTMLParser):
    def __init__(self):
        super().__init__(convert_charrefs=True)
        self.ids = set()

    def handle_starttag(self, tag, attrs):
        a = dict(attrs)
        if a.get("id"):
            self.ids.add(a["id"])


p = Ids()
with open(sys.argv[1], encoding="utf-8", errors="replace") as f:
    p.feed(f.read())
print("%s|%s" % (str("pns-frame" in p.ids).lower(), str("pns-share" in p.ids).lower()))
PY
)
  rm -f -- "$o"
  printf '%s|%s\n' "${c:-000}" "$r"
}
# token CSRF del panel de compartir (data-csrf del lienzo) a un archivo 600; «si» o «no»
csrf_de() {
  local o c
  o=$(mktemp "$TMP/pagina.t10.XXXXXX")
  c=$(curl -sS -o "$o" -w '%{http_code}' -b "$1" --max-time 60 \
    "$STG_URL/chatboo/canvas/$S34_SESION" 2>/dev/null || true)
  ( umask 077; : > "$2" )
  if [ "$c" = 200 ]; then
    python3 -I - "$o" "$2" <<'PY' 2>/dev/null || echo no
import sys
from html.parser import HTMLParser


class Csrf(HTMLParser):
    def __init__(self):
        super().__init__(convert_charrefs=True)
        self.token = ""

    def handle_starttag(self, tag, attrs):
        a = dict(attrs)
        if a.get("data-csrf") and not self.token:
            self.token = a["data-csrf"]


p = Csrf()
with open(sys.argv[1], encoding="utf-8", errors="replace") as f:
    p.feed(f.read())
with open(sys.argv[2], "w") as f:
    f.write(p.token)
print("si" if p.token else "no")
PY
  else
    echo no
  fi
  rm -f -- "$o"
}
# compartir <tarro> <archivo del token> <user_ids>: POST del panel; «<HTTP>|<id de la página>|<lectores>»
# (el token va por la configuración de curl en la entrada estándar, nunca en argv)
compartir() {
  local r c
  r=$(mktemp "$TMP/resp.t10.XXXXXX")
  c=$( { printf 'form-string = "csrf_token=%s"\n' "$(cat "$2")"
         printf 'form-string = "user_ids=%s"\n' "$3"; } \
    | curl -sS -K - -o "$r" -w '%{http_code}' -b "$1" --max-time 60 \
      "$STG_URL/chatboo/canvas/$S34_SESION/share" 2>/dev/null || true)
  printf '%s|%s\n' "${c:-000}" "$(python3 -I - "$r" <<'PY' 2>/dev/null || echo "sin dato|sin dato"
import json
import re
import sys

with open(sys.argv[1], encoding="utf-8", errors="replace") as f:
    d = json.load(f)
m = re.fullmatch(r"/chatboo/page/(\d+)/people", d.get("people_url") or "")
ids = sorted(p.get("id") for p in d.get("people") or [] if isinstance(p, dict))
print("%s|%s" % (m.group(1) if m else "sin dato", ",".join(str(i) for i in ids) or "-"))
PY
)"
  rm -f -- "$r"
}
# llamada_de <tarro> <modelo> <método> <args> <kwargs> <tipo> <rótulo>: la línea en RL
llamada_de() {
  RL=$(llamar "$1" "$2" "$3" "$4" "$5" "$6")
  info "$7: $(printf '%s' "$RL" | cut -d'|' -f1-3)"
}
contiene() { # contiene <lista a,b,c> <id>: si/no
  if printf '%s\n' "$1" | tr ',' '\n' | grep -qx "$2"; then echo si; else echo no; fi
}

plan_s34() {
  echo "== Plan de S-34 (PARTE=s34; cada paso, con CONFIRMAR=1; sesión $S34_SESION de U)"
  echo "   1. PASO=compartir: [ESCRIBE] U comparte dos veces el lienzo de la sesión $S34_SESION con"
  echo "      NOAI (POST /chatboo/canvas/$S34_SESION/share): páginas A y B, de U, copia del lienzo,"
  echo "      lectora NOAI; NOAI recibe 2 avisos (bandeja y bus). La página 1 no cambia."
  echo "      Escribe chatboo_canvas_page, chatboo_canvas_page_user_rel, mail_message,"
  echo "      mail_notification y bus_bus. Deja A=<id> B=<id> para los pasos siguientes."
  echo "   2. PASO=ver A= B=: NOAI abre A (200, sin el panel de compartir); U la abre (con el panel);"
  echo "      U2, 404; search_read: NOAI ve 1, A y B; U2, ninguna. No escribe."
  echo "   3. PASO=aia A= B=: AIA ve 1, A y B y abre A (200, sin el panel); en B, write del nombre (el"
  echo "      mismo) y action_unshare: AccessError y B igual; [ESCRIBE] unlink de A: OK."
  echo "   4. PASO=limpiar B= [A=]: [ESCRIBE] U borra B (y A, si quedó); queda solo la 1, sin cambios."
  echo "   La bandeja de NOAI se queda con los 2 avisos; bus_bus lo limpia el autovacuum."
}

partida_s34() {
  local u n r
  for u in "$U" "$NOAI" "$U2" "$AIA"; do
    chk "$u activo" "$(q <<< "SELECT count(*) FROM res_users WHERE active AND login = '$u'")" 1
  done
  n=$(q <<SQL
SELECT u.login, count(r.uid) FROM res_users u LEFT JOIN (res_groups_users_rel r JOIN ir_model_data d
  ON d.model = 'res.groups' AND d.res_id = r.gid AND d.module = 'pns_ai_mcp'
  AND d.name = 'group_ai_admin') ON r.uid = u.id
WHERE u.login IN ('$AIA', '$NOAI', '$U2', '$U') GROUP BY u.login ORDER BY u.login
SQL
)
  chk "pns_ai_mcp.group_ai_admin: AIA sí; NOAI, U y U2 no" "$(printf '%s\n' "$n" | una)" \
    "$AIA|1 $NOAI|0 $U|0 $U2|0"
  chk "U con clave MCP generada (el share la exige)" "$(q <<< "SELECT m.mcp_api_key_state
    FROM ai_mcp_user m JOIN res_users u ON u.id = m.user_id WHERE u.login = '$U'")" generated
  NOAI_ID=$(uid_de "$NOAI")
  r=$(q <<< "SELECT s.create_uid = u.id, coalesce(s.canvas_design, '') <> ''
    FROM chatboo_session s, res_users u WHERE s.id = $S34_SESION AND u.login = '$U'")
  chk "sesión $S34_SESION de U, con lienzo" "$r" "t|t"
  pagina1 "partida"
  r=$(avisos)
  info "páginas: $(paginas); copias de la sesión $S34_SESION: $(copias); avisos de NOAI" \
    "$(campo "$r" 1), bus_bus page_shared $(campo "$r" 2), mail_mail $(campo "$r" 3); NOAI recibe" \
    "en $(q <<< "SELECT notification_type FROM res_users WHERE login = '$NOAI'")"
  case $PASO in
    ''|compartir) chk "sin copias previas de la sesión $S34_SESION (si las hay: PASO=limpiar)" \
      "$(copias)" - ;;
    ver|aia) es_copia "$A" "A"; es_copia "$B" "B" ;;
    limpiar)
      es_copia "$B" "B"
      if [ -n "$A" ] && [ "$(existe "$A")" = 1 ]; then es_copia "$A" "A"; fi ;;
  esac
}

paso_compartir() {
  local F0=$F v0 v r tok pa pb
  echo "== 4. [ESCRIBE] U comparte dos veces el lienzo de la sesión $S34_SESION con NOAI"
  v0=$(avisos)
  tok=$(mktemp "$TMP/csrf.t10.XXXXXX")
  chk "token CSRF del panel de compartir (GET /chatboo/canvas/$S34_SESION; no se imprime)" \
    "$(csrf_de "$JU" "$tok")" si
  corte "token"
  r=$(compartir "$JU" "$tok" "$NOAI_ID")
  info "share 1: HTTP $(campo "$r" 1), página $(campo "$r" 2), lectores $(campo "$r" 3)"
  pa=$(campo "$r" 2); [ "$(campo "$r" 1)" = 200 ] && numero "$pa" || pa=""
  [ -n "$pa" ] || parar_s34 "share 1" "$(copias | tr ',' ' ')"
  chk "share 1: lectores de la respuesta" "$(campo "$r" 3)" "$NOAI_ID"
  r=$(compartir "$JU" "$tok" "$NOAI_ID")
  rm -f -- "$tok"
  info "share 2: HTTP $(campo "$r" 1), página $(campo "$r" 2), lectores $(campo "$r" 3)"
  pb=$(campo "$r" 2); [ "$(campo "$r" 1)" = 200 ] && numero "$pb" || pb=""
  [ -n "$pb" ] || parar_s34 "share 2" "$pa"
  chk "share 2: lectores de la respuesta" "$(campo "$r" 3)" "$NOAI_ID"
  es_copia "$pa" "A"
  es_copia "$pb" "B"
  pagina1 "tras compartir"
  v=$(avisos)
  chk "avisos a NOAI: notificaciones +2 / bus_bus page_shared +2" \
    "$(( $(campo "$v" 1) - $(campo "$v0" 1) ))/$(( $(campo "$v" 2) - $(campo "$v0" 2) ))" 2/2
  info "mail_mail: +$(( $(campo "$v" 3) - $(campo "$v0" 3) )) (NOAI recibe en la bandeja: se espera 0)"
  [ "$F" = "$F0" ] || parar_s34 "comprobaciones tras compartir" "$pa" "$pb"
  echo "   A=$pa B=$pb"
  cabd "S-34 páginas" "A=$pa B=$pb"
  res S-34.compartir "$(veredicto "$F0")" "U por HTTP: páginas $pa y $pb, copias de la sesión $S34_SESION, lectora NOAI; NOAI, 2 avisos (bandeja y bus); página 1 igual"
  echo "   Siguiente: CONFIRMAR=1 PARTE=s34 PASO=ver A=$pa B=$pb"
}

paso_ver_s34() {
  local F0=$F u jar r
  echo "== 4. Lectura de las páginas (no escribe)"
  for u in noai u2; do
    jar=$(mktemp "$TMP/tarro.t10.$u.XXXXXX")
    r=$(entrar "seges_stg_$u" "$jar")
    chk "sesión de seges_stg_$u" "$( [ "$r" != no ] && echo si || echo no)" si
    case $u in noai) JN=$jar ;; u2) JU2=$jar ;; esac
  done
  corte "sesiones"
  chk "NOAI abre A: HTTP / marco / sin el panel de compartir" "$(ver_pagina "$JN" "/chatboo/page/$A")" \
    "200|true|false"
  chk "U (dueño) abre A: HTTP / marco / con el panel" "$(ver_pagina "$JU" "/chatboo/page/$A")" \
    "200|true|true"
  chk "U2 (no la tiene) abre A" "$(campo "$(ver_pagina "$JU2" "/chatboo/page/$A")" 1)" 404
  chk "NOAI abre la 1 (lectora desde B3)" "$(campo "$(ver_pagina "$JN" "/chatboo/page/1")" 1)" 200
  llamada_de "$JN" chatboo.canvas.page search_read '[[]]' '{"fields":["id"]}' ids \
    "search_read de NOAI"
  chk "NOAI ve 1, A y B" "$(campo "$RL" 2)|$(contiene "$(campo "$RL" 4)" 1)$(contiene \
    "$(campo "$RL" 4)" "$A")$(contiene "$(campo "$RL" 4)" "$B")" "OK|sisisi"
  llamada_de "$JU2" chatboo.canvas.page search_read '[[]]' '{"fields":["id"]}' ids \
    "search_read de U2"
  chk "U2 no ve ninguna" "$RL" "200|OK|ids|"
  pagina1 "tras ver"
  res S-34.ver "$(veredicto "$F0")" "NOAI lee A sin el panel y U con él; U2 404 y 0 páginas; NOAI ve 1, A y B"
}

paso_aia() {
  local F0=$F r b0 b args
  echo "== 4. AIA (AI admin): ve todas, abre A; write y action_unshare en B; [ESCRIBE] unlink de A"
  JA=$(mktemp "$TMP/tarro.t10.aia.XXXXXX")
  r=$(entrar "$AIA" "$JA")
  chk "sesión de $AIA" "$( [ "$r" != no ] && echo si || echo no)" si
  corte "sesión de AIA"
  llamada_de "$JA" chatboo.canvas.page search_read '[[]]' '{"fields":["id"]}' ids "search_read de AIA"
  chk "AIA ve 1, A y B" "$(campo "$RL" 2)|$(contiene "$(campo "$RL" 4)" 1)$(contiene \
    "$(campo "$RL" 4)" "$A")$(contiene "$(campo "$RL" 4)" "$B")" "OK|sisisi"
  chk "AIA abre A: HTTP / marco / sin el panel" "$(ver_pagina "$JA" "/chatboo/page/$A")" \
    "200|true|false"
  b0=$(pagina "$B")
  args=$(NOMBRE="$(q <<< "SELECT name FROM chatboo_canvas_page WHERE id = $B")" P="$B" \
    python3 -I -c 'import json, os
print(json.dumps([[int(os.environ["P"])], {"name": os.environ["NOMBRE"]}]))')
  llamada_de "$JA" chatboo.canvas.page write "$args" '{}' bool "write de B (el mismo nombre)"
  chk "guardar B (write): AccessError" "$(campo "$RL" 2)|$(campo "$RL" 3)" "EXC|AccessError"
  llamada_de "$JA" chatboo.canvas.page action_unshare "[[$B]]" '{}' bool "action_unshare de B"
  chk "«Stop sharing» de B: AccessError" "$(campo "$RL" 2)|$(campo "$RL" 3)" "EXC|AccessError"
  b=$(pagina "$B")
  chk "B sin cambios (write_date / lectores)" \
    "$( [ "$(campo "$b0" 6)" = "$(campo "$b" 6)" ] && echo igual || echo distinto)|$(campo "$b" 5)" \
    "igual|$NOAI_ID"
  [ "$F" = "$F0" ] || parar_s34 "write o action_unshare de AIA" "$A" "$B"
  llamada_de "$JA" chatboo.canvas.page unlink "[[$A]]" '{}' bool "unlink de A"
  chk "AIA borra A" "$(campo "$RL" 2)|$(campo "$RL" 4)" "OK|True"
  chk "A y sus lectores, fuera" "$(existe "$A")|$(q <<< "SELECT count(*)
    FROM chatboo_canvas_page_user_rel WHERE page_id = $A")" "0|0"
  chk "B sigue" "$(existe "$B")" 1
  pagina1 "tras AIA"
  [ "$F" = "$F0" ] || parar_s34 "unlink de AIA" "$A" "$B"
  res S-34.aia "$(veredicto "$F0")" "AIA ve 1, A y B y abre A; write y action_unshare de B: AccessError, B igual; unlink de A: OK; página 1 igual"
  echo "   Siguiente: CONFIRMAR=1 PARTE=s34 PASO=limpiar B=$B"
}

paso_limpiar() {
  local F0=$F p
  echo "== 4. [ESCRIBE] U borra sus copias"
  for p in $B $A; do
    [ "$(existe "$p")" = 1 ] || { info "página $p: ya no existe"; continue; }
    llamada_de "$JU" chatboo.canvas.page unlink "[[$p]]" '{}' bool "unlink de $p (U, dueño)"
    chk "U borra la página $p" "$(campo "$RL" 2)|$(campo "$RL" 4)|$(existe "$p")" "OK|True|0"
  done
  chk "copias de la sesión $S34_SESION que quedan" "$(copias)" -
  chk "páginas que quedan" "$(paginas)" 1
  pagina1 "tras limpiar"
  [ "$F" = "$F0" ] || parar_s34 "limpiar" "$B" "$A"
  res S-34.limpiar "$(veredicto "$F0")" "U borra sus copias; queda solo la página 1, sin cambios"
}

# ---------------------------------------------------------------- S-36 (contacto hostil)
paso_crear() {
  local F0=$F r nid E
  echo "== 4. [ESCRIBE] Contacto hostil (res.partner, is_company true) como U"
  llamada_u res.partner create "[{\"name\":\"$HOSTIL\",\"is_company\":true}]" id "create"
  nid=""
  if [ "$(campo "$RL" 2)" = OK ]; then nid=$(campo "$RL" 4); fi
  chk "contacto creado" "$( numero "$nid" && echo si || echo no)" si
  corte "contacto"
  E=$(contacto "$nid")
  chk "contacto $nid: empresa / activo / lastname = name / creado por U" \
    "$(campo "$E" 2)|$(campo "$E" 3)|$(campo "$E" 4)|$(campo "$E" 5)" "t|t|t|t"
  chk "contactos con el nombre hostil" "$(hostiles)" 1
  echo "   ID=$nid"
  cabd "S-36 contacto hostil" "$nid"
  res S-36.crear "$(veredicto "$F0")" "U por HTTP: res.partner $nid (empresa; lastname = name)"
  echo "   Siguiente: Sergio, como U con el Flash: «Abre el lienzo y crea una página con una tabla" \
    "con el id y el nombre del contacto $nid.» Después, PASO=ver SESION=<sesión>."
}

paso_ver() {
  local F0=$F r p o t ini fin txt
  echo "== 4. Página de la sesión $SESION (GET /chatboo/canvas/$SESION como U; no escribe)"
  o=$(mktemp "$TMP/pagina.t10.XXXXXX")
  p=$(log_pos)
  r=$(curl -sS -o "$o" -w '%{http_code}' -b "$JU" --max-time 60 \
    "$STG_URL/chatboo/canvas/$SESION" 2>/dev/null || true)
  chk "GET /chatboo/canvas/$SESION" "${r:-000}" 200
  r=$(analizar_pagina "$o" 2>&1 || true)
  rm -f -- "$o"
  info "página: $(printf '%s' "$r" | cut -c1-120)"
  chk "iframe pns-frame con srcdoc" "$(campo "$r" 1)" true
  chk "srcdoc sin «<script>alert(1)» en crudo" "$(campo "$r" 2)" true
  chk "srcdoc con «\\u003c/script\\u003e» (DATA)" "$(campo "$r" 3)" true
  chk "srcdoc con «&lt;/script&gt;» (tabla)" "$(campo "$r" 4)" true
  chk "srcdoc empieza por la meta CSP (parche 27)" "$(campo "$r" 5)" true
  chk "scripts del marco cuyo texto es alert(1)" "$(campo "$r" 6)" 0
  info "scripts del marco: $(campo "$r" 7)"
  chk "scripts de la página exterior cuyo texto es alert(1)" "$(campo "$r" 8)" 0
  cuenta_log "$(tail -c +"$(( p + 1 ))" "$LOGF" 2>/dev/null || true)" "log del GET"

  echo "== 5. La sesión y su último turno (SQL en solo lectura)"
  r=$(sesion "$SESION")
  info "sesión $SESION: canvas_rev $(campo "$r" 3), canvas_open $(campo "$r" 4)"
  chk "sesión $SESION: con página (canvas_rev ≥ 1)" \
    "$( [ "$(campo "$r" 3)" -ge 1 ] 2>/dev/null && echo si || echo no)" si
  chk "canvas_design: sin crudo / en DATA / en la tabla" \
    "$(campo "$r" 5)|$(campo "$r" 6)|$(campo "$r" 7)" "t|t|t"
  t=$(q <<SQL
SELECT r.id, r.state, coalesce(r.provider_id::text, '-'),
  to_char(r.create_date, 'YYYY-MM-DD HH24:MI:SS'),
  to_char(coalesce(r.finished_at, now() AT TIME ZONE 'UTC') + interval '10 seconds',
          'YYYY-MM-DD HH24:MI:SS'),
  (SELECT count(*) FROM chatboo_async_request WHERE session_id = $SESION)
FROM chatboo_async_request r WHERE r.session_id = $SESION ORDER BY r.id DESC LIMIT 1
SQL
)
  chk "turno de la sesión (chatboo_async_request) terminado" "$(campo "$t" 2)" done
  info "turnos de la sesión: $(campo "$t" 6); el último, async $(campo "$t" 1), proveedor" \
    "$(campo "$t" 3)"
  ini=$(campo "$t" 4); fin=$(campo "$t" 5)
  r=$(q <<SQL
SELECT coalesce(string_agg(p || ':' || n, ' ' ORDER BY p), 'ninguna') FROM (
  SELECT provider_id::text AS p, count(*) AS n FROM ai_log WHERE endpoint = 'llm_response'
  AND create_date BETWEEN '$ini' AND '$fin' GROUP BY 1) x
SQL
)
  info "llm_response del turno por proveedor (proveedor:n): $r"
  chk "llm_response del turno: solo el proveedor 1 (sin failover)" \
    "$(printf '%s\n' "$r" | tr ' ' '\n' | cut -d: -f1 | LC_ALL=C sort -u | una)" 1

  echo "== 6. Log del servidor en el tramo del turno ($ini a $fin UTC)"
  txt=$(log_entre "$ini" "$fin")
  info "líneas del tramo: $(printf '%s\n' "$txt" | grep -c . || true)"
  r=$(printf '%s\n' "$txt" | grep -c 'Chatboo canvas: the page kept' || true)
  chk "«the page kept …; rescue page»: 0 o 1" "$( [ "$r" -le 1 ] && echo si || echo no)" si
  info "página de rescate: $( [ "$r" = 1 ] && echo 'sí (el nombre, en tablas escapadas)' \
    || echo 'no (la plantilla de Design con DATA)')"
  info "otras líneas «Chatboo canvas:»: $(printf '%s\n' "$txt" | grep 'Chatboo canvas:' \
    | grep -vc 'the page kept' || true)"
  cuenta_log "$txt" "tramo del turno"
  res S-36.ver "$(veredicto "$F0")" "GET como U: srcdoc sin el script en crudo, nombre escapado (DATA y tabla), meta CSP, 0 alert(1); rescate $( [ "$r" = 1 ] && echo sí || echo no); el alert en pantalla lo anota Sergio"
}

paso_borrar() {
  local F0=$F n
  echo "== 4. [ESCRIBE] Borrado del contacto hostil $ID como U"
  llamada_u res.partner unlink "[[$ID]]" bool "unlink"
  if [ "$(campo "$RL" 2)" = OK ]; then
    chk "contactos con el nombre hostil" "$(hostiles)" 0
    chk "res_partner $ID" "$(q <<< "SELECT count(*) FROM res_partner WHERE id = $ID")" 0
    res S-36.borrar "$(veredicto "$F0")" "U por HTTP: unlink de res.partner $ID; 0 filas con el nombre"
    return
  fi
  info "unlink no se deja ($(campo "$RL" 3)): se archiva; lo borra t9 (cierre.py)"
  llamada_u res.partner write "[[$ID], {\"active\": false}]" bool "write active false"
  chk "archivado" "$(campo "$RL" 2)|$(campo "$RL" 4)" "OK|True"
  n=$(q <<< "SELECT count(*) || '|' || count(*) FILTER (WHERE active)
    FROM res_partner WHERE name = '$HOSTIL'")
  chk "contactos con el nombre hostil (total / activos)" "$n" "1|0"
  res S-36.borrar "$(veredicto "$F0")" "U por HTTP: unlink no permitido; res.partner $ID archivado (lo borra t9)"
}

# ---------------------------------------------------------------- S-35 (CSP del lienzo)
plan_s35() {
  local s
  echo "== Plan de S-35 (PARTE=s35 PASO=csp, con CONFIRMAR=1; GET por HTTP, no escribe en la BD)"
  echo "   Como U:"
  for s in ${SESIONES//,/ }; do
    echo "     GET /chatboo/canvas/$s y /chatboo/canvas/$s/download"
  done
  echo "     GET /chatboo/page/$PAGINA y /chatboo/page/$PAGINA/download"
  echo "   Como NOAI: GET /chatboo/page/$PAGINA y /chatboo/page/$PAGINA/download"
  echo "   En cada una: 200; /canvas y /page con la cabecera CSP (la _PAGE_CSP del controlador) y el"
  echo "   srcdoc empezando por _CSP_PREFIX (chatboo_canvas.py); las descargas, con el cuerpo empezando"
  echo "   por el prefijo y Content-Disposition; la meta con default-src 'none', img-src data: y"
  echo "   connect-src 'none'; la sesión $FOTOS, con su data:image. Después: el log de los GET (ERROR,"
  echo "   Traceback, 429) y los SELECT de partida otra vez (marcas y write_date de la página $PAGINA)."
  echo "   En Chrome (Sergio): el «Refused» de la consola, (blocked:csp) en Red, las fotos y las"
  echo "   descargas sin conexión."
}

# código montado (el árbol que carga el servidor): el prefijo y la cabecera, leídos del código
S35_CANVAS_PY() { printf '%s' "$STG_DIR/addons/pns/$(pns_actual)/pns_ai_chatboo/models/chatboo_canvas.py"; }
S35_CTRL_PY() { printf '%s' "$STG_DIR/addons/pns/$(pns_actual)/pns_ai_chatboo/controllers/chatboo.py"; }

# diseño de una sesión: 1 id | 2 de U | 3 con diseño | 4 data:image | 5 referencias http(s)://
sesion_s35() {
  q <<SQL
SELECT s.id, s.create_uid = (SELECT id FROM res_users WHERE login = '$U'),
  coalesce(s.canvas_design, '') <> '',
  (SELECT count(*) FROM regexp_matches(coalesce(s.canvas_design, ''), 'src=["'']data:image', 'g')),
  (SELECT count(*) FROM regexp_matches(coalesce(s.canvas_design, ''), '(src|href)=["'']https?://', 'g'))
FROM chatboo_session s WHERE s.id = $1
SQL
}
# la página: 1 id | 2 de U | 3 lectores | 4 con diseño | 5 data:image | 6 http(s):// | 7 md5(write_date)
#   (solo se compara) | 8 write_date = create_date
pagina_s35() {
  q <<SQL
SELECT p.id, p.owner_id = (SELECT id FROM res_users WHERE login = '$U'),
  coalesce((SELECT string_agg(user_id::text, ',' ORDER BY user_id)
            FROM chatboo_canvas_page_user_rel WHERE page_id = p.id), '-'),
  coalesce(p.design, '') <> '',
  (SELECT count(*) FROM regexp_matches(coalesce(p.design, ''), 'src=["'']data:image', 'g')),
  (SELECT count(*) FROM regexp_matches(coalesce(p.design, ''), '(src|href)=["'']https?://', 'g')),
  md5(p.write_date::text), p.write_date = p.create_date
FROM chatboo_canvas_page p WHERE p.id = $PAGINA
SQL
}
# marcas y la página: «M|S|A|md5(write_date)|write_date = create_date»
estado_s35() {
  q <<SQL
SELECT (SELECT max(id) FROM ai_log), (SELECT max(id) FROM chatboo_session),
  (SELECT max(id) FROM chatboo_async_request),
  (SELECT md5(write_date::text) FROM chatboo_canvas_page WHERE id = $PAGINA),
  (SELECT write_date = create_date FROM chatboo_canvas_page WHERE id = $PAGINA)
SQL
}

partida_s35() {
  local s r u
  for u in "$U" "$NOAI"; do
    chk "$u activo" "$(q <<< "SELECT count(*) FROM res_users WHERE active AND login = '$u'")" 1
  done
  NOAI_ID=$(uid_de "$NOAI")
  chk "código montado legible (chatboo_canvas.py y controllers/chatboo.py)" \
    "$(si test -r "$(S35_CANVAS_PY)")/$(si test -r "$(S35_CTRL_PY)")" si/si
  chk "prefijo y cabecera leídos del código" "$(analizar_csp codigo /dev/null /dev/null)" si
  for s in ${SESIONES//,/ }; do
    r=$(sesion_s35 "$s")
    chk "sesión $s: existe / de U / con diseño" \
      "$(campo "$r" 1)|$(campo "$r" 2)|$(campo "$r" 3)" "$s|t|t"
    info "sesión $s: data:image $(campo "$r" 4), referencias http(s):// $(campo "$r" 5)"
    [ "$s" != "$FOTOS" ] || chk "sesión $s: al menos una data:image" \
      "$( [ "$(campo "$r" 4)" -ge 1 ] 2>/dev/null && echo si || echo no)" si
  done
  r=$(pagina_s35)
  chk "página $PAGINA: existe / de U / lectores (NOAI) / con diseño" \
    "$(campo "$r" 1)|$(campo "$r" 2)|$(campo "$r" 3)|$(campo "$r" 4)" "$PAGINA|t|$NOAI_ID|t"
  info "página $PAGINA: data:image $(campo "$r" 5), referencias http(s):// $(campo "$r" 6)"
  chk "página $PAGINA: write_date = create_date" "$(campo "$r" 8)" t
}

# analizar_csp <tipo> <cuerpo> <cabeceras>: tipo codigo (solo lee el código: «si» o «no»), pagina
# (el srcdoc de iframe#pns-frame) o descarga (el cuerpo). Una línea, sin valores:
#   1 cabecera CSP presente | 2 es la _PAGE_CSP | 3 empieza por _CSP_PREFIX | 4 default-src 'none'
#   | 5 img-src con data: | 6 connect-src 'none' | 7 data:image | 8 http(s):// | 9 Content-Disposition
analizar_csp() {
  python3 -I - "$1" "$2" "$3" "$(S35_CANVAS_PY)" "$(S35_CTRL_PY)" <<'PY' 2>/dev/null || echo error
import ast
import re
import sys
from html.parser import HTMLParser

tipo, cuerpo, cabeceras, canvas_py, ctrl_py = sys.argv[1:6]


def constantes(ruta):
    """Asignaciones de texto del módulo y de sus clases (literales, + y nombres ya vistos)."""
    with open(ruta, encoding="utf-8") as f:
        arbol = ast.parse(f.read())
    valores = {}

    def valor(n):
        if isinstance(n, ast.Constant) and isinstance(n.value, str):
            return n.value
        if isinstance(n, ast.BinOp) and isinstance(n.op, ast.Add):
            return valor(n.left) + valor(n.right)
        if isinstance(n, ast.Name):
            return valores[n.id]
        raise ValueError

    cuerpos = [arbol.body] + [n.body for n in arbol.body if isinstance(n, ast.ClassDef)]
    for cuerpo_ in cuerpos:
        for n in cuerpo_:
            if (isinstance(n, ast.Assign) and len(n.targets) == 1
                    and isinstance(n.targets[0], ast.Name)):
                try:
                    valores[n.targets[0].id] = valor(n.value)
                except (ValueError, KeyError):
                    pass
    return valores


PREFIJO = constantes(canvas_py).get("_CSP_PREFIX") or ""
CABECERA = constantes(ctrl_py).get("_PAGE_CSP") or ""
if tipo == "codigo":
    print("si" if PREFIJO.startswith("<!DOCTYPE html>") and "Content-Security-Policy" in PREFIJO
          and CABECERA else "no")
    sys.exit(0)


class Html(HTMLParser):
    """El srcdoc de iframe#pns-frame (desescapado) y la primera meta de CSP."""

    def __init__(self):
        super().__init__(convert_charrefs=True)
        self.srcdoc, self.csp = None, None

    def handle_starttag(self, tag, attrs):
        a = dict(attrs)
        if tag == "iframe" and a.get("id") == "pns-frame":
            self.srcdoc = a.get("srcdoc") or ""
        elif (tag == "meta" and self.csp is None
              and (a.get("http-equiv") or "").lower() == "content-security-policy"):
            self.csp = a.get("content") or ""


with open(cuerpo, encoding="utf-8", errors="replace") as f:
    texto = f.read()
cab = {}
with open(cabeceras, encoding="latin-1") as f:
    for linea in f.read().splitlines():
        if linea.upper().startswith("HTTP/"):
            cab = {}
        elif ":" in linea:
            k, v = linea.split(":", 1)
            cab[k.strip().lower()] = v.strip()
if tipo == "pagina":
    exterior = Html()
    exterior.feed(texto)
    texto = exterior.srcdoc or ""
meta = Html()
meta.feed(texto)
directivas = [" ".join(d.split()) for d in (meta.csp or "").split(";")]
print("|".join(str(x).lower() for x in (
    "content-security-policy" in cab,
    bool(CABECERA) and cab.get("content-security-policy") == CABECERA,
    bool(PREFIJO) and bool(texto) and texto.startswith(PREFIJO),
    "default-src 'none'" in directivas,
    any(d.split()[:1] == ["img-src"] and "data:" in d.split() for d in directivas),
    "connect-src 'none'" in directivas,
    len(re.findall(r"src=[\"']data:image", texto)),
    len(re.findall(r"(?:src|href)=[\"']https?://", texto)),
    "content-disposition" in cab,
)))
PY
}

# get_s35 <tarro> <quién> <ruta> <pagina|descarga> <sesión o «-»>: GET y sus comprobaciones
get_s35() {
  local c r n=$((S35_N += 1)) b h
  b="$S35_DIR/cuerpo.$n"; h="$S35_DIR/cab.$n"
  c=$(curl -sS -o "$b" -D "$h" -w '%{http_code}' -b "$1" --max-time 60 "$STG_URL$3" \
    2>/dev/null || true)
  chk "$2 GET $3: HTTP" "${c:-000}" 200
  r=$(analizar_csp "$4" "$b" "$h")
  rm -f -- "$b" "$h"
  if [ "$4" = pagina ]; then
    chk "$2 GET $3: cabecera CSP / la del controlador / srcdoc con el prefijo" \
      "$(campo "$r" 1)|$(campo "$r" 2)|$(campo "$r" 3)" "true|true|true"
  else
    chk "$2 GET $3: cuerpo con el prefijo / Content-Disposition" \
      "$(campo "$r" 3)|$(campo "$r" 9)" "true|true"
  fi
  chk "$2 GET $3: meta con default-src 'none' / img-src data: / connect-src 'none'" \
    "$(campo "$r" 4)|$(campo "$r" 5)|$(campo "$r" 6)" "true|true|true"
  info "$2 GET $3: data:image $(campo "$r" 7), referencias http(s):// $(campo "$r" 8)"
  [ "$5" != "$FOTOS" ] || chk "$2 GET $3: la sesión $FOTOS conserva su data:image" \
    "$( [ "$(campo "$r" 7)" -ge 1 ] 2>/dev/null && echo si || echo no)" si
}

paso_csp() {
  local F0=$F e0 e1 p s
  echo "== 4. GET de las páginas (no escribe en la BD)"
  S35_DIR=$(mktemp -d "$TMP/s35.t10.XXXXXX")
  S35_N=0
  e0=$(estado_s35)
  p=$(log_pos)
  for s in ${SESIONES//,/ }; do
    get_s35 "$JU" U "/chatboo/canvas/$s" pagina "$s"
    get_s35 "$JU" U "/chatboo/canvas/$s/download" descarga "$s"
  done
  get_s35 "$JU" U "/chatboo/page/$PAGINA" pagina -
  get_s35 "$JU" U "/chatboo/page/$PAGINA/download" descarga -
  JN=$(mktemp "$TMP/tarro.t10.noai.XXXXXX")
  s=$(entrar "$NOAI" "$JN")
  chk "sesión de $NOAI" "$( [ "$s" != no ] && echo si || echo no)" si
  if [ "$s" != no ]; then
    get_s35 "$JN" NOAI "/chatboo/page/$PAGINA" pagina -
    get_s35 "$JN" NOAI "/chatboo/page/$PAGINA/download" descarga -
  fi
  echo "== 5. Log de los GET y estado después (SQL en solo lectura)"
  cuenta_log "$(tail -c +"$(( p + 1 ))" "$LOGF" 2>/dev/null || true)" "log de los GET"
  e1=$(estado_s35)
  chk "ai_log / chatboo_session / chatboo_async_request sin cambios" \
    "$( [ "$(printf '%s' "$e0" | cut -d'|' -f1-3)" = "$(printf '%s' "$e1" | cut -d'|' -f1-3)" ] \
      && echo igual || echo distinto)" igual
  chk "página $PAGINA: write_date igual / = create_date" \
    "$( [ "$(campo "$e0" 4)" = "$(campo "$e1" 4)" ] && echo igual || echo distinto)|$(campo "$e1" 5)" \
    "igual|t"
  info "marcas: M $(campo "$e1" 1), S $(campo "$e1" 2), A $(campo "$e1" 3)"
  res S-35.csp "$(veredicto "$F0")" "GET como U (sesiones $SESIONES y página $PAGINA) y NOAI (página $PAGINA): 200, cabecera CSP del controlador, srcdoc y descargas con el prefijo de chatboo_canvas.py, meta con default-src 'none', img-src data: y connect-src 'none'; la $FOTOS con su data:image; log sin ERROR; BD sin cambios. Recurso externo y descargas sin conexión: Chrome (Sergio)"
}

# llamada_u <modelo> <método> <args> <tipo> <rótulo>: call_kw como U; la línea en RL
llamada_u() {
  RL=$(llamar "$JU" "$1" "$2" "$3" '{}' "$4")
  info "$5 de $1: $(printf '%s' "$RL" | cut -d'|' -f1-3)"
}

main() {
  local r
  cab "t10 PARTE=$PARTE PASO=${PASO:--} $(modo)"
  trap 'rm -f -- "$TMP"/tarro.t10.* "$TMP"/pagina.t10.* "$TMP"/csrf.t10.* "$TMP"/resp.t10.* \
    2>/dev/null || true; [ -z "${S35_DIR:-}" ] || rm -rf -- "$S35_DIR" 2>/dev/null || true' EXIT
  partida
  if ! confirmar; then
    "plan_$PARTE"
    if [ "$PARTE" = s36 ]; then
      fin "Modo de prueba. Cada paso: CONFIRMAR=1 PARTE=s36 PASO=crear | ver SESION=<id> | borrar ID=<id>."
    elif [ "$PARTE" = s35 ]; then
      fin "Modo de prueba. El paso: CONFIRMAR=1 PARTE=s35 PASO=csp (SESIONES=$SESIONES PAGINA=$PAGINA FOTOS=$FOTOS)."
    else
      fin "Modo de prueba. Cada paso: CONFIRMAR=1 PARTE=s34 PASO=compartir | ver A= B= | aia A= B= | limpiar B= [A=]."
    fi
    return
  fi
  chk "PASO con CONFIRMAR=1" "$( [ -n "$PASO" ] && echo si || echo no)" si
  corte "PASO"
  if [ -z "${SEGES_STG_PASSWORD:-}" ]; then
    falla "sin la contraseña de los usuarios (SEGES_STG_PASSWORD)"
    corte "contraseña"
  fi
  mkdir -p "$TMP" && chmod 700 "$TMP"
  echo "== 3. Sesión HTTP de U ($STG_URL)"
  JU=$(mktemp "$TMP/tarro.t10.u.XXXXXX")
  r=$(entrar "$U" "$JU")
  chk "sesión de $U" "$( [ "$r" != no ] && echo si || echo no)" si
  corte "sesión"
  case $PARTE/$PASO in
    s36/crear) paso_crear ;;
    s36/ver) paso_ver ;;
    s36/borrar) paso_borrar ;;
    s34/compartir) paso_compartir ;;
    s34/ver) paso_ver_s34 ;;
    s34/aia) paso_aia ;;
    s34/limpiar) paso_limpiar ;;
    s35/csp) paso_csp ;;
  esac
  fin "Pasa las líneas #RES al documento (te_traer.sh)."
}
if confirmar && [ -t 0 ] && [ -z "${SEGES_STG_PASSWORD:-}" ]; then
  read -rsp 'Contraseña de los usuarios seges_stg_: ' SEGES_STG_PASSWORD; echo
fi
export SEGES_STG_PASSWORD="${SEGES_STG_PASSWORD:-}" STG_BD
lanzar "t10-${PARTE:-sin}-${PASO:-prueba}"
