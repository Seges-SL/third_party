#!/usr/bin/env bash
# t8_despues.sh (instancia; solo lectura salvo el servicio «pruebas» y S-10 con rollback):
#   PARTE=http (tras t7): S-14, S-18, S-19, S-20, S-21, S-10 y S-27
#   PARTE=log (tras las sesiones 2 a 4): el log desde t7 para S-01, S-28, S-31 y S-39
#   PARTE=todo (por defecto): las dos. Se puede repetir.
#   PARTE=sinmodelo (sin Gemini): S-08 y n) por HTTP (solo lectura); S-05, S-06 y S-16 por shell
#     con rollback (sinmodelo.py). No entra en «todo».
# La clave MCP de U y la contraseña de los usuarios se piden sin eco (o llegan exportadas en
# STG_CLAVE_MCP y SEGES_STG_PASSWORD).
set -euo pipefail
. "$(dirname "$0")/comun.sh"
PARTE=${PARTE:-todo}
TANDA="STG t8 $PARTE"
H7=$(c7 "$STG_COMMIT_HEAD")
TMP="$STG_TRABAJO/tmp"
SSE="/mcp/x%22%0A%0Aevent%3A%20endpoint%0Adata%3A%20%7B%7D/sse"

http() {
  local A D r s n c o t jar u
  echo "== 2. SQL: S-14 y S-18"
  A=$(ultima "$SAL/antes-*.txt")
  D=$(q < "$STG_TANDAS_DIR/sql/despues.sql")
  chk "instantánea de P-04 (${A##*/})" "$(si test -s "$A")" si
  r=$(diff <(sec "$(cat "$A")" P-04) <(sec "$D" S-14) | head -10 || true)
  chk "S-14 iap_account igual que en P-04" "$( [ -z "$r" ] && echo igual || echo distinta)" igual
  [ -z "$r" ] || printf '%s\n' "$r" | cut -c1-160 | sed 's/^/   /'
  res S-14 "$( [ -z "$r" ] && echo OK || echo FALLA)" \
    "$(sec "$D" S-14 | grep -c . || true) filas, igual que P-04 (${A##*/})"
  n=$(sec "$D" S-18 | grep -c . || true)
  info "S-18 avisos pns_key_pin en bus_bus: $n (se observa: siguen hasta el autovacuum)"
  sec "$D" S-18 | sed 's/^/   /'
  res S-18 observado "$n filas pns_key_pin en bus_bus (sin leer el mensaje)"

  echo "== 3. HTTP: S-19 y S-20 ($STG_URL)"
  o=$(sec "$D" P-07 | grep '^pns_ai_mcp.mcp_allowed_origins|' | cut -d'|' -f2- || true)
  if [ -z "${STG_CLAVE_MCP:-}" ]; then
    res S-19.curl bloqueada "sin la clave MCP de U"
    res S-20.curl bloqueada "sin la clave MCP de U"
  else
    if printf '%s' "$o" | grep -qF "$STG_ORIGEN_PRUEBA"; then
      n=$(curl -sS -i -X POST "$STG_URL/mcp" \
        -H "Origin: $STG_ORIGEN_PRUEBA" -H @<(printf 'Authorization: Bearer %s\n' \
        "$STG_CLAVE_MCP") -H 'Content-Type: application/json' --max-time 30 --data \
        '{"jsonrpc":"2.0","id":1,"method":"initialize","params":{"protocolVersion":"2024-11-05",'\
'"capabilities":{},"clientInfo":{"name":"stg","version":"0"}}}' 2>/dev/null | tr -d '\r' \
        | grep -ci '^access-control-allow-origin' || true)
      chk "S-19 una sola Access-Control-Allow-Origin con Origin $STG_ORIGEN_PRUEBA" "$n" 1
      res S-19.curl "$([ "$n" = 1 ] && echo OK || echo FALLA)" "curl con Origin: $n cabeceras"
    else
      info "S-19: $STG_ORIGEN_PRUEBA no está en mcp_allowed_origins [$o]: se añade en Ajustes"
      res S-19.curl bloqueada "origen de prueba sin añadir a mcp_allowed_origins"
    fi
    curl -sS -i --max-time 10 "$STG_URL$SSE" 2>/dev/null | tr -d '\r' > "$TMP/s20" || true
    s=$(head -1 "$TMP/s20" | awk '{print $2}')
    chk "S-20 código de agente hostil: estado HTTP" "$s" 404
    chk "S-20 un solo evento SSE (líneas data:)" "$(grep -c '^data:' "$TMP/s20" || true)" 1
    chk "S-20 «event: endpoint» inyectado" "$(grep -c '^event: endpoint' "$TMP/s20" || true)" 0
    curl -sS -N --max-time 10 -H @<(printf 'Authorization: Bearer %s\n' "$STG_CLAVE_MCP") \
      "$STG_URL/mcp/sse" 2>/dev/null | tr -d '\r' > "$TMP/s20b" || true
    t=$(grep -c '^event: endpoint' "$TMP/s20b" || true)
    chk "S-20 SSE con la clave: event: endpoint" "$( [ "$t" -ge 1 ] && echo si || echo no)" si
    res S-20.curl "$( [ "$s" = 404 ] && [ "$t" -ge 1 ] && echo OK || echo FALLA)" \
      "404 con un evento; endpoint inyectado 0; SSE real $t (falta el cliente SSE real)"
    rm -f -- "$TMP/s20" "$TMP/s20b"
  fi

  echo "== 4. HTTP: S-21 session_file y S-27 /chatboo/providers"
  if [ -z "${SEGES_STG_PASSWORD:-}" ]; then
    res S-21.http bloqueada "sin la contraseña de los usuarios"
    res S-27.json bloqueada "sin la contraseña de los usuarios"
  else
    jar=$(mktemp "$TMP/tarro.XXXXXX")
    if [ -n "$STG_ATT_ID" ]; then
      s=""
      for u in seges_stg_u seges_stg_adm seges_stg_port; do
        : > "$jar"
        t=$(entrar "$u" "$jar")
        c=$(curl -sS -o /dev/null -w '%{http_code}' -b "$jar" --max-time 30 \
          "$STG_URL/pns_ai_mcp/session_file/$STG_ATT_ID" 2>/dev/null || true)
        info "S-21 $u (uid $t): $c"
        s="$s $c"
      done
      chk "S-21 adjunto $STG_ATT_ID con U, ADM y PORT" "${s# }" "404 200 404"
      res S-21.http "$([ "${s# }" = "404 200 404" ] && echo OK || echo FALLA)" \
        "U, ADM y PORT: ${s# } (faltan las descargas en la interfaz)"
    else
      res S-21.http bloqueada "STG_ATT_ID vacío en stg.env"
    fi
    : > "$jar"
    t=$(entrar seges_stg_u "$jar")
    r=$(curl -sS -b "$jar" -H 'Content-Type: application/json' --max-time 30 --data \
      '{"jsonrpc":"2.0","method":"call","params":{}}' "$STG_URL/chatboo/providers" 2>/dev/null \
      | python3 -I -c 'import json, sys
r = json.load(sys.stdin).get("result") or {}
print(r.get("status", "-"), len(r.get("providers") or []))' 2>/dev/null || echo "error")
    info "S-27 /chatboo/providers con U (uid $t): estado y proveedores = $r"
    res S-27.json observado "U: $r (sin cadena se espera 0 proveedores)"
    rm -f -- "$jar"
  fi

  echo "== 5. S-10: servidor MCP que redirige (shell con rollback; servicio «pruebas»)"
  dc --profile pruebas up -d pruebas 2>&1 | sed 's/^/   /'
  r=$(odoo_shell "$STG_TANDAS_DIR/s10_redireccion.py" -e STG_URL_301="$STG_URL_301" 2>/dev/null \
    || true)
  printf '%s\n' "$r" | grep -E '^(S10|==)' | cut -c1-200 | sed 's/^/   | /'
  chk "S-10 error de redirección" "$(printf '%s\n' "$r" | grep -c '^S10|redireccion|' || true)" 1
  chk "S-10 rollback" "$(printf '%s\n' "$r" | grep -cx '== ROLLBACK' || true)" 1
  res S-10 "$(printf '%s\n' "$r" | grep -q '^S10|redireccion|' && echo OK || echo FALLA)" \
    "action_test_connection contra una 301 (equivalente a la interfaz; decisión 270)"
}

# línea «SM|<prefijo>…» de la salida de sinmodelo.py (la primera)
sm() { printf '%s\n' "$R" | grep -F "SM|$1" | head -1 || true; }

sinmodelo() {
  local jar u t r e a b c d sa su f
  echo "== 2. HTTP (solo lectura): S-08 «This month» y n) acciones cliente de Chatboo"
  e=$(q <<< "SELECT coalesce(string_agg(id::text, ',' ORDER BY id), '') FROM ir_act_client
    WHERE tag IN ('chatboo.action', 'chatboo.history.action', 'chatboo.new.action')")
  info "n) acciones cliente chatboo.* en la BD: ids [$e]"
  if [ -z "${SEGES_STG_PASSWORD:-}" ]; then
    res S-08.http bloqueada "sin la contraseña de los usuarios"
    res n.http bloqueada "sin la contraseña de los usuarios"
  else
    jar=$(mktemp "$TMP/tarro.XXXXXX")
    for u in seges_stg_adm seges_stg_u; do
      : > "$jar"
      t=$(entrar "$u" "$jar")
      r=$(llamar "$jar" ai.provider.usage.wizard default_get \
        '[["provider_id","period_label","total_tokens","cost_display","cap_label","remaining_label"]]' \
        '{"context":{"default_provider_id":1}}' claves)
      info "S-08 $u (uid $t), default_get de «This month» del proveedor 1: $r"
      if [ "$u" = seges_stg_adm ]; then sa=$t; a=$(campo "$r" 2); else su=$t; b=$(campo "$r" 3); fi
      r=$(llamar "$jar" ir.actions.client search_read \
        '[[["tag","in",["chatboo.action","chatboo.history.action","chatboo.new.action"]]],["id"]]' \
        '{}' ids)
      info "n) $u, search_read de ir.actions.client chatboo.*: $r"
      if [ "$u" = seges_stg_adm ]; then c="$(campo "$r" 2)|$(campo "$r" 4)"; else d=$(campo "$r" 3); fi
    done
    rm -f -- "$jar"
    f=$F
    chk "sesión de seges_stg_adm" "$( [ "${sa:-no}" != no ] && echo si || echo no)" si
    chk "sesión de seges_stg_u" "$( [ "${su:-no}" != no ] && echo si || echo no)" si
    chk "S-08 ADM ve «This month» (default_get sin excepción)" "$a" OK
    chk "S-08 U recibe AccessError (por tipo)" "$b" AccessError
    res S-08 "$(veredicto "$f")" "default_get por HTTP: ADM $a, U $b (parche 33)"
    f=$F
    chk "n) ADM lee las acciones cliente de Chatboo" "$c" "OK|${e:-sin dato}"
    chk "n) U no puede leer ir.actions.client (AccessError, por tipo)" "$d" AccessError
    if [ "$(veredicto "$f")" = OK ]; then
      res n.http observado "ADM lee [$e] y U AccessError; falta el clic del menú «Chatboo» con ADM"
    else
      res n.http FALLA "ADM [$c], U [$d]; véanse las comprobaciones"
    fi
  fi

  echo "== 3. Shell con ROLLBACK: S-05, S-06 y S-16 (sinmodelo.py)"
  R=$(odoo_shell "$STG_TANDAS_DIR/sinmodelo.py" 2>/dev/null || true)
  printf '%s\n' "$R" | grep -E '^(SM|==)' | cut -c1-200 | sed 's/^/   | /'
  f=$F
  chk "sinmodelo.py sin errores inesperados" "$(printf '%s\n' "$R" | grep -c '^SM|ERROR' || true)" 0
  chk "sinmodelo.py: pasos «no ejecutado»" "$(printf '%s\n' "$R" | grep -c 'no ejecutado' || true)" 0
  chk "sinmodelo.py: rollback" "$(printf '%s\n' "$R" | grep -cx '== ROLLBACK' || true)" 1
  [ "$F" = "$f" ] || res sinmodelo.py FALLA "errores, pasos sin ejecutar o sin rollback"

  # S-05: por tipo y por efecto (el mensaje del parche, solo como INFO)
  f=$F
  for a in crear cambiar borrar; do
    r=$(sm "S-05|AIA|$a|")
    info "S-05 AIA $a: $(campo "$r" 6)"
    chk "S-05 AIA $a: AccessError (por tipo)" "$(campo "$r" 5)" AccessError
    chk "S-05 AIA $a: sin efecto (filas y la acción de confianza)" "$(campo "$r" 8)" ninguno
  done
  r=$(sm "S-05|ADM|crear|")
  chk "S-05 ADM crea (control)" "$(campo "$r" 5)" OK
  res S-05 "$(veredicto "$f")" \
    "shell con rollback: AIA, tres AccessError del parche 32 sin efecto; ADM crea (control)"

  # S-06: por tipo y por efecto
  f=$F
  r=$(sm "S-06|fila|4|revertible|"); chk "S-06 fila 4 revertible" "$(campo "$r" 6)" si
  r=$(sm "S-06|revertir|"); chk "S-06 AIA revierte la fila 4 (sin excepción)" "$(campo "$r" 4)" OK
  r=$(sm "S-06|fila|4|estado tras revertir|")
  chk "S-06 fila 4 tras revertir" "$(campo "$r" 6)" reverted
  t=$(printf '%s\n' "$R" | grep -F 'SM|S-06|registro|' || true)
  chk "S-06 registros con el valor de antes (iguales / distintos)" \
    "$(printf '%s\n' "$t" | grep -c 'igual al antes' || true)/$(printf '%s\n' "$t" \
      | grep -c 'distinto' || true)" "1/0"
  r=$(sm "S-06|fila de deshacer|")
  info "S-06 fila de deshacer: $(campo "$r" 4)"
  chk "S-06 fila de deshacer no reversible" "$(campo "$r" 6)" no
  r=$(sm "S-06|revertir la de deshacer|")
  info "S-06 revertir la de deshacer: $(campo "$r" 5)"
  chk "S-06 revertir la de deshacer: UserError (por tipo; :453)" "$(campo "$r" 4)" UserError
  r=$(sm "S-06|tras el 2.º intento|")
  chk "S-06 tras el 2.º intento: fila 4 sigue reverted" "$(campo "$r" 5)" reverted
  chk "S-06 tras el 2.º intento: la fila de deshacer no cambia" "$(campo "$r" 7)" "sin cambios"
  chk "S-06 tras el 2.º intento: filas nuevas en el diario" "$(campo "$r" 9)" 0
  r=$(sm "S-06|papelera|en cuarentena|"); chk "S-06 papelera: en cuarentena" "$(campo "$r" 5)" 0
  r=$(sm "S-06|papelera|borradas|"); chk "S-06 vaciar la papelera: borradas" "$(campo "$r" 5)" 0
  res S-06 "$(veredicto "$f")" \
    "shell con rollback (AIA): fila 4 revertida; la de deshacer, UserError sin efecto; papelera 0"

  # S-16: ADM y AIA2 exportan (is_admin) y los campos de clave salen vacíos; AIA, UserError
  f=$F
  r=$(sm "S-16|bd|ai.api.key.wizard|filas|"); b=$(campo "$r" 6)
  info "S-16 filas de ai.api.key.wizard en la BD: $b"
  for a in generated_key manual_key mcp_user_id/mcp_api_key_hash mcp_user_id/login; do
    r=$(sm "S-16|bd|ai.api.key.wizard|$a|")
    info "S-16 en la BD, filas con $a llenas (recuento SQL): $(campo "$r" 7)"
    chk "S-16 recuento SQL de $a impreso (número)" \
      "$(campo "$r" 7 | grep -qxE '[0-9]+' && echo número || campo "$r" 7)" número
  done
  c=$(campo "$(sm "S-16|bd|ai.api.key.wizard|mcp_user_id/login|")" 7)
  for a in pin supplied_key; do
    r=$(sm "S-16|bd|ai.key.pin.ask|$a|")
    chk "S-16 fila ficticia en la BD, antes de exportar: $a lleno" "$(campo "$r" 7)" 1
  done
  r=$(sm "S-16|ai.key.pin.ask|fila ficticia|"); info "S-16 fila ficticia de ai.key.pin.ask: $(campo "$r" 5)"
  chk "S-16 fila ficticia de ai.key.pin.ask creada" \
    "$(campo "$r" 5 | grep -qxE '[0-9]+' && echo si || echo no)" si
  for u in ADM AIA2; do
    r=$(sm "S-16|acceso|$u|")
    info "S-16 $u: is_admin $(campo "$r" 6), group_allow_export $(campo "$r" 8), vía $(campo "$r" 10)"
    chk "S-16 $u puede exportar (is_admin o group_allow_export)" \
      "$( [ "$(campo "$r" 6)" = si ] || [ "$(campo "$r" 8)" = si ] && echo si || echo no)" si
    r=$(sm "S-16|$u|ai.api.key.wizard|filas exportadas|")
    chk "S-16 $u: filas exportadas de ai.api.key.wizard" "$(campo "$r" 6)" "$b"
    for a in generated_key manual_key mcp_user_id/mcp_api_key_hash; do
      r=$(sm "S-16|$u|ai.api.key.wizard|$a|")
      chk "S-16 $u: export_data de $a, celdas llenas" "$(campo "$r" 7)" 0
    done
    r=$(sm "S-16|$u|ai.api.key.wizard|mcp_user_id/login|")
    chk "S-16 $u: control mcp_user_id/login exportado (celdas llenas = BD)" "$(campo "$r" 7)" "$c"
    for a in pin supplied_key; do
      r=$(sm "S-16|$u|ai.key.pin.ask|$a|")
      chk "S-16 $u: ai.key.pin.ask $a exportado" "$(campo "$r" 6)" vacío
    done
    r=$(sm "S-16|$u|ai.key.pin.ask|login|")
    chk "S-16 $u: ai.key.pin.ask login (control)" "$(campo "$r" 6)" "no vacío"
  done
  res S-16 "$(veredicto "$f")" \
    "export_data (nativa) con ADM y AIA2 (is_admin), con rollback: claves vacías, control lleno; la portable no aplica"
  f=$F
  r=$(sm "S-16|acceso|AIA|")
  info "S-16 AIA: is_admin $(campo "$r" 6), group_allow_export $(campo "$r" 8), vía $(campo "$r" 10)"
  chk "S-16 AIA sin is_admin ni group_allow_export" "$(campo "$r" 6)/$(campo "$r" 8)" no/no
  r=$(sm "S-16|AIA|ai.api.key.wizard|export_data|")
  info "S-16 AIA export_data: $(campo "$r" 7)"
  chk "S-16 AIA: export_data da UserError (por tipo)" "$(campo "$r" 6)" UserError
  res S-16.aia "$(veredicto "$f")" "AIA, sin is_admin ni group_allow_export: export_data da UserError"
}

registro() {
  local off sz L n
  echo "== 6. Log del servidor desde t7"
  read -r off _ < "$SAL/t7_offset.txt" || off=0
  sz=$(log_pos)
  chk "el log no se ha rotado desde t7" "$( [ "$sz" -ge "$off" ] && echo si || echo no)" si
  corte "log"
  L=$(nueva "$SAL/servidor" .log)
  tail -c +"$((off + 1))" "$LOGF" > "$L"
  info "log desde t7: $L ($(grep -c . "$L") líneas)"
  n=$(grep -E '^[0-9-]+ [0-9:,]+ [0-9]+ (ERROR|CRITICAL) ' "$L" \
    | grep -vc 'hidden from the client' || true)
  chk "ERROR o CRITICAL fuera de S-28" "$n" 0
  grep -E '^[0-9-]+ [0-9:,]+ [0-9]+ (ERROR|CRITICAL) ' "$L" | grep -v 'hidden from the client' \
    | sed 's/^[0-9-]* [0-9:,]* [0-9]* //' | cut -c1-140 | sort | uniq -c | head -10 \
    | sed 's/^/   /' || true
  n=$(grep -c "Caches invalidated, signaling through the database: \['default'\]" "$L" || true)
  info "S-01 «Caches invalidated… ['default']»: $n (una por cada «Review»)"
  res S-01.log observado "$n líneas «Caches invalidated… ['default']» (compáralas con las Review)"
  n=$(grep -c 'hidden from the client' "$L" || true)
  info "S-28 «hidden from the client»: $n"
  res S-28.log "$([ "$n" -gt 0 ] && echo OK || echo 'no aplica')" "$n líneas con su traza"
  n=$(grep -E ' (ERROR|CRITICAL) ' "$L" | grep -cE 'chatboo.session|ir.attachment|unlink' || true)
  chk "S-31 ERROR al borrar sesiones o adjuntos" "$n" 0
  res S-31.log "$([ "$n" = 0 ] && echo OK || echo FALLA)" "$n ERROR de sesiones o adjuntos"
  n=$(grep -c 'Chatboo canvas: the page kept' "$L" || true)
  info "S-39 «Chatboo canvas: the page kept»: $n"
  grep -o 'Chatboo canvas: the page kept .*' "$L" | cut -c1-100 | sort | uniq -c \
    | sed 's/^/   /' || true
  res S-39.log observado "$n líneas «the page kept»"
}

main() {
  cab "t8 $PARTE"
  echo "== 1. Comprobaciones previas"
  huellas
  desde_tandas
  chk "t7 con TODO OK" "$(grep -lx '== STG t7: TODO OK. Sigue con la sesión 2 y t8 PARTE=http.' \
    "$SAL"/t7-*.txt 2>/dev/null | grep -c . | sed 's/^[1-9][0-9]*$/1/' || true)" 1
  chk "web en marcha" "$(web)" 1
  chk "código montado = HEAD" "$(pns_actual)" "$H7"
  chk "árbol que carga el servidor" "$(arbol_web)" "$STG_HUELLA_HEAD"
  corte "comprobaciones previas"
  mkdir -p "$TMP" && chmod 700 "$TMP"
  case "$PARTE" in
    http) http ;;
    log) registro ;;
    todo) http; registro ;;
    sinmodelo) sinmodelo ;;
    *) echo "PARTE=http|log|todo|sinmodelo"; exit 1 ;;
  esac
  fin "Pasa las líneas #RES al documento (te_traer.sh)."
}
if [ "$PARTE" != log ] && [ -t 0 ]; then
  if [ "$PARTE" != sinmodelo ] && [ -z "${STG_CLAVE_MCP:-}" ]; then
    read -rsp 'Clave MCP de seges_stg_u (vacía: S-19 y S-20 bloqueadas): ' STG_CLAVE_MCP; echo
  fi
  if [ -z "${SEGES_STG_PASSWORD:-}" ]; then
    read -rsp 'Contraseña de los usuarios seges_stg_ (vacía: S-21, S-08 y n) bloqueadas): ' \
      SEGES_STG_PASSWORD; echo
  fi
fi
export STG_CLAVE_MCP="${STG_CLAVE_MCP:-}" SEGES_STG_PASSWORD="${SEGES_STG_PASSWORD:-}" STG_BD
lanzar "t8-$PARTE"
