#!/usr/bin/env bash
# te_traer.sh (equipo): trae las salidas de la instancia y comprueba sus huellas (indice.txt).
# Local (STG_DESTINO=local): solo comprueba $STG_TRABAJO/salidas. VPS: scp a $STG_TRABAJO/vps/.
# Las salidas pueden llevar datos del cliente: no van al repo; al documento, solo las #RES.
set -euo pipefail
. "$(dirname "$0")/comun.sh"
TANDA="STG te"

main() {
  cab te
  local D
  if [ "$STG_DESTINO" = vps ]; then
    [ -n "${VPS_PORT:-}" ] && [ -n "${VPS_DEST:-}" ] || {
      echo "Faltan VPS_PORT y VPS_DEST"
      exit 1
    }
    D="$STG_TRABAJO/vps/salidas-$(date +%Y%m%d-%H%M%S)"
    mkdir -p "$D" && chmod 700 "$D"
    scp -q -r -P "$VPS_PORT" "$VPS_DEST:$STG_TRABAJO_VPS/salidas/." "$D/"
  else
    D="$SAL"
  fi
  chk "huellas de las salidas (indice.txt)" \
    "$(cd "$D" && sha256sum -c --quiet --ignore-missing indice.txt 2>&1 | wc -l | tr -d ' ')" 0
  info "salidas: $(ls "$D"/*.txt 2>/dev/null | grep -c . || true) en $D"
  echo "== Líneas #RES, #F3 y #CAB (las de la última salida de cada tanda)"
  for f in $(ls -t "$D"/t*.txt 2>/dev/null | awk -F/ '{t=$NF; sub(/-[0-9]{8}-.*/, "", t);
    if (!v[t]++) print}'); do
    grep -E '^#(RES|F3|CAB)\|' "$f" | sed "s|^|${f##*/}: |"
  done
  fin
}
SAL="$STG_TRABAJO/salidas"
o=$(nueva "$STG_TRABAJO/te" .txt)
set +e
main 2>&1 | tee "$o"
rc=${PIPESTATUS[0]}
echo "Guardado en $o"
exit "$rc"
