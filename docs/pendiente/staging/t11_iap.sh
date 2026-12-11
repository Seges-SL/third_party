#!/usr/bin/env bash
# t11_iap.sh (instancia): neutraliza los endpoints de IAP y de los servicios de odoo.com de la réplica
# (decisión de Sergio, 11/12/2026, antes de S-14 y del turno 4 de S-13). La red de la réplica tiene
# salida a Internet y `odoo neutralize` solo pone `+disabled` en los tokens de iap_account: con los
# endpoints de fábrica, una llamada que se escapara enviaría a odoo.com el database.uuid de la copia.
#
# Parámetros (ir.config_parameter) que deciden un endpoint externo en los módulos instalados (core
# 17.0-20260908 del contenedor web; ninguno en los addons montados):
#   iap.endpoint                       iap                   iap/tools/iap_tools.py:97
#   enrich.endpoint                    iap (crm_iap_enrich)  iap/models/iap_enrich_api.py:19
#   iap.partner_autocomplete.endpoint  partner_autocomplete  partner_autocomplete/models/
#                                                           iap_autocomplete_api.py:33
#   reveal.endpoint                    crm_iap_mine          crm_iap_mine/models/
#                                                           crm_iap_lead_mining_request.py:269
#   iap_vies.endpoint                  base_vat              base_vat/models/res_partner.py:264
#   sms.endpoint                       sms                   sms/tools/sms_api.py:45
#   snailmail.endpoint                 snailmail             snailmail/models/snailmail_letter.py:382
#   web_editor.media_library_endpoint  web_editor            web_editor/controllers/main.py:785 y :808
#   web_editor.olg_api_endpoint        web_editor            web_editor/controllers/main.py:870
# Cada uno se pone a NEUTRO (dominio reservado .invalid, RFC 6761: no resuelve). iap_vies.endpoint con
# un valor que no sea el de fábrica lanza UserError («Invalid IAP VIES endpoint», res_partner.py:265-266)
# solo si una compañía activa VIES (hoy ninguna): falla sin red, que es lo que se quiere.
#
# sin CONFIRMAR (la lanza el agente): solo lectura. De cada parámetro, si existe y si su valor es el
#   de fábrica, el neutralizado u otro (sin mostrar el valor), y lo que haría.
# CONFIRMAR=1 (Sergio): [ESCRIBE] en una transacción, INSERT … ON CONFLICT (key) de los que falten
#   (el camino de t3 para web.base.url) y nextval('base_cache_signaling_default'), lo mismo que
#   Registry.signal_changes() (odoo/modules/registry.py:876-881): el servidor en marcha vacía la caché
#   de get_param (@ormcache) en su siguiente petición (http.py:1963, check_signaling). odoo shell no
#   llama a signal_changes() (odoo/cli/shell.py:112-123): por eso no se usa set_param como en t9.
#   Después: los 9 con NEUTRO, iap_account igual (y sus tokens +disabled), ninguna otra fila de
#   ir_config_parameter cambiada, y un GET de /web/login que hace al servidor leer la señal (lo dice
#   su log con «Invalidating caches after database signaling»).
# Idempotente: si ya están todos neutralizados, no escribe y lo dice. Un valor «otro» (ni el de
# fábrica ni NEUTRO) es FALLO y no se toca: decide Sergio.
# Salida sin valores, tokens ni huellas: estados, recuentos y booleanos.
set -euo pipefail
. "$(dirname "$0")/comun.sh"
TANDA="STG t11"
NEUTRO=http://iap-neutralizado.invalid
NEUTRO_HOST=iap-neutralizado.invalid
# clave|módulo que la lee|valores de fábrica (separados por espacios)
PARAMS=(
  "iap.endpoint|iap|https://iap.odoo.com"
  "enrich.endpoint|iap|https://iap-services.odoo.com"
  "iap.partner_autocomplete.endpoint|partner_autocomplete|https://partner-autocomplete.odoo.com"
  "reveal.endpoint|crm_iap_mine|https://iap-services.odoo.com"
  "iap_vies.endpoint|base_vat|https://vies.api.odoo.com https://vies.test.odoo.com"
  "sms.endpoint|sms|https://sms.api.odoo.com"
  "snailmail.endpoint|snailmail|https://iap-snailmail.odoo.com"
  "web_editor.media_library_endpoint|web_editor|https://media-api.odoo.com"
  "web_editor.olg_api_endpoint|web_editor|https://olg.api.odoo.com"
)
CLAVES=$(for p in "${PARAMS[@]}"; do printf "'%s'," "${p%%|*}"; done | sed 's/,$//')

