# shellcheck shell=bash
# Funciones comunes de las tandas del staging de pns_ai en la 17 (docs/pendiente/staging).
# No se lanza: lo cargan las tandas con «.». Parámetros: stg.env de esta carpeta o $STG_ENV.
# Salida de cada comprobación: OK, INFO (no bloquea) o FALLO; resultados: líneas #RES, #F3, #CAB.
STG_TANDAS_DIR=$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)
STG_ENV=${STG_ENV:-$STG_TANDAS_DIR/stg.env}
# shellcheck source=stg.env
. "$STG_ENV"
SAL="$STG_TRABAJO/salidas"
LOGF="$STG_DIR/logs/odoo-server.log"
PNS="pns_base pns_ai_mcp pns_ai_chatboo"
F=0

chk() {
  if [ "$2" = "$3" ]; then echo "OK      $1"
  elif [ "${4:-}" = info ]; then echo "INFO    $1: esperado [$3], obtenido [$2] (no bloquea)"
  else echo "FALLO   $1: esperado [$3], obtenido [$2]"; F=$((F + 1)); fi
}
info() { echo "INFO    $*"; }
falla() { echo "FALLO   $*"; F=$((F + 1)); }
una() { tr '\n' ' ' | sed 's/ *$//'; }
sec() { printf '%s\n' "$1" | awk -v s="## $2" '/^## /{p = ($0 == s); next} p'; }
corte() {
  [ "$F" = 0 ] && return 0
  echo "== $TANDA: $F FALLO(S) en «$1». No se ha seguido: revisa la salida."
  exit 1
}
fin() {
  if [ "$F" = 0 ]; then echo "== $TANDA: TODO OK.${1:+ $1}"
  else echo "== $TANDA: $F FALLO(S). No sigas: revisa la salida."; return 1; fi
}
res() { echo "#RES|$1|$2|$3"; }
f3() { echo "#F3|$1|$2"; }
cabd() { echo "#CAB|$1|$2"; }
si() { if "$@" > /dev/null 2>&1; then echo si; else echo no; fi; }
modo() { if [ "${CONFIRMAR:-}" = 1 ]; then echo CONFIRMAR; else echo PRUEBA; fi; }
confirmar() { [ "${CONFIRMAR:-}" = 1 ]; }

