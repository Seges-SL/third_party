#!/usr/bin/env bash
# t8_despues.sh (instancia; solo lectura salvo el servicio «pruebas» y S-10 con rollback):
#   PARTE=http (tras t7): S-14, S-18, S-19, S-20, S-21, S-10 y S-27
#   PARTE=log (tras las sesiones 2 a 4): el log desde t7 para S-01, S-28, S-31 y S-39
#   PARTE=todo (por defecto): las dos. Se puede repetir.
# La clave MCP de U y la contraseña de los usuarios se piden sin eco (o llegan exportadas en
# STG_CLAVE_MCP y SEGES_STG_PASSWORD).
set -euo pipefail
. "$(dirname "$0")/comun.sh"
PARTE=${PARTE:-todo}
TANDA="STG t8 $PARTE"
H7=$(c7 "$STG_COMMIT_HEAD")
TMP="$STG_TRABAJO/tmp"
SSE="/mcp/x%22%0A%0Aevent%3A%20endpoint%0Adata%3A%20%7B%7D/sse"

json() { # json <login>: cuerpo de /web/session/authenticate, sin poner la contraseña en argv
  L="$1" python3 -I -c 'import json, os
print(json.dumps({"jsonrpc": "2.0", "params": {"db": os.environ["STG_BD"],
      "login": os.environ["L"], "password": os.environ["SEGES_STG_PASSWORD"]}}))'
}
entrar() { # entrar <login> <tarro>: uid de la sesión, o «no»
  json "$1" | curl -sS -c "$2" -H 'Content-Type: application/json' --data @- --max-time 30 \
    "$STG_URL/web/session/authenticate" 2>/dev/null | python3 -I -c 'import json, sys
r = json.load(sys.stdin).get("result") or {}
print(r.get("uid") or "no")' 2>/dev/null || echo no
}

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
    *) echo "PARTE=http|log|todo"; exit 1 ;;
  esac
  fin "Pasa las líneas #RES al documento (te_traer.sh)."
}
if [ "$PARTE" != log ] && [ -t 0 ]; then
  if [ -z "${STG_CLAVE_MCP:-}" ]; then
    read -rsp 'Clave MCP de seges_stg_u (vacía: S-19 y S-20 bloqueadas): ' STG_CLAVE_MCP; echo
  fi
  if [ -z "${SEGES_STG_PASSWORD:-}" ]; then
    read -rsp 'Contraseña de los usuarios seges_stg_ (vacía: S-21 bloqueada): ' \
      SEGES_STG_PASSWORD; echo
  fi
fi
export STG_CLAVE_MCP="${STG_CLAVE_MCP:-}" SEGES_STG_PASSWORD="${SEGES_STG_PASSWORD:-}" STG_BD
lanzar "t8-$PARTE"