# estado <clave> <valores de fábrica>: no existe | fábrica | neutralizado | otro (nunca el valor)
estado() {
  local f r
  f=$(printf "'%s'," $2 | sed 's/,$//')
  r=$(q <<< "SELECT CASE WHEN value = '$NEUTRO' THEN 'neutralizado' WHEN value IN ($f)
    THEN 'fábrica' ELSE 'otro' END FROM ir_config_parameter WHERE key = '$1'")
  printf '%s\n' "${r:-no existe}"
}
modulo() { q <<< "SELECT coalesce(max(state), 'no existe') FROM ir_module_module WHERE name = '$1'"; }
# el resto de ir_config_parameter: filas | huella de clave, valor y write_date (no se muestra)
resto() {
  q <<< "SELECT count(*), md5(coalesce(string_agg(key || '=' || coalesce(value, '') || '@'
    || write_date::text, ';' ORDER BY key), '')) FROM ir_config_parameter WHERE key NOT IN ($CLAVES)"
}
# iap_account: filas | con +disabled | huella de token y write_date (no se muestra)
tokens() {
  q <<< "SELECT count(*), count(*) FILTER (WHERE account_token LIKE '%+disabled'),
    md5(coalesce(string_agg(id || ':' || coalesce(account_token, '') || '@' || write_date::text, ';'
    ORDER BY id), '')) FROM iap_account"
}
# sin_disabled <línea de tokens>: filas sin +disabled (o «sin dato» si el SELECT no da números)
sin_disabled() {
  local n d
  n=$(campo "$1" 1)
  d=$(campo "$1" 2)
  if numero "$n" && numero "$d"; then echo $(( n - d )); else echo "sin dato"; fi
}
numero() { printf '%s' "$1" | grep -Eqx '[0-9]+'; }
senal() { q <<< "SELECT last_value FROM base_cache_signaling_default"; }
# si el nombre de NEUTRO no resuelve desde el contenedor web (sin conexión: solo la resolución)
no_resuelve() {
  if dc exec -T web python3 -I -c "import socket; socket.getaddrinfo('$NEUTRO_HOST', 80)" \
    > /dev/null 2>&1; then echo no; else echo si; fi
}

