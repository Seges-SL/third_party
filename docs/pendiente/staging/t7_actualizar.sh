#!/usr/bin/env bash
# t7_actualizar.sh (instancia): código del HEAD y -u de los tres pns_* con el web parado; análisis
# del log contra los WARNING esperados (sección 4), P-01, S-32 y arranque del web. Con ERROR o
# CRITICAL, para con el web parado (decisión 272): decide Sergio (t6 restaurar, C o L).
set -euo pipefail
. "$(dirname "$0")/comun.sh"
TANDA="STG t7"
R7=$(c7 "$STG_COMMIT_R17")
H7=$(c7 "$STG_COMMIT_HEAD")

main() {
  cab t7
  local T5 T6 W o d r s off c v rc
  echo "== 1. Comprobaciones previas"
  huellas
  desde_tandas
  T5=$(grep -lx '== STG t5: TODO OK. Sigue con t6 (copia).' "$SAL"/t5-*.txt 2>/dev/null \
    | xargs -r ls -t | head -1 || true)
  T6=$(grep -l '== STG t6 [a-z]*: TODO OK. Corte: web PARADO' "$SAL"/t6-*.txt 2>/dev/null \
    | xargs -r ls -t | head -1 || true)
  W=$(grep -l '^== 3. \[ESCRIBE\]' "$SAL"/t7-*.txt 2>/dev/null | xargs -r ls -t | head -1 \
    || true)
  chk "t5 con TODO OK" "$( [ -n "$T5" ] && echo si || echo no)" si
  chk "t6 (copia o restaurar) con TODO OK y copia_ok" \
    "$( [ -n "$T6" ] && [ -s "$STG_TRABAJO/copias/copia_ok" ] && echo si || echo no)" si
  if [ -n "$W" ]; then
    chk "t5 y t6 posteriores al último -u (${W##*/})" \
      "$( [ "$T5" -nt "$W" ] && [ "$T6" -nt "$W" ] && echo si || echo no)" si
  fi
  chk "web parado" "$(web)" 0
  chk "código montado = R17" "$(pns_actual)" "$R7"
  n1
  s=$(q < "$STG_TANDAS_DIR/sql/despues.sql")
  chk "P-03 en vivo: noupdate de la regla del 28" "$(sec "$s" S-32 | cut -d'|' -f1)" f
  chk "versiones antes del -u" "$(sec "$s" P-01 | LC_ALL=C sort | una)" "$STG_VERSIONES"
  o="$STG_TRABAJO/entrega/pns-$H7.tar.gz"
  chk "entrega del HEAD con su huella" "$(cd "$STG_TRABAJO/entrega" 2>/dev/null \
    && sha256sum -c --quiet "$o.sha256" 2>&1 && echo OK)" OK
  corte "comprobaciones previas"
  if ! confirmar; then
    echo "PRUEBA: montaría el HEAD ($H7), haría -u $STG_MODULOS y arrancaría el web."
    fin "Vuelve a lanzarla con CONFIRMAR=1."
    return
  fi

  echo "== 2. Código del HEAD ($H7) en addons/pns (la BD no se toca)"
  d="$STG_DIR/addons/pns/$H7"
  if [ ! -d "$d" ]; then mkdir -p "$d" && tar -xzf "$o" -C "$d" && chmod -R a+rX "$d"; fi
  chk "árbol del HEAD" "$(arbol "$d" $PNS)" "$STG_HUELLA_HEAD"
  chk "marcadores fuera de tests" "$(marcadores "$d")" "$STG_MARCADORES_HEAD"
  corte "código del HEAD (no se ha tocado la BD)"
  echo "== 3. [ESCRIBE] -u $STG_MODULOS con el HEAD montado"
  fijar_pns "$H7"
  chk "código montado = HEAD" "$(pns_actual)" "$H7"
  o=$(nueva "$SAL/u" .log)
  info "-u lanzado a las $(date -u +%T) UTC; log: $o"
  rc=0
  odoo_run -d "$STG_BD" -u "$STG_MODULOS" --stop-after-init < /dev/null > "$o" 2>&1 || rc=$?
  chk "salida del -u" "$rc" 0
  chk "log del -u con contenido (--logfile=, decisión 266)" "$(si test -s "$o")" si
  info "log del -u: $(grep -c . "$o") líneas; $(grep -oE 'Registry loaded in [0-9.]+s' "$o" \
    | tail -1)"

  echo "== 4. Log del -u (sección 4)"
  analizar_log "$o"
  if [ "$F" != 0 ]; then
    f3 ACT "$(bloque_error "$o" | head -3 | una | cut -c1-300)"
    bloque_error "$o"
    res ACT FALLA "log ${o##*/}: ver #F3; web PARADO"
    corte "-u (web PARADO; la BD puede estar a medias: t6 restaurar, o C/L)"
  fi

  echo "== 5. P-01 y S-32 después del -u"
  s=$(q < "$STG_TANDAS_DIR/sql/despues.sql")
  v=$(sec "$s" P-01 | LC_ALL=C sort | una)
  chk "P-01 versiones (iguales que en R17: los parches no cambian version)" "$v" "$STG_VERSIONES"
  chk "módulos a medio instalar o actualizar" "$(sec "$s" MEDIAS)" 0
  r=$(sec "$s" S-32)
  chk "S-32 noupdate|active|r|w|c|u" "$r" "f|t|t|f|f|t"
  res S-32 "$([ "$r" = "f|t|t|f|f|t" ] && echo OK || echo FALLA)" "noupdate,active,r,w,c,u = $r"
  echo "== 6. [ESCRIBE] crons que el -u deja activos y N-1"
  reneutralizar_crons "-u"
  n1
  res ACT "$([ "$F" = 0 ] && echo OK || echo FALLA)" \
    "-u de los tres; log ${o##*/}; solo los WARNING conocidos; $v"

  echo "== 7. [ESCRIBE] arranque del web"
  off=$(log_pos)
  printf '%s %s\n' "$off" "$(date -u +%FT%TZ)" > "$SAL/t7_offset.txt"
  dc up -d web 2>&1 | sed 's/^/   /'
  c=$(esperar_web "$off")
  chk "web en marcha y /web/login con 200 ($STG_URL)" "$(web)|$c" "1|200"
  chk "árbol que carga el servidor (HEAD)" "$(arbol_web)" "$STG_HUELLA_HEAD"
  info "posición del log para t8: $(cat "$SAL/t7_offset.txt")"
  cabd "commit probado" "$STG_COMMIT_HEAD"
  fin "Sigue con la sesión 2 y t8 PARTE=http."
}
lanzar t7
