#!/usr/bin/env bash
# t8b_importar.sh (instancia, sin Gemini): S-01 y S-02 por HTTP con AIA, AIA2, NOAI y U2.
#   sin CONFIRMAR: modo de prueba. SELECT de partida en solo lectura y el plan; sin HTTP ni escrituras.
#   CONFIRMAR=1: «Review» de usuarios (U2: is_ai_external_url y una etiqueta de marca ficticia) y de
#     proveedores (proveedor 1, temperature 0.42), una importación que falla (archivo que no es JSON)
#     y S-02 (get_views de las dos pantallas en cuatro asistentes con AIA, AIA2 y NOAI; web_read de la
#     fila de AIA). [ESCRIBE] filas transitorias de los asistentes y sus ir_attachment (json_file);
#     los datos de U2 y del proveedor 1 no cambian.
#   CONFIRMAR=1 APLICAR=1: además, [ESCRIBE] «Apply» de las dos filas revisadas y vuelta atrás con
#     los inversos («Review» y «Apply»): U2 sin el grupo y con su etiqueta, el proveedor 1 con su
#     temperatura. Si un inverso falla, para y dice qué queda por restaurar (ids y campos).
# El INFO «Caches invalidated… ['default']» se cuenta por tramos del log, petición a petición.
# Los valores originales se leen al empezar y no se imprimen. La contraseña de los usuarios se pide
# sin eco (o llega exportada en SEGES_STG_PASSWORD).
set -euo pipefail
. "$(dirname "$0")/comun.sh"
TANDA="STG t8b"
H7=$(c7 "$STG_COMMIT_HEAD")
TMP="$STG_TRABAJO/tmp"
U2=seges_stg_u2
LOGINS="'seges_stg_aia', 'seges_stg_aia2', 'seges_stg_noai', '$U2'"
MARCA=seges_stg_t8b
TEMP_PRUEBA=0.42
PREVIEW=pns_base.view_pns_import_preview_form
RESULT=pns_base.view_pns_operation_result_form
MODELOS="ai.import.users.wizard ai.import.servers.wizard ai.config.backup.wizard ai.skill.import.wizard"
LEER='{"specification":{"result_created":{},"result_updated":{},"result_skipped":{},"result_errors":{}}}'
GRUPO=pns_ai_mcp.group_ai_external_url

aplicar() { [ "${APLICAR:-}" = 1 ]; }
nivel() {
  if ! confirmar; then echo PRUEBA; elif aplicar; then echo "CONFIRMAR APLICAR"; else echo CONFIRMAR; fi
}
md5() { printf '%s' "$1" | md5sum | cut -c1-32; }