main() {
  local p k m f e n t0 t1 r0 r1 s0 s1 pend="" pos c
  cab "t11 $(modo)"
  echo "== 1. Comprobaciones previas"
  huellas
  desde_tandas
  chk "BD en marcha" "$(bd_en_marcha)" 1
  chk "la BD existe" "$(bd_existe)" 1
  chk "ensayo parado ($STG_OTRO_PROYECTO)" "$(otro)" 0
  corte "comprobaciones previas"
  chk "database.is_neutralized" \
    "$(q <<< "SELECT value FROM ir_config_parameter WHERE key = 'database.is_neutralized'")" true
  t0=$(tokens)
  info "iap_account: $(campo "$t0" 1) filas"
  chk "iap_account: tokens sin +disabled" "$(sin_disabled "$t0")" 0
  if [ "$(web)" = 1 ]; then
    chk "$NEUTRO_HOST no resuelve desde el contenedor web" "$(no_resuelve)" si
  else
    info "web parada: sin comprobar la resolución de $NEUTRO_HOST ni la señal de caché"
  fi
  corte "comprobaciones previas"

  echo "== 2. Parámetros (solo lectura; sin valores)"
  for p in "${PARAMS[@]}"; do
    IFS='|' read -r k m f <<< "$p"
    e=$(estado "$k" "$f")
    case $e in
      neutralizado) echo "OK      $k ($m, $(modulo "$m")): neutralizado; no se toca" ;;
      'no existe') info "$k ($m, $(modulo "$m")): no existe (vale el de fábrica); lo crearía"
        pend="$pend $k" ;;
      fábrica) info "$k ($m, $(modulo "$m")): valor de fábrica; lo cambiaría"
        pend="$pend $k" ;;
      *) falla "$k ($m): valor distinto del de fábrica y del neutralizado ($e); no se toca: decide Sergio" ;;
    esac
  done
  corte "parámetros"
  r0=$(resto)
  s0=$(senal)
  info "resto de ir_config_parameter: $(campo "$r0" 1) filas (huella guardada, no se muestra)"
  info "base_cache_signaling_default: $s0"
  if [ -z "$pend" ]; then
    cabd "IAP neutralizado" "t11: ya estaban los ${#PARAMS[@]}; sin escribir"
    fin "Ya están neutralizados los ${#PARAMS[@]}: no se ha tocado nada."
    return
  fi
  n=$(printf '%s\n' $pend | grep -c .)
  if ! confirmar; then
    echo "== 3. Plan (CONFIRMAR=1)"
    echo "   [ESCRIBE] en una transacción: $n parámetros a $NEUTRO (INSERT … ON CONFLICT (key))"
    echo "   y nextval('base_cache_signaling_default'); después, GET /web/login para que el servidor"
    echo "   lea la señal, y las comprobaciones: $n con el valor neutralizado, iap_account igual,"
    echo "   resto de ir_config_parameter igual, señal avanzada y log sin ERROR ni «iap jsonrpc»."
    fin "Modo de prueba. Para escribir: CONFIRMAR=1 bash t11_iap.sh"
    return
  fi

  echo "== 3. [ESCRIBE] $n parámetros a $NEUTRO y señal de caché"
  pos=$(log_pos)
  {
    echo "BEGIN;"
    echo "INSERT INTO ir_config_parameter (key, value, create_uid, write_uid, create_date, write_date)"
    echo "VALUES"
    for k in $pend; do echo "  ('$k', '$NEUTRO', 1, 1, now(), now()),"; done | sed '$ s/,$//'
    echo "ON CONFLICT (key) DO UPDATE SET value = EXCLUDED.value, write_uid = 1, write_date = now()"
    echo "WHERE ir_config_parameter.value IS DISTINCT FROM EXCLUDED.value;"
    echo "SELECT nextval('base_cache_signaling_default');"
    echo "COMMIT;"
  } | stgsqlw > /dev/null
  echo "== 4. Comprobaciones después"
  for p in "${PARAMS[@]}"; do
    IFS='|' read -r k m f <<< "$p"
    chk "$k" "$(estado "$k" "$f")" neutralizado
  done
  t1=$(tokens)
  chk "iap_account: mismas filas, tokens y write_date" \
    "$( [ "$t1" = "$t0" ] && echo igual || echo distinto)" igual
  chk "iap_account: tokens sin +disabled" "$(sin_disabled "$t1")" 0
  r1=$(resto)
  chk "resto de ir_config_parameter: filas" "$(campo "$r1" 1)" "$(campo "$r0" 1)"
  chk "resto de ir_config_parameter: clave, valor y write_date" \
    "$( [ "$r1" = "$r0" ] && echo igual || echo distinto)" igual
  s1=$(senal)
  chk "señal de caché avanzada" "$( [ "$s1" -gt "$s0" ] && echo si || echo no)" si
  if [ "$(web)" = 1 ]; then
    c=$(curl -s -o /dev/null -w '%{http_code}' --max-time 30 "$STG_URL/web/login" || true)
    info "GET /web/login: $c"
    sleep 2
    e=$(tail -c +"$(( pos + 1 ))" "$LOGF" 2>/dev/null || true)
    chk "el servidor ha leído la señal («Invalidating caches after database signaling»)" \
      "$(printf '%s\n' "$e" | grep -cF 'Invalidating caches after database signaling' \
        | awk '{print ($1 > 0) ? "si" : "no"}')" si
    chk "log del tramo: ERROR o CRITICAL" \
      "$(printf '%s\n' "$e" | grep -cE '^[0-9-]+ [0-9:,]+ [0-9]+ (ERROR|CRITICAL) ' || true)" 0
    chk "log del tramo: «iap jsonrpc»" "$(printf '%s\n' "$e" | grep -c 'iap jsonrpc' || true)" 0
  else
    info "web parada: leerá los valores al arrancar (sin caché que vaciar)"
  fi
  cabd "IAP neutralizado" \
    "t11: $n de ${#PARAMS[@]} escritos a $NEUTRO; $( [ "$F" = 0 ] && echo OK || echo FALLA)"
  fin "Pasa la línea #CAB al documento."
}
lanzar "t11-$( confirmar && echo confirmar || echo prueba)"
