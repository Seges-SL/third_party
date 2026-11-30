#!/usr/bin/env bash
# t6_copia.sh (instancia): copia de seguridad antes del -u (decisión 259), con el web parado:
# pg_dump -Fc y el filestore en copias/. Deja el web PARADO para t7.
#   bash t6_copia.sh [restaurar]           prueba
#   CONFIRMAR=1 bash t6_copia.sh           copia
#   CONFIRMAR=1 bash t6_copia.sh restaurar vuelve a la última copia (BD, filestore y R17)
set -euo pipefail
. "$(dirname "$0")/comun.sh"
ACCION=${1:-copia}
TANDA="STG t6 $ACCION"
COP="$STG_TRABAJO/copias"
R7=$(c7 "$STG_COMMIT_R17")

copia() {
  local T5 tam fsn libre d f n
  T5=$(ultima "$SAL/t5-*.txt")
  chk "última t5 (${T5##*/}) con TODO OK" \
    "$(marca "$T5" '== STG t5: TODO OK. Sigue con t6 (copia).')" 1
  chk "código montado = R17" "$(pns_actual)" "$R7"
  tam=$(q <<< "SELECT pg_database_size('$STG_BD') / 1048576")
  fsn=$(dc run --rm --no-deps -T --entrypoint sh web -c \
    "du -sm /var/lib/odoo/filestore/$STG_BD | cut -f1" 2>/dev/null | tr -d '\r' || echo 0)
  mkdir -p "$COP" && chmod 700 "$COP"
  libre=$(df -Pm "$COP" | awk 'NR == 2 {print $4}')
  chk "disco libre ≥ 2 × (BD + filestore) = $(( 2 * (tam + fsn) )) MB" \
    "$( [ "$libre" -ge $(( 2 * (tam + fsn) )) ] && echo si || echo "no: $libre MB")" si
  corte "comprobaciones previas"
  confirmar || { echo "PRUEBA: pararía el web y copiaría la BD ($tam MB) y el filestore."; return; }
  echo "== 2. [ESCRIBE] web parado, pg_dump -Fc y filestore"
  dc stop web 2>&1 | sed 's/^/   /'
  chk "web parado" "$(web)" 0
  corte "parada"
  d="$COP/$STG_BD-$(date +%Y%m%d-%H%M%S)"
  dc exec -T db pg_dump -U odoo -Fc "$STG_BD" > "$d.dump"
  dc run --rm --no-deps -T --entrypoint tar web -C "/var/lib/odoo/filestore/$STG_BD" -czf - . \
    > "$d.filestore.tar.gz"
  chmod 600 "$d.dump" "$d.filestore.tar.gz"
  n=$(dc exec -T db pg_restore -l < "$d.dump" 2>/dev/null | grep -c ' TABLE DATA ' || true)
  chk "pg_restore -l de la copia: tablas con datos" "$( [ "$n" -gt 0 ] && echo si || echo no)" si
  f=$(dc run --rm --no-deps -T --entrypoint sh web -c \
    "find /var/lib/odoo/filestore/$STG_BD -type f | wc -l" 2>/dev/null | tr -d ' \r')
  chk "archivos del filestore en la copia" \
    "$(tar -tzf "$d.filestore.tar.gz" | grep -c '[^/]$')" "$f"
  ( cd "$COP" && sha256sum "${d##*/}.dump" "${d##*/}.filestore.tar.gz" ) > "$COP/copia_ok"
  sed 's/^/   /' "$COP/copia_ok"
  info "tamaños: $(stat -c %s "$d.dump") y $(stat -c %s "$d.filestore.tar.gz") bytes"
  res COPIA OK "${d##*/}: $n tablas con datos, $f archivos (web parado)"
}

restaurar() {
  local d
  chk "copia_ok" "$(si test -s "$COP/copia_ok")" si
  corte "copia"
  chk "huellas de la copia" "$(cd "$COP" && sha256sum -c --quiet copia_ok 2>&1 && echo OK)" OK
  corte "huellas de la copia"
  d="$COP/$(awk 'NR == 1 {print $2}' "$COP/copia_ok")"
  d=${d%.dump}
  info "copia: ${d##*/}"
  if ! confirmar; then
    echo "PRUEBA: borraría $STG_BD y la restauraría desde la copia, con R17."
    return
  fi
  echo "== 2. [ESCRIBE] restauración (web parado; BD y filestore actuales, descartados)"
  dc stop web 2>&1 | sed 's/^/   /'
  chk "web parado" "$(web)" 0
  corte "parada"
  dc exec -T db dropdb -U odoo "$STG_BD"
  dc exec -T db createdb -U odoo -O odoo "$STG_BD"
  dc exec -T db pg_restore -U odoo -d "$STG_BD" --no-owner --role=odoo < "$d.dump" 2>&1 \
    | head -5 | sed 's/^/   /' || true
  dc run --rm --no-deps -T --entrypoint sh web -c "rm -rf /var/lib/odoo/filestore/$STG_BD \
    && mkdir -p /var/lib/odoo/filestore/$STG_BD \
    && tar -xzf - -C /var/lib/odoo/filestore/$STG_BD" < "$d.filestore.tar.gz"
  fijar_pns "$R7"
  chk "código montado = R17" "$(pns_actual)" "$R7"
  chk "versiones tras restaurar (las de R17)" "$(q <<< "SELECT string_agg(name || '|' || state
    || '|' || latest_version, ' ' ORDER BY name) FROM ir_module_module
    WHERE name IN ('pns_base','pns_ai_mcp','pns_ai_chatboo')")" "$STG_VERSIONES"
  n1
  res RESTAURAR "$([ "$F" = 0 ] && echo OK || echo FALLA)" "${d##*/} restaurada; web parado"
}

main() {
  cab "t6 $ACCION"
  echo "== 1. Comprobaciones previas"
  huellas
  desde_tandas
  chk "PostgreSQL en marcha" "$(bd_en_marcha)" 1
  case "$ACCION" in
    copia) copia ;;
    restaurar) restaurar ;;
    *) echo "Uso: t6_copia.sh [copia|restaurar]"; exit 1 ;;
  esac
  if confirmar; then fin "Corte: web PARADO. Sigue con t7 (o con t5 si has restaurado)."
  else fin "Vuelve a lanzarla con CONFIRMAR=1."; fi
}
lanzar t6
