#!/usr/bin/env bash
# t4_r17.sh (instancia): R17 sin parches (bfa6b49). Tres pasadas:
#   bash t4_r17.sh                       prueba: comprobaciones y qué haría
#   CONFIRMAR=1 bash t4_r17.sh           -i de los tres pns_*, usuarios en modo de prueba
#                                        (rollback) y arranque del web
#   USUARIOS=1 CONFIRMAR=1 bash t4_r17.sh  solo los usuarios, guardados (SEGES_STG_CONFIRMAR=1)
# La contraseña de los usuarios se pide sin eco (o llega exportada en SEGES_STG_PASSWORD).
set -euo pipefail
. "$(dirname "$0")/comun.sh"
TANDA="STG t4"
[ "${USUARIOS:-}" = 1 ] && TANDA="STG t4 usuarios"
TMP="$STG_TRABAJO/tmp"
R7=$(c7 "$STG_COMMIT_R17")

usuarios() { # usuarios <0|1>: el script de usuarios en modo crear
  local o="$TMP/usuarios.out" e="$TMP/usuarios.err" n
  mkdir -p "$TMP" && chmod 700 "$TMP"
  SEGES_STG_MODO=crear SEGES_STG_COMPANIA_B="$STG_COMPANIA_B" SEGES_STG_CONFIRMAR="$1" \
    odoo_shell "$STG_TANDAS_DIR/crear_usuarios_stg.py" -e SEGES_STG_PASSWORD -e SEGES_STG_MODO \
    -e SEGES_STG_COMPANIA_B -e SEGES_STG_CONFIRMAR > "$o" 2> "$e" || true
  sed 's/^/   | /' "$o"
  chk "errores del shell" "$(grep -cE ' (ERROR|CRITICAL) |Traceback' "$e" || true)" 0
  grep -E ' (ERROR|CRITICAL) |Error' "$e" | head -5 | cut -c1-160 | sed 's/^/   /' || true
  n=$(( STG_COMPANIA_B == 1 ? 8 : 7 ))
  chk "usuarios con sus grupos efectivos" "$(grep -c 'efectivos:' "$o" || true)" "$n"
  if [ "$1" = 1 ]; then
    chk "final del script" "$(tail -1 "$o")" "== COMMIT: cambios guardados"
    chk "usuarios seges_stg_ activos en la BD" "$(q <<< "SELECT count(*) FROM res_users
      WHERE login LIKE 'seges\_stg\_%' AND active")" "$n"
  else
    chk "final del script" "$(tail -1 "$o")" "== ROLLBACK: no se ha guardado nada"
    chk "usuarios seges_stg_ en la BD (modo de prueba)" \
      "$(q <<< "SELECT count(*) FROM res_users WHERE login LIKE 'seges\_stg\_%'")" 0
  fi
  rm -f -- "$o" "$e"
}

main() {
  cab t4
  local T3 T4 v d o off c
  echo "== 1. Comprobaciones previas"
  huellas
  desde_tandas
  if confirmar; then
    chk "contraseña de los usuarios recibida (no se muestra)" \
      "$( [ -n "${SEGES_STG_PASSWORD:-}" ] && echo si || echo no)" si
  fi
  if [ "${USUARIOS:-}" = 1 ]; then
    T4=$(grep -lx '== STG t4: TODO OK. Prepara la sesión 1 (R17).' "$SAL"/t4-*.txt 2>/dev/null \
      | tail -1 || true)
    chk "t4 con el -i hecho" "$( [ -n "$T4" ] && echo si || echo no)" si
    chk "pns_* instalados" "$(q <<< "SELECT count(*) FROM ir_module_module
      WHERE name IN ('pns_base','pns_ai_mcp','pns_ai_chatboo') AND state = 'installed'")" 3
    chk "código montado = R17" "$(pns_actual)" "$R7"
    n1
    corte "comprobaciones previas"
    confirmar || { echo "PRUEBA: guardaría los usuarios. Lánzala con CONFIRMAR=1."; fin; return; }
    echo "== 2. [ESCRIBE] usuarios (SEGES_STG_CONFIRMAR=1)"
    usuarios 1
    res USR "$([ "$F" = 0 ] && echo OK || echo FALLA)" "usuarios seges_stg_ creados (t4)"
    fin "Sigue con la sesión 1 del navegador (sección 9)."
    return
  fi
  T3=$(ultima "$SAL/t3-*.txt")
  chk "última t3 (${T3##*/}) con TODO OK" "$(marca "$T3" '== STG t3: TODO OK. Sigue con t4.')" 1
  chk "web parado" "$(web)" 0
  chk "código montado = R17 ($R7)" "$(pns_actual)" "$R7"
  d="$STG_DIR/addons/pns/$R7"
  chk "árbol de R17 en $d" "$(arbol "$d" $PNS)" "$STG_HUELLA_R17"
  chk "marcadores fuera de tests (R17)" "$(marcadores "$d")" 0
  chk "pns_* sin instalar" "$(q <<< "SELECT count(*) FROM ir_module_module
    WHERE name IN ('pns_base','pns_ai_mcp','pns_ai_chatboo') AND state <> 'uninstalled'")" 0
  n1
  corte "comprobaciones previas"
  if ! confirmar; then
    echo "PRUEBA: haría -i $STG_MODULOS, los usuarios en modo de prueba y arrancaría el web."
    fin "Vuelve a lanzarla con CONFIRMAR=1."
    return
  fi

  echo "== 2. [ESCRIBE] -i $STG_MODULOS (R17), con --logfile="
  mkdir -p "$TMP"
  o=$(nueva "$SAL/i" .log)
  odoo_run -d "$STG_BD" -i "$STG_MODULOS" --stop-after-init < /dev/null > "$o" 2>&1 || true
  info "log del -i: $o ($(grep -c . "$o") líneas)"
  chk "log del -i con contenido (--logfile=, decisión 266)" "$(si test -s "$o")" si
  analizar_log "$o"
  v=$(q <<< "SELECT string_agg(name || '|' || state || '|' || latest_version, ' ' ORDER BY name)
    FROM ir_module_module WHERE name IN ('pns_base','pns_ai_mcp','pns_ai_chatboo')")
  chk "P-01: versiones de R17 instaladas" "$v" "$STG_VERSIONES"
  reneutralizar_crons "-i"
  n1
  if [ "$F" != 0 ]; then
    f3 ACT-R17 "$(bloque_error "$o" | head -3 | una)"
    bloque_error "$o"
  fi
  corte "-i (el web sigue parado; decide Sergio)"

  echo "== 3. Usuarios en modo de prueba (rollback)"
  usuarios 0
  corte "usuarios"

  echo "== 4. [ESCRIBE] Arranque del web"
  off=$(log_pos)
  dc up -d web 2>&1 | sed 's/^/   /'
  c=$(esperar_web "$off")
  chk "web en marcha y /web/login con 200 ($STG_URL)" "$(web)|$c" "1|200"
  chk "árbol que carga el servidor (R17)" "$(arbol_web)" "$STG_HUELLA_R17"
  res P-01 OK "R17 recién instalado: $v"
  fin "Prepara la sesión 1 (R17)."
}
if [ -z "${SEGES_STG_PASSWORD:-}" ] && [ -t 0 ] && { confirmar || [ "${USUARIOS:-}" = 1 ]; }; then
  read -rsp 'Contraseña de los usuarios seges_stg_ (no se muestra): ' SEGES_STG_PASSWORD
  echo
fi
export SEGES_STG_PASSWORD="${SEGES_STG_PASSWORD:-}"
lanzar t4