# estado de partida y de cada paso, una línea (sin valores; ctid y write_date solo se comparan):
#  1 id de U2 | 2 su ai_mcp_user | 3 ctid | 4 md5(write_date) | 5 md5(etiqueta) | 6 grupo directo
#  7 estado de la clave | 8 md5(hash) | 9 ctid del proveedor 1 | 10 md5(write_date) | 11 temperatura
#  12 activo | 13 filas de ai_import_users_wizard | 14 de ai_import_servers_wizard
#  15 ir_attachment de esos dos modelos | 16 id del grupo | 17 hash no vacío
estado() {
  q <<SQL
WITH u AS (SELECT id FROM res_users WHERE login = '$U2'),
g AS (SELECT res_id AS id FROM ir_model_data WHERE model = 'res.groups'
      AND module = 'pns_ai_mcp' AND name = 'group_ai_external_url')
SELECT (SELECT id FROM u), m.id, m.ctid::text, md5(coalesce(m.write_date::text, '')),
  md5(CASE WHEN m.last_mcp_client_label IS NULL THEN 'N' ELSE 'S' || m.last_mcp_client_label END),
  (SELECT count(*) FROM res_groups_users_rel r
    WHERE r.uid = (SELECT id FROM u) AND r.gid = (SELECT id FROM g)),
  coalesce(m.mcp_api_key_state, ''), md5(coalesce(m.mcp_api_key_hash, '')),
  p.ctid::text, md5(coalesce(p.write_date::text, '')), p.temperature::text, p.active,
  (SELECT count(*) FROM ai_import_users_wizard), (SELECT count(*) FROM ai_import_servers_wizard),
  (SELECT count(*) FROM ir_attachment
    WHERE res_model IN ('ai.import.users.wizard', 'ai.import.servers.wizard')),
  (SELECT id FROM g), coalesce(m.mcp_api_key_hash, '') <> ''
FROM ai_mcp_user m, ai_provider p WHERE m.user_id = (SELECT id FROM u) AND p.id = 1
SQL
}
igual() { # igual <estado A> <estado B> <n>: «igual», «distinto» o «sin dato» si falta en alguno
  local a b
  a=$(campo "$1" "$3"); b=$(campo "$2" "$3")
  if [ "$a" = "sin dato" ] || [ "$b" = "sin dato" ]; then echo "sin dato"
  elif [ "$a" = "$b" ]; then echo igual; else echo distinto; fi
}
resta() { # resta <estado A> <estado B> <n>: B - A del campo n, o «sin dato»
  local a b
  a=$(campo "$1" "$3"); b=$(campo "$2" "$3")
  if printf '%s\n%s\n' "$a" "$b" | grep -qvxE '[0-9]+'; then echo "sin dato"; else echo $((b - a)); fi
}
nuevas() { echo "$(resta "$1" "$2" 13)/$(resta "$1" "$2" 14)/$(resta "$1" "$2" 15)"; }
ncampos() { printf '%s\n' "$1" | head -1 | awk -F'|' '{print NF}'; }
ver() { # ver <estado>: lo que se puede enseñar
  info "U2 $(campo "$1" 1) (ai_mcp_user $(campo "$1" 2)): grupo directo $GRUPO $(campo "$1" 6);" \
    "clave $(campo "$1" 7), $( [ "$(campo "$1" 17)" = t ] && echo 'no vacía' || echo vacía)"
  info "proveedor 1: activo $(campo "$1" 12); filas transitorias: usuarios $(campo "$1" 13)," \
    "proveedores $(campo "$1" 14); ir_attachment de esos asistentes $(campo "$1" 15)"
}
# U2 sin cambios respecto de $E0 (ctid, write_date, etiqueta, grupo, clave)
u2_igual() {
  local E
  E=$(estado)
  chk "$1: ai_mcp_user de U2, ctid / write_date / etiqueta" \
    "$(igual "$E0" "$E" 3)/$(igual "$E0" "$E" 4)/$(igual "$E0" "$E" 5)" igual/igual/igual
  chk "$1: grupo directo de U2" "$(campo "$E" 6)" 0
  chk "$1: clave de U2 (estado / hash)" "$(campo "$E" 7)/$(igual "$E0" "$E" 8)" \
    "$(campo "$E0" 7)/igual"
}
prov_igual() {
  local E
  E=$(estado)
  chk "$1: proveedor 1, ctid / write_date / temperatura" \
    "$(igual "$E0" "$E" 9)/$(igual "$E0" "$E" 10)/$(igual "$E0" "$E" 11)" igual/igual/igual
}