# docker compose del proyecto, siempre con su nombre y su carpeta
dc() {
  docker compose --progress quiet -p "$STG_PROYECTO" --project-directory "$STG_DIR" \
    -f "$STG_DIR/docker-compose.yml" "$@"
}
# PostgreSQL de la instancia en solo lectura; q() nunca corta la tanda
stgsql() {
  dc exec -T -e PGOPTIONS='-c default_transaction_read_only=on' db \
    psql -U odoo -d "${1:-$STG_BD}" -X -q -At -F '|' -v ON_ERROR_STOP=1
}
q() { stgsql "$@" 2>&1 || true; }
# PostgreSQL con escritura: solo en los pasos [ESCRIBE], tras CONFIRMAR=1
stgsqlw() { dc exec -T db psql -U odoo -d "${1:-$STG_BD}" -X -q -At -v ON_ERROR_STOP=1; }
# N-1 con el «Esperado» corregido (decisión 275): odoo neutralize de la 17 deja activos el
# servidor de correo ficticio (smtp_host 'invalid') y el cron base.autovacuum_job
n1() {
  local r
  r=$(q < "$STG_TANDAS_DIR/sql/n1.sql")
  chk "N-1 database.is_neutralized" "$(printf '%s\n' "$r" | sed -n 1p)" true
  chk "N-1 correo saliente activo: solo el ficticio" "$(printf '%s\n' "$r" | sed -n 2p)" \
    "1|invalid"
  chk "N-1 crons activos: solo autovacuum" "$(printf '%s\n' "$r" | sed -n 3p)" \
    "1|base.autovacuum_job"
  chk "N-1 correo entrante activo" "$(printf '%s\n' "$r" | sed -n 4p | sed 's/^no$/0/')" 0
  chk "N-1 webhooks sin neutralizar" "$(printf '%s\n' "$r" | sed -n 5p)" 0
}
# Tras un -i o un -u: los crons que han quedado activos (los crea o reactiva el módulo; en
# producción quedarán activos) se vuelven a desactivar, salvo autovacuum, y se listan. Escribe.
reneutralizar_crons() {
  local l
  l=$(q <<< "SELECT string_agg(coalesce(d.module || '.' || d.name, 'id ' || c.id), ' '
    ORDER BY c.id) FROM ir_cron c LEFT JOIN ir_model_data d ON d.model = 'ir.cron'
    AND d.res_id = c.id WHERE c.active AND coalesce(d.name, '') <> 'autovacuum_job'")
  info "crons activos tras el $1 (en producción quedarán activos): ${l:-ninguno}"
  [ -z "$l" ] || stgsqlw > /dev/null <<'SQL'
UPDATE ir_cron SET active = false WHERE active AND id NOT IN (SELECT res_id FROM ir_model_data
 WHERE model = 'ir.cron' AND module = 'base' AND name = 'autovacuum_job');
SQL
  cabd "crons re-neutralizados tras el $1" "${l:-ninguno}"
}
# odoo en un contenedor desechable, con el log por la salida (decisión 266)
odoo_run() { dc run --rm -T web odoo "$@" --logfile=; }
odoo_shell() { dc run --rm -T "${@:2}" web odoo shell -d "$STG_BD" --logfile= < "$1"; }
web() { dc ps --status running --services 2>/dev/null | grep -cx web || true; }
bd_en_marcha() { dc ps --status running --services 2>/dev/null | grep -cx db || true; }
otro() {
  docker ps -q --filter "label=com.docker.compose.project=$STG_OTRO_PROYECTO" | grep -c . || true
}
bd_existe() {
  dc exec -T db psql -U odoo -d postgres -XAtc \
    "SELECT count(*) FROM pg_database WHERE datname = '$STG_BD'" 2>/dev/null || echo error
}
pns_actual() { sed -n 's/^STG_PNS=//p' "$STG_DIR/.env" 2>/dev/null || true; }
fijar_pns() { sed -i "s/^STG_PNS=.*/STG_PNS=$1/" "$STG_DIR/.env"; }
c7() { printf '%s' "${1:0:7}"; }
# número de archivos y huella de una carpeta (o de sus subcarpetas), como arbol() de la 14
arbol() {
  local d=$1 l
  shift
  l=$(cd "$d" && find "$@" -type f -not -path '*/__pycache__/*' -not -path '*/.git/*' \
      -not -name '*.pyc' -print0 | LC_ALL=C sort -z | xargs -0 sha256sum)
  printf '%s %s\n' "$(printf '%s\n' "$l" | grep -c .)" \
    "$(printf '%s\n' "$l" | sha256sum | cut -d' ' -f1)"
}
# lo mismo dentro del contenedor web en marcha (lo que carga el servidor)
arbol_web() {
  dc exec -T web sh -c 'cd /mnt/stg/0-pns && find pns_base pns_ai_mcp pns_ai_chatboo -type f \
    -not -path "*/__pycache__/*" -not -name "*.pyc" -print0 | LC_ALL=C sort -z \
    | xargs -0 sha256sum > /tmp/stg_l && printf "%s %s\n" "$(grep -c . /tmp/stg_l)" \
    "$(sha256sum < /tmp/stg_l | cut -d" " -f1)"' 2>&1 || true
}
# módulos pns_* (por el nombre de su carpeta) bajo una ruta de addons (decisión 269)
pns_en() {
  find "$1" -maxdepth 4 -name __manifest__.py -not -path '*/.git/*' 2>/dev/null \
    | awk -F/ '$(NF-1) ~ /^pns_/ {print $(NF-1)}' | LC_ALL=C sort -u
}
# marcadores «Seges: parche n» fuera de tests/ (0 en R17, 160 en el HEAD)
marcadores() {
  local n
  n=$(cd "$1" && grep -rlE 'Seges: parche [0-9]+' pns_base pns_ai_mcp pns_ai_chatboo 2>/dev/null \
      | grep -v '/tests/' | xargs -r grep -hoE 'Seges: parche [0-9]+' | grep -c .) || true
  echo "${n:-0}"
}
ultima() { ls -t $1 2>/dev/null | head -1 || true; }
marca() {
  if [ -n "$1" ] && [ -f "$1" ]; then grep -cF -- "$2" "$1" || true; else echo 0; fi
}
# nombre de salida nuevo, sin pisar ninguno (espera hasta 3 s si ya existe)
nueva() {
  local o i
  for i in 1 2 3 4; do
    o="$1-$(date +%Y%m%d-%H%M%S)$2"
    [ -e "$o" ] || { printf '%s' "$o"; return 0; }
    [ "$i" = 4 ] || sleep 1
  done
  echo "Ya existe $o: vuelve a lanzarla" >&2
  return 1
}
# MB de un límite de compose (2g, 1500m)
mb() {
  case "$1" in
    *g) echo $(( ${1%g} * 1024 )) ;;
    *m) echo "${1%m}" ;;
    *) echo "$1" ;;
  esac
}
cab() {
  echo "#STG tanda=$1 fecha=$(date -u +%FT%TZ) modo=$(modo) proyecto=$STG_PROYECTO bd=$STG_BD" \
    "env=$(sha256sum "$STG_ENV" | cut -c1-12) pns=$(pns_actual)"
}
huellas() {
  chk "huellas de las tandas ($STG_TANDAS_DIR)" \
    "$(cd "$STG_TANDAS_DIR" && sha256sum -c --quiet huellas.txt 2>&1 | wc -l | tr -d ' ')" 0
}
desde_tandas() {
  [ "$STG_TANDAS_DIR" = "$STG_TRABAJO/tandas" ] || {
    echo "Lánzala desde $STG_TRABAJO/tandas (la copia de t2), no desde $STG_TANDAS_DIR"
    exit 1
  }
}
# posición actual del log del servidor (0 si no existe)
log_pos() { stat -c %s "$LOGF" 2>/dev/null || echo 0; }
# espera al servidor tras arrancarlo: línea de arranque desde $1 y /web/login con 200
esperar_web() {
  local i c=000
  for i in $(seq 1 90); do
    if tail -c +"$(( $1 + 1 ))" "$LOGF" 2>/dev/null | grep -q 'HTTP service (werkzeug) running'
    then
      c=$(curl -s -o /dev/null -w '%{http_code}' --max-time 20 "$STG_URL/web/login" || true)
      [ "$c" = 200 ] && break
    fi
    sleep 2
    [ "$i" = 90 ] || true
  done
  echo "$c"
}
# análisis del log de un -i o un -u contra los WARNING esperados (sección 4 del documento)
analizar_log() {
  local L=$1 p resto n
  chk "líneas ERROR o CRITICAL" \
    "$(grep -cE '^[0-9-]+ [0-9:,]+ [0-9]+ (ERROR|CRITICAL) ' "$L" || true)" 0
  chk "Traceback" "$(grep -c 'Traceback' "$L" || true)" 0
  chk "módulos o librerías que no se importan" \
    "$(grep -cE 'No module named|ImportError|not installable' "$L" || true)" 0
  chk "«Modules loaded.»" "$(grep -c 'odoo.modules.loading: Modules loaded.' "$L" || true)" 1
  # en la 17 una vista personalizada rota (P-08) es solo un WARNING y el -u termina bien
  chk "vistas personalizadas no válidas («invalid custom view»)" \
    "$(grep -c 'invalid custom view' "$L" || true)" 0
  grep -A2 'invalid custom view' "$L" | cut -c1-160 | sed 's/^/   | /' || true
  # mensaje sin fecha, pid, nivel ni BD (el nombre de la BD puede llevar «pns»)
  resto=$(grep -E '^[0-9-]+ [0-9:,]+ [0-9]+ WARNING ' "$L" \
    | sed -E 's/^[0-9-]+ [0-9:,]+ [0-9]+ WARNING [^ ]+ //' || true)
  IFS=';' read -r -a pats <<< "$STG_WARNING_ESPERADOS"
  for p in "${pats[@]}"; do
    n=$(printf '%s\n' "$resto" | grep -cF -- "$p" || true)
    info "WARNING conocido «${p:0:60}»: $n (laboratorio: ver sección 4)"
    resto=$(printf '%s\n' "$resto" | grep -vF -- "$p" || true)
  done
  n=$(printf '%s\n' "$resto" | grep -c 'pns_' || true)
  chk "otros WARNING de los pns_*" "$n" 0
  printf '%s\n' "$resto" | grep 'pns_' | cut -c1-120 | sort | uniq -c | sed 's/^/   /' || true
  n=$(printf '%s\n' "$resto" | grep -v 'pns_' | grep -c . || true)
  info "WARNING de otros módulos: $n (agrupados, recortados a 110 caracteres)"
  printf '%s\n' "$resto" | grep -v 'pns_' | cut -c1-110 | sort | uniq -c | sort -rn | head -15 \
    | sed 's/^/   /' || true
}
# primer bloque de error de un log (para la F3-n)
bloque_error() {
  grep -nE ' (ERROR|CRITICAL) |Traceback' "$1" | head -1 | cut -d: -f1 \
    | { read -r n || exit 0; sed -n "$(( n > 5 ? n - 5 : 1 )),$(( n + 20 ))p" "$1"; } \
    | cut -c1-200 | sed 's/^/   | /'
}
indice() { ( cd "$SAL" && sha256sum "$(basename "$1")" >> indice.txt ); }
# ejecuta main con la salida en un archivo nuevo de salidas/ y devuelve su código
lanzar() {
  local o rc
  mkdir -p "$SAL" && chmod 700 "$SAL"
  o=$(nueva "$SAL/$1" .txt) || exit 1
  set +e
  main 2>&1 | tee "$o"
  rc=${PIPESTATUS[0]}
  set -e
  indice "$o"
  echo "Guardado en $o"
  return "$rc"
}
