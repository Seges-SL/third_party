#!/usr/bin/env bash
# t12_recuento.sh (instancia): recuento entre turnos de los casos con modelo (regla del día 4: un
# minuto entre turnos y, en los casos de varios turnos, el recuento antes del siguiente).
# Solo lectura: SELECT con default_transaction_read_only y el log del servidor; no escribe en la BD
# ni en la réplica. Salida sin datos: ids, recuentos y estados.
#
# PASO=marca (por defecto): imprime la marca de partida, en una línea que se pega tal cual en
#   DESDE=…: ai_log=<id>,async=<id>,plan=<id>,byte=<n> (máximos de ai_log, chatboo_async_request y
#   ai_safe_operation, y tamaño del log), con la hora UTC.
# PASO=cuenta DESDE='ai_log=…,async=…,plan=…,byte=…': desde esa marca,
#   - ai_log: llm_response por proveedor, provider_failover, endpoints y turnos (id > DESDE_LOG);
#   - planes y peticiones asíncronas nuevos (por id, con su estado);
#   - log del servidor desde el byte, por avisos (un 429 cuenta una vez; sin fecha, hora ni PID, así
#     que el «,429» de los milisegundos o un PID 429 no cuentan): ERROR/CRITICAL, Traceback,
#     429 o RESOURCE_EXHAUSTED e «iap jsonrpc»;
#   - cuota del día (desde las 08:00 UTC): llm_response por proveedor y lo que queda hasta 18.
# Los proveedores 1 (Flash) y 2 (Lite) son los del staging (día 1, 10/12/2026).
# Líneas para el documento: #CAB|t12 marca|<marca> y #CAB|t12 recuento|<resumen> (las reúne te_traer.sh).
set -euo pipefail
. "$(dirname "$0")/comun.sh"
TANDA="STG t12"
PASO=${PASO:-marca}
TOPE=18

# las 08:00 UTC de hoy, o las de ayer si todavía no han llegado
renovacion() {
  if [ "$(date -u +%H)" -ge 8 ]; then date -u +'%F 08:00:00'
  else date -u -d yesterday +'%F 08:00:00'; fi
}
# log desde el byte $1, un aviso por línea (log_avisos de comun.sh)
log_tramo() { tail -c +"$(( $1 + 1 ))" "$LOGF" 2>/dev/null | log_avisos || true; }

main() {
  cab "t12 $PASO $(modo)"
  if [ "$PASO" = marca ]; then
    local m
    m="$(q <<< "SELECT 'ai_log=' || coalesce((SELECT max(id) FROM ai_log), 0)
      || ',async=' || coalesce((SELECT max(id) FROM chatboo_async_request), 0)
      || ',plan=' || coalesce((SELECT max(id) FROM ai_safe_operation), 0)"),byte=$(log_pos)"
    echo "#MARCA|$m|$(date -u +%FT%TZ)"
    cabd "t12 marca" "$m"
    fin "Lanza el turno; después, PASO=cuenta DESDE='<el texto entre las dos | de #MARCA>'."
    return
  fi
  local r t d DESDE_LOG DESDE_ASYNC DESDE_PLAN DESDE_BYTE
  d=${DESDE:?falta DESDE (la marca de PASO=marca)}
  [[ "$d" =~ ^ai_log=([0-9]+),async=([0-9]+),plan=([0-9]+),byte=([0-9]+)$ ]] \
    || { falla "DESDE con otra forma: [$d]"; fin; return; }
  DESDE_LOG=${BASH_REMATCH[1]} DESDE_ASYNC=${BASH_REMATCH[2]}
  DESDE_PLAN=${BASH_REMATCH[3]} DESDE_BYTE=${BASH_REMATCH[4]}
  r=$(q <<SQL
BEGIN TRANSACTION READ ONLY;
\echo '## LLM'
SELECT coalesce(provider_id::text, '-'), count(*), min(create_date)::time(0), max(create_date)::time(0)
  FROM ai_log WHERE id > $DESDE_LOG AND endpoint = 'llm_response' GROUP BY 1 ORDER BY 1;
\echo '## FAILOVER'
SELECT count(*) FROM ai_log WHERE id > $DESDE_LOG AND endpoint = 'provider_failover';
\echo '## ENDPOINTS'
SELECT endpoint, count(*) FROM ai_log WHERE id > $DESDE_LOG GROUP BY 1 ORDER BY 1;
\echo '## TURNOS'
SELECT count(DISTINCT turn), min(id), max(id) FROM ai_log WHERE id > $DESDE_LOG;
\echo '## PLANES'
SELECT id, status, operation_type, model_name, records_count FROM ai_safe_operation
 WHERE id > $DESDE_PLAN ORDER BY id;
\echo '## ASYNC'
SELECT id, session_id, state FROM chatboo_async_request WHERE id > $DESDE_ASYNC ORDER BY id;
\echo '## DIA'
SELECT provider_id, count(*) FROM ai_log
 WHERE endpoint = 'llm_response' AND create_date >= '$(renovacion)' GROUP BY 1 ORDER BY 1;
ROLLBACK;
SQL
)
  echo "== ai_log desde el id $DESDE_LOG"
  info "llm_response por proveedor (proveedor|n|primera|última): $(sec "$r" LLM | una)"
  info "endpoints: $(sec "$r" ENDPOINTS | una)"
  info "turnos|primer id|último id: $(sec "$r" TURNOS)"
  chk "provider_failover" "$(sec "$r" FAILOVER)" 0
  echo "== planes y peticiones del tramo"
  info "ai_safe_operation (id|estado|tipo|modelo|registros): $(sec "$r" PLANES | una)"
  info "chatboo_async_request (id|sesión|estado): $(sec "$r" ASYNC | una)"
  echo "== log del servidor desde el byte $DESDE_BYTE (hasta $(log_pos))"
  t=$(log_tramo "$DESDE_BYTE")
  chk "ERROR o CRITICAL" "$(printf '%s\n' "$t" | grep -cE '^(ERROR|CRITICAL) ' || true)" 0
  chk "Traceback" "$(printf '%s\n' "$t" | grep -c 'Traceback' || true)" 0
  chk "429 o RESOURCE_EXHAUSTED" "$(printf '%s\n' "$t" | grep -v ' werkzeug: ' \
    | grep -cE '(^|[^0-9])429([^0-9]|$)|RESOURCE_EXHAUSTED' || true)" 0
  chk "iap jsonrpc" "$(printf '%s\n' "$t" | grep -c 'iap jsonrpc' || true)" 0
  echo "== cuota del día (desde las $(renovacion) UTC; tope de la regla: $TOPE)"
  local p n dia=""
  for p in 1 2; do
    n=$(sec "$r" DIA | awk -F'|' -v p="$p" '$1 == p {print $2}')
    info "proveedor $p: ${n:-0} llm_response; quedan $(( TOPE - ${n:-0} )) hasta $TOPE"
    dia="${dia:+$dia }$p=${n:-0}"
  done
  cabd "t12 recuento" "desde $d: llm_response $(sec "$r" LLM | cut -d'|' -f1,2 | una); $F fallo(s); día $dia"
  fin
}
lanzar "t12-$PASO"