# llamada <tarro> <modelo> <método> <args> <kwargs> <tipo> <rótulo>: deja la línea en RL y el
# número de INFO del tramo de la petición en NI
llamada() {
  local p
  p=$(log_pos)
  RL=$(llamar "$1" "$2" "$3" "$4" "$5" "$6" "${ARCHIVO:-}")
  NI=$(tramo "$p")
  info "$7: $RL; INFO «Caches invalidated… ['default']»: $NI"
}
# crear <modelo> <nombre del archivo> <archivo>: fila del asistente con AIA; su id en WID
crear() {
  ARCHIVO=$3 llamada "$JA" "$1" create \
    "[{\"json_file\":\"@ARCHIVO@\",\"filename\":\"$2\",\"replace_existing\":true}]" '{}' id \
    "create de $1 ($3)"
  WID=""
  if [ "$(campo "$RL" 2)" = OK ]; then WID=$(campo "$RL" 4); fi
  chk "fila de $1 creada ($3)" "$( [ -n "$WID" ] && echo si || echo no)" si
}
# revisar <modelo> <fila> <rótulo>: «Review» con AIA; pantalla de revisión, un INFO y lectura
revisar() {
  llamada "$JA" "$1" action_preview "[[$2]]" '{}' accion "action_preview de $3 (fila $2)"
  chk "Review de $3: pantalla de revisión de la fila" \
    "$(campo "$RL" 2)|$(campo "$RL" 6)|$(campo "$RL" 7)" "OK|$2|$PREVIEW"
  chk "Review de $3: INFO «Caches invalidated… ['default']»" "$NI" 1
  llamada "$JA" "$1" web_read "[[$2]]" "$LEER" lectura "web_read de la fila $2 (AIA)"
  chk "Review de $3: 0 creados, 1 a reemplazar, sin errores" \
    "$(campo "$RL" 2)|$(campo "$RL" 5)|$(campo "$RL" 6)|$(campo "$RL" 8)" "OK|0|1|vacío"
}
# aplicar_fila <modelo> <fila> <rótulo>: «Apply» con AIA; pantalla de resultado
aplicar_fila() {
  llamada "$JA" "$1" action_import "[[$2]]" '{}' accion "action_import de $3 (fila $2)"
  chk "Apply de $3: pantalla de resultado" "$(campo "$RL" 2)|$(campo "$RL" 7)" "OK|$RESULT"
}
pendiente() {
  local p=""
  [ -z "$PU" ] || p="$PU"
  [ -z "$PP" ] || p="${p:+$p; }$PP"
  printf '%s' "$p"
}
parar() {
  echo "== PENDIENTE de restaurar (ids y campos; los valores originales no se imprimen): $(pendiente)"
  falla "$1"
  corte "$1"
}

plan() {
  echo "== Plan (CONFIRMAR=1; sin APLICAR, los datos no cambian)"
  echo "   1. Sesiones HTTP de AIA, AIA2, NOAI y U2 ($STG_URL)."
  echo "   2. «Review» de usuarios (AIA): fila nueva de ai.import.users.wizard con [U2:"
  echo "      is_ai_external_url true, etiqueta $MARCA]; action_preview; web_read. Esperado: pantalla"
  echo "      de revisión, 1 a reemplazar, 1 INFO; U2 igual (ctid, write_date, etiqueta, sin el grupo,"
  echo "      clave igual) y has_group de U2 en su sesión: False."
  echo "   3. «Review» de proveedores (AIA): [proveedor 1, temperature $TEMP_PRUEBA]. Esperado: 1 a"
  echo "      reemplazar, 1 INFO, proveedor 1 igual (ctid, write_date, temperatura)."
  echo "   4. Importación que falla (AIA): archivo que no es JSON. Esperado: UserError, 0 INFO, nada cambia."
  echo "   5. S-02: get_views de $PREVIEW y $RESULT en $MODELOS"
  echo "      con AIA y AIA2 (la pantalla inyectada) y NOAI (AccessError)."
  echo "   Deja: 2 filas de ai.import.users.wizard, 1 de ai.import.servers.wizard y sus 3 ir_attachment."
  echo "== Con APLICAR=1, además:"
  echo "   6. «Apply» de las filas de 2 y 3: U2 con el grupo y la etiqueta de marca; proveedor 1 a"
  echo "      $TEMP_PRUEBA. Escribe ai_mcp_user, res_groups_users_rel, res_users y ai_provider."
  echo "   7. Inversos con «Review» y «Apply»: U2 sin el grupo y con su etiqueta; proveedor 1 con su"
  echo "      temperatura (write_uid y write_date quedan nuevos). Deja 2 filas transitorias y 2 adjuntos más."
}

