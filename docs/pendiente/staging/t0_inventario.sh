#!/usr/bin/env bash
# t0_inventario.sh (instancia, solo lectura): sistema, Docker, imágenes, puerto, memoria, disco,
# copia de origen y, si es un VPS con instancias en /opt/odoo*, su configuración (decisión 276).
set -euo pipefail
. "$(dirname "$0")/comun.sh"
TANDA="STG t0"

main() {
  cab t0
  local m nec d libre e h f v
  echo "== 1. Sistema y Docker"
  huellas
  desde_tandas
  info "sistema: $(. /etc/os-release && echo "$PRETTY_NAME"); núcleos: $(nproc)"
  chk "docker sin sudo" "$(si docker ps -q)" si
  chk "docker compose v2 o posterior" "$( [ "$(docker compose version --short 2>/dev/null \
    | cut -d. -f1 | tr -dc 0-9)" -ge 2 ] 2>/dev/null && echo si || echo no)" si
  info "docker $(docker version --format '{{.Server.Version}}' 2>/dev/null || echo '?');" \
    "compose $(docker compose version --short 2>/dev/null || echo '?')"
  m=$(awk '/MemAvailable/ {print int($2/1024)}' /proc/meminfo)
  nec=$(( $(mb "$STG_MEM_WEB") + $(mb "$STG_MEM_BD") ))
  chk "memoria disponible ≥ mínimo de una instancia ($STG_MEM_MIN MB)" \
    "$( [ "$m" -ge "$STG_MEM_MIN" ] && echo si || echo "no: $m MB")" si
  chk "memoria disponible ≥ límites de web + bd ($nec MB; son topes, no reservas)" \
    "$( [ "$m" -ge "$nec" ] && echo si || echo "no: $m MB")" si info
  info "memoria disponible: $m MB; swap libre: $(awk '/SwapFree/ {print int($2/1024)}' \
    /proc/meminfo) MB"
  d=$STG_DIR
  while [ ! -d "$d" ]; do d=$(dirname "$d"); done
  libre=$(df -Pm "$d" | awk 'NR == 2 {print int($4 / 1024)}')
  chk "disco libre en $d ≥ $STG_DISCO_MIN_GB GB" \
    "$( [ "$libre" -ge "$STG_DISCO_MIN_GB" ] && echo si || echo "no: $libre GB")" si

  echo "== 2. Imágenes, puerto e instancias"
  for e in "$STG_IMAGEN_WEB" "$STG_IMAGEN_BD"; do
    chk "imagen $e en local" "$(si docker image inspect "$e")" si
  done
  info "$STG_IMAGEN_WEB creada el $(docker image inspect -f '{{.Created}}' "$STG_IMAGEN_WEB" \
    2>/dev/null | cut -c1-10)"
  if [ -n "$STG_DOCKERFILE" ] && [ -f "$STG_DOCKERFILE" ]; then
    h=$(docker image inspect -f '{{index .Config.Labels "odoo-dev.dockerfile-hash"}}' \
      "$STG_IMAGEN_WEB" 2>/dev/null || true)
    chk "imagen construida con el Dockerfile actual ($STG_DOCKERFILE)" "$h" \
      "$(sha256sum "$STG_DOCKERFILE" | cut -c1-16)" info
  fi
  chk "puerto 127.0.0.1:$STG_PUERTO libre o de esta instancia" \
    "$(ss -ltnH 2>/dev/null | awk '{print $4}' | grep -cE "[:.]$STG_PUERTO\$" || true)" \
    "$(dc ps --status running --services 2>/dev/null | grep -cx web || true)"
  chk "la otra instancia ($STG_OTRO_PROYECTO) parada" "$(otro)" 0
  info "esta instancia ($STG_PROYECTO): $(docker ps -q --filter \
    "label=com.docker.compose.project=$STG_PROYECTO" | grep -c . || true) contenedores en marcha"
  info "carpeta $STG_DIR: $(if [ -e "$STG_DIR/docker-compose.yml" ]; then echo 'montada'; \
    else echo 'sin montar'; fi)"

  echo "== 3. Origen de la BD ($STG_ORIGEN)"
  case "$STG_ORIGEN" in
    zip|dump)
      chk "archivo de origen legible" "$(si test -r "$STG_ORIGEN_ARCHIVO")" si
      if [ -r "$STG_ORIGEN_ARCHIVO" ]; then
        chk "sha256 del origen" "$(sha256sum "$STG_ORIGEN_ARCHIVO" | cut -d' ' -f1)" \
          "$STG_ORIGEN_SHA256"
        chk "permisos del origen" "$(stat -c %a "$STG_ORIGEN_ARCHIVO")" 600 info
        info "tamaño: $(stat -c %s "$STG_ORIGEN_ARCHIVO") bytes; fecha:" \
          "$(stat -c %y "$STG_ORIGEN_ARCHIVO" | cut -c1-16)"
      fi ;;
    demo) info "BD de demostración con $STG_DEMO_MODULOS" ;;
    *) falla "STG_ORIGEN desconocido: $STG_ORIGEN" ;;
  esac
  cabd "origen" "$STG_ORIGEN_DESC"

  echo "== 4. VPS: instancias de producción en /opt/odoo* (solo informa)"
  for f in /opt/odoo*/docker-compose.yml; do
    [ -e "$f" ] || { info "ninguna (no es un VPS de la infraestructura)"; break; }
    d=$(dirname "$f")
    info "$d: imagen/build $(grep -m1 -E '^\s+(image|build):' "$f" | tr -s ' ')"
    v=$(git -C "$d/odoo-core" log -1 --format='%h %cs' 2>/dev/null || echo 'sin git')
    info "$d: odoo-core $v; logfile $(grep -c '^logfile' "$d/config/odoo.conf" 2>/dev/null \
      || true); workers $(sed -n 's/^workers *= *//p' "$d/config/odoo.conf" 2>/dev/null)"
    info "$d: pns_* en addons: [$(pns_en "$d/addons" | una)]"
  done
  if [ -n "$STG_PROVEEDOR_HOST" ]; then
    info "salida al proveedor: $(curl -sS -o /dev/null -w '%{http_code}' --max-time 8 \
      "https://$STG_PROVEEDOR_HOST/" 2>&1 || true)"
  fi
  fin "Sigue con t2 (addons y código) y después t1."
}
lanzar t0
