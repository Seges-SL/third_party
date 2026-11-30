#!/usr/bin/env bash
# t9_cierre.sh (instancia): cierre de la pasada (sección 9, paso 14). Borra el contacto hostil de
# S-36, deja mcp_allowed_origins como en P-07, para el servicio «pruebas», archiva los seges_stg_
# y lista lo que se revoca a mano. No desmonta la instancia (decisión 273). CONFIRMAR=1 escribe.
set -euo pipefail
. "$(dirname "$0")/comun.sh"
TANDA="STG t9"
TMP="$STG_TRABAJO/tmp"

main() {
  cab t9
  local A o r c n
  c=0
  confirmar && c=1
  echo "== 1. Comprobaciones previas"
  huellas
  desde_tandas
  chk "t8 lanzada al menos una vez" "$(ls "$SAL"/t8-*.txt 2>/dev/null | grep -c . \
    | sed 's/^[1-9][0-9]*$/1/' || true)" 1 info
  chk "PostgreSQL en marcha" "$(bd_en_marcha)" 1
  A=$(ultima "$SAL/antes-*.txt")
  chk "instantánea de P-07 (${A##*/})" "$(si test -s "$A")" si
  corte "comprobaciones previas"
  o=$(sec "$(cat "$A")" P-07 | grep '^pns_ai_mcp.mcp_allowed_origins|' | cut -d'|' -f2- || true)
  mkdir -p "$TMP" && chmod 700 "$TMP"

  echo "== 2. $( [ "$c" = 1 ] && echo '[ESCRIBE] ' )Datos hostiles, planes y claves (cierre.py)"
  r=$(odoo_shell "$STG_TANDAS_DIR/cierre.py" -e SEGES_STG_CONFIRMAR="$c" 2>/dev/null || true)
  printf '%s\n' "$r" | grep -E '^(CIERRE|==)' | sed 's/^/   | /'
  chk "cierre.py terminado" "$(printf '%s\n' "$r" | tail -1)" \
    "$( [ "$c" = 1 ] && echo '== COMMIT' || echo '== ROLLBACK')"

  echo "== 3. $( [ "$c" = 1 ] && echo '[ESCRIBE] ' )mcp_allowed_origins = [$o] (origenes.py)"
  r=$(odoo_shell "$STG_TANDAS_DIR/origenes.py" -e STG_ORIGENES_ANTES="$o" \
    -e SEGES_STG_CONFIRMAR="$c" 2>/dev/null || true)
  printf '%s\n' "$r" | grep -E '^(ORIGENES|==)' | sed 's/^/   | /'
  chk "origenes.py terminado" "$(printf '%s\n' "$r" | tail -1)" \
    "$( [ "$c" = 1 ] && echo '== COMMIT' || echo '== ROLLBACK')"

  echo "== 4. $( [ "$c" = 1 ] && echo '[ESCRIBE] ' )Archivo de los seges_stg_" \
    "(crear_usuarios_stg.py)"
  r=$(odoo_shell "$STG_TANDAS_DIR/crear_usuarios_stg.py" -e SEGES_STG_MODO=archivar \
    -e SEGES_STG_CONFIRMAR="$c" 2>/dev/null || true)
  printf '%s\n' "$r" | sed 's/^/   | /'
  chk "crear_usuarios_stg.py (archivar) terminado" "$(printf '%s\n' "$r" | tail -1)" \
    "$( [ "$c" = 1 ] && echo '== COMMIT: cambios guardados' \
      || echo '== ROLLBACK: no se ha guardado nada')"
  if [ "$c" = 1 ]; then
    n=$(q <<< "SELECT (SELECT count(*) FROM res_users WHERE login LIKE 'seges\_stg\_%' AND active)
      + (SELECT count(*) FROM res_partner WHERE name LIKE 'seges\_stg\_%' AND active)
      + (SELECT count(*) FROM res_company WHERE name LIKE 'seges\_stg\_%' AND active)")
    chk "seges_stg_ activos (usuarios, contactos y compañías)" "$n" 0
    dc --profile pruebas stop pruebas 2>&1 | sed 's/^/   /'
    chk "servicio «pruebas» parado" \
      "$(dc ps --status running --services 2>/dev/null | grep -cx pruebas || true)" 0
  fi

  echo "== 5. N-1 final"
  n1
  echo "== 6. A mano (no lo hace la tanda)"
  echo "   - claves MCP de los seges_stg_ listadas arriba: revocarlas con el asistente de claves;"
  echo "   - la clave de IA del staging: revocarla en la consola del proveedor y vaciar el campo"
  echo "     del proveedor en la instancia (decisión 255);"
  echo "   - el cliente MCP de escritorio y la página local de S-19 (puerto 8765): quitarlos;"
  echo "   - el perfil de Chrome del staging: conservarlo hasta el merge (S-40, paso 5)."
  res CIERRE "$([ "$F" = 0 ] && echo OK || echo FALLA)" "t9 $(modo); orígenes [$o]"
  fin "$( [ "$c" = 1 ] && echo 'Haz el [DOC] de la sesión.' \
    || echo 'Vuelve a lanzarla con CONFIRMAR=1.')"
}
lanzar t9
