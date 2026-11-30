#!/usr/bin/env bash
# t1_montar.sh (instancia): carpeta, addons (:ro), .env, docker-compose.yml y odoo.conf del
# staging, con su PostgreSQL. Escucha solo en 127.0.0.1, workers = 0, log a archivo (decisiones
# 265 y 266). No borra nada: si la carpeta ya tiene un compose, para. CONFIRMAR=1 escribe.
set -euo pipefail
. "$(dirname "$0")/comun.sh"
TANDA="STG t1"

azar() { head -c 24 /dev/urandom | od -An -tx1 | tr -d ' \n'; }
# carpeta de cada addon (nombre=ruta), en el orden de STG_ADDONS
rutas_addons() {
  local e nombre resto commit
  for e in $STG_ADDONS; do
    nombre=${e%%=*}
    resto=${e#*=}
    case "$resto" in
      git:*) commit=${resto##*@}; echo "$nombre=$STG_DIR/addons/$nombre-$(c7 "$commit")" ;;
      *) echo "$nombre=$resto" ;;
    esac
  done
}
compose_yml() {
  local i=0 l
  cat <<EOF
# Staging de pns_ai en la 17 (t1_montar.sh). Generado: $(date -u +%FT%TZ). No editar a mano.
name: $STG_PROYECTO
services:
  web:
    image: \${STG_IMAGEN_WEB}
    restart: unless-stopped
    depends_on: [db]
    ports: ["127.0.0.1:\${STG_PUERTO}:8069"]
    mem_limit: \${STG_MEM_WEB}
    environment: [HOST=db, USER=odoo, "PASSWORD=\${POSTGRES_PASSWORD}"]
    volumes:
      - web-data:/var/lib/odoo
      - ./config:/etc/odoo:ro
      - ./logs:/var/log/odoo
      - ./addons/pns/\${STG_PNS}:/mnt/stg/0-pns:ro
EOF
  while IFS= read -r l; do
    i=$((i + 1))
    echo "      - ${l#*=}:/mnt/stg/$i-${l%%=*}:ro"
  done < <(rutas_addons)
  cat <<'EOF'
  db:
    image: ${STG_IMAGEN_BD}
    restart: unless-stopped
    mem_limit: ${STG_MEM_BD}
    environment:
      - POSTGRES_DB=postgres
      - POSTGRES_USER=odoo
      - POSTGRES_PASSWORD=${POSTGRES_PASSWORD}
    volumes: [db-data:/var/lib/postgresql/data]
  pruebas:
    image: ${STG_IMAGEN_WEB}
    profiles: [pruebas]
    entrypoint: ["python3", "/pruebas/redir.py"]
    mem_limit: 128m
    volumes: [./pruebas:/pruebas:ro]
volumes:
  db-data: {}
  web-data: {}
EOF
}
# addons_path: las carpetas con módulos de cada montaje, como odoo-dev (profundidad 4)
addons_path() {
  local i=0 l host cont m
  {
    echo /mnt/stg/0-pns
    while IFS= read -r l; do
      i=$((i + 1))
      host=${l#*=}
      cont="/mnt/stg/$i-${l%%=*}"
      find "$host" -maxdepth 4 -name __manifest__.py -not -path '*/.git/*' 2>/dev/null \
        | while IFS= read -r m; do
            m=$(dirname "$(dirname "$m")")
            echo "$cont${m#"$host"}"
          done | LC_ALL=C sort -u
    done < <(rutas_addons)
  } | awk '!v[$0]++' | paste -sd, -
}
odoo_conf() {
  cat <<EOF
; Staging de pns_ai en la 17 (t1_montar.sh). Generado: $(date -u +%FT%TZ). No editar a mano.
[options]
admin_passwd = $1
addons_path = $2
data_dir = /var/lib/odoo
db_name = $STG_BD
dbfilter = ^$STG_BD\$
list_db = False
proxy_mode = False
workers = 0
max_cron_threads = 0
logfile = /var/log/odoo/odoo-server.log
log_level = info
EOF
}

main() {
  cab t1
  local T0 e nombre resto commit o d n libres
  echo "== 1. Comprobaciones previas"
  huellas
  desde_tandas
  T0=$(ultima "$SAL/t0-*.txt")
  chk "última t0 (${T0##*/}) con TODO OK" "$(marca "$T0" '== STG t0: TODO OK.')" 1
  chk "sin compose en $STG_DIR (t1 no rehace una instancia)" \
    "$(si test -e "$STG_DIR/docker-compose.yml")" no
  chk "puerto 127.0.0.1:$STG_PUERTO libre" \
    "$(ss -ltnH 2>/dev/null | awk '{print $4}' | grep -cE "[:.]$STG_PUERTO\$" || true)" 0
  chk "la otra instancia ($STG_OTRO_PROYECTO) parada" "$(otro)" 0
  for e in "$STG_IMAGEN_WEB" "$STG_IMAGEN_BD"; do
    chk "imagen $e en local (no se construye ni se descarga)" \
      "$(si docker image inspect "$e")" si
  done
  o="$STG_TRABAJO/entrega/pns-$(c7 "$STG_COMMIT_R17").tar.gz"
  chk "entrega de R17 con su huella" \
    "$(cd "$STG_TRABAJO/entrega" 2>/dev/null && sha256sum -c --quiet "$o.sha256" 2>&1 \
      && echo OK)" OK
  for e in $STG_ADDONS; do
    nombre=${e%%=*}
    resto=${e#*=}
    case "$resto" in
      git:*) commit=${resto##*@}
        o="$STG_TRABAJO/entrega/addons-$nombre-$(c7 "$commit").tar.gz"
        chk "entrega de $nombre ($(c7 "$commit"))" "$(cd "$STG_TRABAJO/entrega" 2>/dev/null \
          && sha256sum -c --quiet "$o.sha256" 2>&1 && echo OK)" OK ;;
      *) chk "carpeta de $nombre ($resto)" "$(si test -d "$resto")" si
        chk "$nombre sin pns_* (decisión 269)" "$(pns_en "$resto" | una)" "" ;;
    esac
  done
  libres=$(awk '/MemAvailable/ {print int($2/1024)}' /proc/meminfo)
  chk "memoria disponible ≥ límites de web y bd" \
    "$( [ "$libres" -ge $(( $(mb "$STG_MEM_WEB") + $(mb "$STG_MEM_BD") )) ] && echo si \
      || echo "no: $libres MB")" si info
  corte "comprobaciones previas"
  if ! confirmar; then
    echo "== PRUEBA: escribiría este docker-compose.yml (y odoo.conf con admin_passwd generado)"
    compose_yml | sed 's/^/   /'
    echo "PRUEBA: no se ha escrito nada. Lánzala con CONFIRMAR=1."
    fin "Vuelve a lanzarla con CONFIRMAR=1."
    return
  fi

  echo "== 2. [ESCRIBE] Carpeta $STG_DIR y addons"
  if [ "$STG_SUDO_DIR" = 1 ]; then sudo install -d -o "$(id -u)" -g "$(id -g)" -m 750 "$STG_DIR"
  else mkdir -p "$STG_DIR" && chmod 750 "$STG_DIR"; fi
  mkdir -p "$STG_DIR"/{config,addons/pns,pruebas}
  install -d -m 0777 "$STG_DIR/logs"
  chmod 755 "$STG_DIR/config" "$STG_DIR/addons" "$STG_DIR/addons/pns"
  cp "$STG_TANDAS_DIR/pruebas/redir.py" "$STG_DIR/pruebas/"
  chmod 755 "$STG_DIR/pruebas" && chmod 644 "$STG_DIR/pruebas/redir.py"
  for e in $STG_ADDONS; do
    nombre=${e%%=*}
    resto=${e#*=}
    case "$resto" in git:*) ;; *) continue ;; esac
    commit=${resto##*@}
    d="$STG_DIR/addons/$nombre-$(c7 "$commit")"
    o="$STG_TRABAJO/entrega/addons-$nombre-$(c7 "$commit").tar.gz"
    mkdir -p "$d" && tar -xzf "$o" -C "$d" && chmod -R a+rX "$d"
    chk "$nombre extraído: árbol = el de t2" "$(arbol "$d" .)" "$(cat "$o.huella")"
    chk "$nombre sin pns_* (decisión 269)" "$(pns_en "$d" | una)" ""
  done
  d="$STG_DIR/addons/pns/$(c7 "$STG_COMMIT_R17")"
  o="$STG_TRABAJO/entrega/pns-$(c7 "$STG_COMMIT_R17").tar.gz"
  mkdir -p "$d" && tar -xzf "$o" -C "$d" && chmod -R a+rX "$d"
  chk "pns_* de R17 extraídos: árbol" "$(arbol "$d" $PNS)" "$STG_HUELLA_R17"
  corte "addons"

  echo "== 3. [ESCRIBE] .env (600), docker-compose.yml y odoo.conf"
  umask 077
  {
    echo "STG_IMAGEN_WEB=$STG_IMAGEN_WEB"
    echo "STG_IMAGEN_BD=$STG_IMAGEN_BD"
    echo "STG_PUERTO=$STG_PUERTO"
    echo "STG_MEM_WEB=$STG_MEM_WEB"
    echo "STG_MEM_BD=$STG_MEM_BD"
    echo "STG_PNS=$(c7 "$STG_COMMIT_R17")"
    echo "POSTGRES_PASSWORD=$(azar)"
  } > "$STG_DIR/.env"
  umask 022
  compose_yml > "$STG_DIR/docker-compose.yml"
  odoo_conf "$(azar)" "$(addons_path)" > "$STG_DIR/config/odoo.conf"
  chmod 644 "$STG_DIR/config/odoo.conf" "$STG_DIR/docker-compose.yml"
  info "contraseñas de PostgreSQL y admin_passwd: generadas (no se muestran)"
  info "addons_path: $(grep -c . < <(sed -n 's/^addons_path = //p' "$STG_DIR/config/odoo.conf" \
    | tr ',' '\n')) carpetas"
  chk "docker compose config" "$(dc config -q 2>&1 && echo OK)" OK
  corte "compose"

  echo "== 4. [ESCRIBE] PostgreSQL de la instancia"
  dc up -d db 2>&1 | sed 's/^/   /'
  for n in $(seq 1 30); do
    dc exec -T db pg_isready -U odoo -q 2>/dev/null && break
    sleep 2
    [ "$n" = 30 ] || true
  done
  chk "pg_isready" "$(dc exec -T db pg_isready -U odoo -q 2>/dev/null && echo OK)" OK
  chk "web sin arrancar" "$(web)" 0

  echo "== 5. Imagen: core y librerías (contenedor desechable del proyecto)"
  o=$(dc run --rm --no-deps -T --entrypoint python3 web -c '
import os, odoo.release as r
p = r.__file__
import openpyxl, reportlab, requests
print(r.version, os.popen("date -u -r " + p + " +%Y%m%d").read().strip(),
      openpyxl.__version__, reportlab.Version, requests.__version__)' 2>/dev/null || true)
  chk "core 17.0 e imports de openpyxl, reportlab y requests" \
    "$(printf '%s\n' "$o" | awk '{print $1}' | tail -1 | cut -d- -f1)" 17.0
  info "core $(printf '%s\n' "$o" | tail -1)" \
    "(versión, fecha de release.py, openpyxl, reportlab y requests)"
  cabd "imagen" "$STG_IMAGEN_WEB ($(docker image inspect -f '{{.Created}}' "$STG_IMAGEN_WEB" \
    | cut -c1-10)); core 17.0-$(printf '%s\n' "$o" | tail -1 | awk '{print $2}')"
  cabd "URL" "$STG_URL"
  fin "Sigue con t3."
}
lanzar t1
