#!/usr/bin/env bash
# t5_antes.sh (instancia, solo lectura): N-1 y P-01 a P-08 antes del -u, con R17 montado, y
# recuento de los datos «antiguos» de la sesión 1. Deja salidas/antes-<fecha>.txt (bloques
# «## P-nn») para S-14 y t9. P-09 es manual.
set -euo pipefail
. "$(dirname "$0")/comun.sh"
TANDA="STG t5"
R7=$(c7 "$STG_COMMIT_R17")

main() {
  cab t5
  local r a u n s t
  echo "== 1. Comprobaciones previas"
  huellas
  desde_tandas
  chk "usuarios seges_stg_ guardados (t4 usuarios)" "$(grep -lx \
    '== STG t4 usuarios: TODO OK. Sigue con la sesión 1 del navegador (sección 9).' \
    "$SAL"/t4-*.txt 2>/dev/null | grep -c . || true)" 1 info
  chk "código montado = R17 (si es el HEAD, el orden está mal)" "$(pns_actual)" "$R7"
  chk "árbol de R17 montado" "$(arbol "$STG_DIR/addons/pns/$R7" $PNS)" "$STG_HUELLA_R17"
  chk "PostgreSQL en marcha" "$(bd_en_marcha)" 1
  corte "comprobaciones previas"

  echo "== 2. N-1 (antes del -u)"
  n1
  res N-1 "$([ "$F" = 0 ] && echo OK || echo FALLA)" "t5, antes del -u"
  corte "N-1 (la BD no está neutralizada: C)"

  echo "== 3. P-01 a P-08 (sql/antes.sql)"
  r=$(q < "$STG_TANDAS_DIR/sql/antes.sql")
  chk "consultas sin error" "$(printf '%s\n' "$r" | grep -ciE '^(ERROR|psql):' || true)" 0
  printf '%s\n' "$r" | grep -iE '^(ERROR|psql):' | head -3 | sed 's/^/   /' || true
  a=$(nueva "$SAL/antes" .txt)
  printf '%s\n' "$r" > "$a"
  info "bloques guardados en $a"
  s=$(sec "$r" P-01 | awk -F'|' '$1 ~ /^pns_/ {print $1 "|" $2 "|" $3}' | LC_ALL=C sort | una)
  chk "P-01 versiones de R17 instaladas" "$s" "$STG_VERSIONES"
  t=$(sec "$r" P-01 | awk -F'|' '$1 !~ /^pns_/ {print $1}' | una)
  info "P-01 opcionales instalados: ${t:-ninguno}"
  res P-01 "$([ "$s" = "$STG_VERSIONES" ] && echo OK || echo FALLA)" \
    "R17; opcionales: ${t:-ninguno}"
  n=$(sec "$r" P-02)
  chk "P-02 lectores de portal en páginas" "$n" 0 info
  res P-02 "$([ "$n" = 0 ] && echo OK || echo FALLA)" "$n lectores de portal (si >0: R)"
  s=$(sec "$r" P-03)
  chk "P-03 noupdate|active|r|w|c|u de la regla del 28 (R17)" "$s" "f|t|t|t|t|t"
  res P-03 "$([ "${s%%|*}" = f ] && echo OK || echo FALLA)" "noupdate,active,r,w,c,u = $s"
  n=$(sec "$r" P-04 | grep -c . || true)
  info "P-04 filas de iap_account: $n (instantánea en $a)"
  res P-04 OK "$n filas; instantánea con md5 del token en ${a##*/}"
  s=$(sec "$r" P-05 | awk -F'|' '$8 == "t" && $6 != "" {print $6}')
  n=0
  for u in $s; do
    t=$(curl -sS -o /dev/null -w '%{http_code}' --max-time 10 "$u" 2>&1 || true)
    info "P-05 $u: $t"
    case "$t" in 3*) n=$((n + 1)) ;; esac
  done
  chk "P-05 URLs activas que redirigen ($(printf '%s\n' "$s" | grep -c . || true) activas)" "$n" 0
  res P-05 "$([ "$n" = 0 ] && echo OK || echo FALLA)" \
    "$(printf '%s\n' "$s" | grep -c . || true) URL activas, $n con 3xx"
  s=$(sec "$r" P-06 | awk -F'|' '$1 ~ /^seges_stg_(adm|aia|aia2)$/ {print $1 "=" $3}' | una)
  chk "P-06 contraseña local de ADM, AIA y AIA2" "$s" \
    "seges_stg_adm=t seges_stg_aia=t seges_stg_aia2=t"
  t=$(sec "$r" P-06 | awk -F'|' '$1 !~ /^seges_stg_/' | grep -c . || true)
  info "P-06 otros AI Administrators: $t"
  res P-06 "$([ "$s" = "seges_stg_adm=t seges_stg_aia=t seges_stg_aia2=t" ] && echo OK \
    || echo FALLA)" "$s; otros $t; oauth/ldap: $(sec "$r" P-01 | grep -cE '^auth_(oauth|ldap)\|' \
    || true)"
  s=$(sec "$r" P-07 | grep '^pns_ai_mcp.mcp_allowed_origins' | cut -d'|' -f2- || true)
  info "P-07 mcp_allowed_origins: [${s}] (t9 lo deja así)"
  res P-07 OK "orígenes [${s}]; web.base.url $(sec "$r" P-07 | grep '^web.base.url|' \
    | cut -d'|' -f2)"
  n=$(sec "$r" P-08 | grep -c . || true)
  chk "P-08 vistas con attrs que heredan de pns_*" "$n" 0
  res P-08 "$([ "$n" = 0 ] && echo OK || echo FALLA)" "$n vistas"

  echo "== 4. Datos «antiguos» de la sesión 1 (INFO)"
  sec "$r" ANTIGUOS | sed 's/^/   /'
  n=$(sec "$r" ANTIGUOS | grep -c '|0$' || true)
  chk "recuentos a 0 (bloquearían S-21, S-34, S-37 o S-40)" "$n" 0 info
  fin "Sigue con t6 (copia)."
}
lanzar t5