main() {
  local E e n u m v jar r ok want
  cab "t8b $(nivel)"
  echo "#STG nivel=$(nivel)"
  trap 'rm -f -- "$TMP"/tarro.t8b.* 2>/dev/null || true' EXIT
  echo "== 1. Comprobaciones previas"
  huellas
  desde_tandas
  chk "web en marcha" "$(web)" 1
  chk "código montado = HEAD" "$(pns_actual)" "$H7"
  chk "árbol que carga el servidor" "$(arbol_web)" "$STG_HUELLA_HEAD"
  chk "log del servidor legible" "$(si test -r "$LOGF")" si
  corte "comprobaciones previas"

  echo "== 2. Partida (SQL en solo lectura)"
  E0=$(estado)
  chk "estado de partida legible (17 campos, una línea)" \
    "$(ncampos "$E0")/$(printf '%s\n' "$E0" | grep -c .)" 17/1
  corte "estado de partida"
  ver "$E0"
  chk "usuarios AIA, AIA2, NOAI y U2 activos" \
    "$(q <<< "SELECT count(*) FROM res_users WHERE active AND login IN ($LOGINS)")" 4
  chk "asistentes de S-02 en ir_model" "$(q <<< "SELECT count(*) FROM ir_model WHERE model IN
    ('ai.import.users.wizard', 'ai.import.servers.wizard', 'ai.config.backup.wizard',
     'ai.skill.import.wizard')")" 4
  chk "U2 con fila en ai_mcp_user" "$( [ "$(campo "$E0" 2)" != "sin dato" ] && echo si || echo no)" si
  chk "U2 sin el grupo directo $GRUPO" "$(campo "$E0" 6)" 0
  chk "clave de U2 generada y no vacía" "$(campo "$E0" 7)/$(campo "$E0" 17)" generated/t
  chk "proveedor 1 activo" "$(campo "$E0" 12)" t
  ETIQ0=$(q <<< "SELECT CASE WHEN m.last_mcp_client_label IS NULL THEN 'N'
    ELSE 'S' || m.last_mcp_client_label END FROM ai_mcp_user m JOIN res_users u ON u.id = m.user_id
    WHERE u.login = '$U2'")
  NOMBRE=$(q <<< "SELECT name FROM ai_provider WHERE id = 1")
  TEMP0=$(q <<< "SELECT temperature::text FROM ai_provider WHERE id = 1")
  chk "etiqueta original de U2 leída (se compara su md5; no se imprime)" \
    "$( [ "$(md5 "$ETIQ0")" = "$(campo "$E0" 5)" ] && echo si || echo no)" si
  chk "etiqueta original distinta de la marca" \
    "$( [ "$ETIQ0" != "S$MARCA" ] && echo si || echo no)" si
  chk "nombre del proveedor 1 único (la importación busca por nombre)" \
    "$(q <<< "SELECT count(*) FROM ai_provider WHERE name = (SELECT name FROM ai_provider
      WHERE id = 1)")/$( [ -n "$NOMBRE" ] && echo leído || echo vacío)" 1/leído
  chk "temperatura original numérica y distinta de $TEMP_PRUEBA" \
    "$(printf '%s' "$TEMP0" | grep -Eqx '[0-9]+(\.[0-9]+)?' && [ "$TEMP0" != "$TEMP_PRUEBA" ] \
      && echo si || echo no)" si
  corte "partida"
  if ! confirmar; then
    plan
    fin "Modo de prueba. Vuelve a lanzarla con CONFIRMAR=1 (y APLICAR=1 para «Apply»)."
    return
  fi
  if [ -z "${SEGES_STG_PASSWORD:-}" ]; then
    falla "sin la contraseña de los usuarios (SEGES_STG_PASSWORD)"
    corte "contraseña"
  fi
  mkdir -p "$TMP" && chmod 700 "$TMP"

  echo "== 3. Sesiones HTTP ($STG_URL)"
  for u in aia aia2 noai u2; do
    jar=$(mktemp "$TMP/tarro.t8b.$u.XXXXXX")
    r=$(entrar "seges_stg_$u" "$jar")
    chk "sesión de seges_stg_$u" "$( [ "$r" != no ] && echo si || echo no)" si
    case $u in aia) JA=$jar ;; aia2) JA2=$jar ;; noai) JN=$jar ;; u2) JU2=$jar ;; esac
  done
  corte "sesiones"

  F4=$F
  echo "== 4. [ESCRIBE: fila transitoria y adjunto] «Review» de usuarios (U2)"
  RPC_LOGIN=$U2 RPC_ETIQ="S$MARCA" RPC_FLAG=1 crear ai.import.users.wizard \
    seges_stg_t8b_usuarios.json usuario
  WU=$WID
  corte "fila de usuarios"
  revisar ai.import.users.wizard "$WU" usuarios
  u2_igual "Review de usuarios"
  llamada "$JU2" res.users has_group "[\"$GRUPO\"]" '{}' bool "has_group de U2 en su sesión"
  chk "Review de usuarios: U2 no gana el grupo (has_group en su sesión)" \
    "$(campo "$RL" 2)|$(campo "$RL" 4)" "OK|False"

  echo "== 5. [ESCRIBE: fila transitoria y adjunto] «Review» de proveedores (proveedor 1)"
  RPC_NOMBRE=$NOMBRE RPC_TEMP=$TEMP_PRUEBA crear ai.import.servers.wizard \
    seges_stg_t8b_proveedores.json proveedor
  WS=$WID
  corte "fila de proveedores"
  revisar ai.import.servers.wizard "$WS" proveedores
  prov_igual "Review de proveedores"

  echo "== 6. [ESCRIBE: fila transitoria y adjunto] Importación que falla (archivo que no es JSON)"
  crear ai.import.users.wizard seges_stg_t8b_roto.json roto
  WF=$WID
  if [ -n "$WF" ]; then
    llamada "$JA" ai.import.users.wizard action_preview "[[$WF]]" '{}' accion \
      "action_preview del archivo roto (fila $WF)"
    chk "importación que falla: UserError" "$(campo "$RL" 2)|$(campo "$RL" 3)" "EXC|UserError"
    chk "importación que falla: sin INFO" "$NI" 0
  fi
  u2_igual "importación que falla"
  prov_igual "importación que falla"

  R01=$(veredicto "$F4")
  F7=$F
  echo "== 7. S-02: pantallas de revisión y de resultado (get_views)"
  for u in aia aia2 noai; do
    case $u in aia) jar=$JA ;; aia2) jar=$JA2 ;; noai) jar=$JN ;; esac
    ok=0
    for m in $MODELOS; do
      for v in $PREVIEW $RESULT; do
        r=$(llamar "$jar" "$m" get_views '[]' \
          "{\"views\":[[false,\"form\"]],\"options\":{},\"context\":{\"form_view_ref\":\"$v\"}}" vista)
        if [ "$u" = noai ]; then
          want="AccessError"; e=$(campo "$r" 3)
        else
          want="OK|si|$( [ "$v" = "$PREVIEW" ] && echo o_pns_import_preview || echo o_pns_op_result)"
          e="$(campo "$r" 2)|$(campo "$r" 4)|$(campo "$r" 6)"
        fi
        [ "$e" = "$want" ] && ok=$((ok + 1))
        echo "   | $u ${m} ${v##*.}: $r" | cut -c1-200
      done
    done
    chk "S-02 $u: las 8 pantallas como se espera ($( [ "$u" = noai ] && echo AccessError \
      || echo 'pantalla inyectada'))" "$ok" 8
  done
  R02=$(veredicto "$F7")
  F10=$F
  E=$(estado)
  ver "$E"
  chk "S-01: filas transitorias nuevas (usuarios / proveedores / adjuntos)" "$(nuevas "$E0" "$E")" \
    "2/1/3"
  [ "$(veredicto "$F10")" = OK ] || R01=FALLA
  res S-01.review "$R01" \
    "AIA por HTTP: usuarios y proveedores sin escribir, 1 INFO cada una; la que falla, UserError y 0 INFO"
  res S-02 "$R02" \
    "get_views de las 2 pantallas en 4 asistentes: AIA y AIA2 las abren; NOAI AccessError"
  if ! aplicar; then
    fin "Sin APLICAR: los datos no han cambiado. «Apply»: CONFIRMAR=1 APLICAR=1."
    return
  fi
  corte "«Review» y S-02 (no se aplica nada)"

  F8=$F
  echo "== 8. [ESCRIBE] «Apply» de las dos filas revisadas"
  MID=$(campo "$E0" 2); UID2=$(campo "$E0" 1); GID=$(campo "$E0" 16)
  PU="ai_mcp_user $MID (last_mcp_client_label) y res_groups_users_rel uid $UID2 gid $GID"
  PU="$PU (is_ai_external_url)"
  PP=""
  aplicar_fila ai.import.users.wizard "$WU" usuarios
  E=$(estado)
  chk "Apply de usuarios: grupo directo / etiqueta de marca" \
    "$(campo "$E" 6)/$( [ "$(campo "$E" 5)" = "$(md5 "S$MARCA")" ] && echo marca || echo otra)" \
    1/marca
  chk "Apply de usuarios: clave de U2 (estado / hash)" "$(campo "$E" 7)/$(igual "$E0" "$E" 8)" \
    "$(campo "$E0" 7)/igual"
  corte "Apply de usuarios"
  PP="ai_provider 1 (temperature)"
  aplicar_fila ai.import.servers.wizard "$WS" proveedores
  E=$(estado)
  chk "Apply de proveedores: temperatura $TEMP_PRUEBA" "$(campo "$E" 11)" "$TEMP_PRUEBA"
  [ "$F" = 0 ] || parar "Apply de proveedores"
  res S-01.apply "$(veredicto "$F8")" "AIA: U2 con el grupo y la marca; proveedor 1 a $TEMP_PRUEBA (después, inversos)"

  F9=$F
  echo "== 9. [ESCRIBE] Inversos: «Review» y «Apply»"
  RPC_LOGIN=$U2 RPC_ETIQ="$ETIQ0" RPC_FLAG=0 crear ai.import.users.wizard \
    seges_stg_t8b_usuarios_inverso.json usuario
  [ -n "$WID" ] || parar "fila del inverso de usuarios"
  revisar ai.import.users.wizard "$WID" "inverso de usuarios"
  aplicar_fila ai.import.users.wizard "$WID" "inverso de usuarios"
  E=$(estado)
  chk "inverso de usuarios: grupo directo / etiqueta original / clave" \
    "$(campo "$E" 6)/$(igual "$E0" "$E" 5)/$(igual "$E0" "$E" 8)" 0/igual/igual
  [ "$F" = 0 ] || parar "inverso de usuarios"
  PU=""
  RPC_NOMBRE=$NOMBRE RPC_TEMP=$TEMP0 crear ai.import.servers.wizard \
    seges_stg_t8b_proveedores_inverso.json proveedor
  [ -n "$WID" ] || parar "fila del inverso de proveedores"
  revisar ai.import.servers.wizard "$WID" "inverso de proveedores"
  aplicar_fila ai.import.servers.wizard "$WID" "inverso de proveedores"
  E=$(estado)
  chk "inverso de proveedores: temperatura original" "$(igual "$E0" "$E" 11)" igual
  [ "$F" = 0 ] || parar "inverso de proveedores"
  PP=""
  ver "$E"
  chk "filas transitorias nuevas en total (usuarios / proveedores / adjuntos)" \
    "$(nuevas "$E0" "$E")" "3/2/5"
  res S-01.inverso "$(veredicto "$F9")" "U2 sin el grupo y con su etiqueta; proveedor 1 con su temperatura"
  fin "Pasa las líneas #RES al documento (te_traer.sh)."
}
if confirmar && [ -t 0 ] && [ -z "${SEGES_STG_PASSWORD:-}" ]; then
  read -rsp 'Contraseña de los usuarios seges_stg_: ' SEGES_STG_PASSWORD; echo
fi
export SEGES_STG_PASSWORD="${SEGES_STG_PASSWORD:-}" STG_BD
lanzar t8b
