#!/usr/bin/env bash
# t3_bd.sh (instancia): carga la BD del staging desde un backup .zip de Odoo, un pg_dump -Fc con
# su filestore o una BD de demostración; después, odoo neutralize, web.base.url y N-1. Antes,
# la paridad: módulos de la copia sin código y librerías que no se importan. CONFIRMAR=1 escribe.
set -euo pipefail
. "$(dirname "$0")/comun.sh"
TANDA="STG t3"
TMP="$STG_TRABAJO/tmp"

modulos_copia() {
  case "$STG_ORIGEN" in
    zip) unzip -p "$STG_ORIGEN_ARCHIVO" manifest.json | python3 -I -c '
import json, sys
print(",".join(sorted(json.load(sys.stdin)["modules"])))' ;;
    demo) echo "base,$STG_DEMO_MODULOS" ;;
    dump) echo "" ;;
  esac
}
main() {
  cab t3
  local T1 n p par mods fs
  echo "== 1. Comprobaciones previas"
  huellas
  desde_tandas
  T1=$(grep -l '== STG t1: TODO OK. Sigue con t3.' "$SAL"/t1-*.txt 2>/dev/null | tail -1 || true)
  chk "instancia montada por una t1 con TODO OK" "$( [ -n "$T1" ] && echo si || echo no)" si
  chk "PostgreSQL de la instancia en marcha" "$(bd_en_marcha)" 1
  chk "web parado" "$(web)" 0
  chk "la BD $STG_BD no existe" "$(bd_existe)" 0
  case "$STG_ORIGEN" in
    zip)
      chk "sha256 del .zip" "$(sha256sum "$STG_ORIGEN_ARCHIVO" | cut -d' ' -f1)" \
        "$STG_ORIGEN_SHA256"
      chk "el .zip lleva dump.sql y manifest.json" "$(unzip -Z1 "$STG_ORIGEN_ARCHIVO" \
        | grep -cxE 'dump.sql|manifest.json' || true)" 2
      fs=$(unzip -Z1 "$STG_ORIGEN_ARCHIVO" | grep -c '^filestore/.*[^/]$' || true)
      info "archivos de filestore/ en el .zip: $fs"
      chk "versión del manifest.json" "$(unzip -p "$STG_ORIGEN_ARCHIVO" manifest.json \
        | python3 -I -c 'import json,sys; print(json.load(sys.stdin)["version"])')" 17.0 ;;
    dump)
      chk "sha256 del .dump" "$(sha256sum "$STG_ORIGEN_ARCHIVO" | cut -d' ' -f1)" \
        "$STG_ORIGEN_SHA256"
      n=$(dc exec -T db pg_restore -l < "$STG_ORIGEN_ARCHIVO" 2>/dev/null \
        | grep -c ' TABLE DATA ' || true)
      chk "pg_restore -l del .dump (tablas con datos)" "$( [ "$n" -gt 0 ] && echo si || echo no)" si
      chk "filestore .tar.gz legible" "$(si tar -tzf "$STG_ORIGEN_FILESTORE")" si ;;
    demo) info "demostración: base,$STG_DEMO_MODULOS con datos de demostración y $STG_IDIOMA" ;;
  esac
  corte "comprobaciones del origen"

  echo "== 2. Paridad (código y librerías; contenedor desechable del proyecto)"
  mods=$(modulos_copia)
  [ -n "$mods" ] || mods=base
  par=$(dc run --rm --no-deps -T -e STG_MODULOS_COPIA="$mods,${STG_MODULOS}" \
    --entrypoint python3 web - < "$STG_TANDAS_DIR/paridad.py" 2>&1 || true)
  printf '%s\n' "$par" | grep -E '^(FALTA|LIB)' | sed 's/^/   /' || true
  printf '%s\n' "$par" | grep '^DUP' | sed 's/^/   INFO /' || true
  p=$(printf '%s\n' "$par" | grep '^RESUMEN' | tail -1)
  info "paridad: $p (módulos|faltan|duplicados|librerías que fallan)"
  chk "módulos sin código" "$(printf '%s' "$p" | cut -d'|' -f3)" 0
  chk "librerías que no se importan" "$(printf '%s' "$p" | cut -d'|' -f5)" 0
  res PAR "$([ "$F" = 0 ] && echo OK || echo FALLA)" "paridad $p"
  corte "paridad"
  if ! confirmar; then
    echo "PRUEBA: crearía $STG_BD desde $STG_ORIGEN, neutralizaría y comprobaría N-1."
    fin "Vuelve a lanzarla con CONFIRMAR=1."
    return
  fi

  echo "== 3. [ESCRIBE] BD $STG_BD desde $STG_ORIGEN"
  mkdir -p "$TMP" && chmod 700 "$TMP"
  case "$STG_ORIGEN" in
    zip)
      dc exec -T db createdb -U odoo -O odoo "$STG_BD"
      unzip -p "$STG_ORIGEN_ARCHIVO" dump.sql \
        | dc exec -T db psql -U odoo -d "$STG_BD" -X -q -o /dev/null > "$TMP/psql.log" 2>&1 || true
      n=$(grep -c 'ERROR:' "$TMP/psql.log" || true)
      chk "errores de psql al cargar dump.sql" "$n" 0
      grep 'ERROR:' "$TMP/psql.log" | head -5 | cut -c1-160 | sed 's/^/   /' || true
      rm -rf -- "$TMP/fs" && mkdir -p "$TMP/fs"
      unzip -q "$STG_ORIGEN_ARCHIVO" 'filestore/*' -d "$TMP/fs"
      tar -C "$TMP/fs/filestore" -cf - . | dc run --rm --no-deps -T --entrypoint sh web -c \
        "mkdir -p /var/lib/odoo/filestore/$STG_BD && tar -xf - -C /var/lib/odoo/filestore/$STG_BD"
      rm -rf -- "$TMP/fs" ;;
    dump)
      dc exec -T db createdb -U odoo -O odoo "$STG_BD"
      dc exec -T db pg_restore -U odoo -d "$STG_BD" --no-owner --role=odoo \
        < "$STG_ORIGEN_ARCHIVO" > "$TMP/restore.log" 2>&1 || true
      chk "errores de pg_restore" "$(grep -c 'error:' "$TMP/restore.log" || true)" 0
      dc run --rm --no-deps -T --entrypoint sh web -c "mkdir -p /var/lib/odoo/filestore/$STG_BD \
        && tar -xzf - -C /var/lib/odoo/filestore/$STG_BD" < "$STG_ORIGEN_FILESTORE"
      fs=$(tar -tzf "$STG_ORIGEN_FILESTORE" | grep -c '[^/]$' || true) ;;
    demo)
      odoo_run -d "$STG_BD" -i "base,$STG_DEMO_MODULOS" --load-language="$STG_IDIOMA" \
        --stop-after-init < /dev/null > "$TMP/demo.log" 2>&1 || true
      chk "errores al crear la demostración" \
        "$(grep -cE ' (ERROR|CRITICAL) ' "$TMP/demo.log" || true)" 0
      fs="" ;;
  esac
  if [ -n "$fs" ]; then
    chk "archivos del filestore en el volumen" "$(dc run --rm --no-deps -T --entrypoint sh web \
      -c "find /var/lib/odoo/filestore/$STG_BD -type f | wc -l" 2>/dev/null | tr -d ' \r')" "$fs"
  fi
  corte "carga"

  echo "== 4. [ESCRIBE] odoo neutralize, web.base.url y N-1"
  odoo_run neutralize -d "$STG_BD" < /dev/null > "$TMP/neutralize.log" 2>&1 || true
  chk "odoo neutralize sin ERROR" "$(grep -cE ' (ERROR|CRITICAL) |Traceback' \
    "$TMP/neutralize.log" || true)" 0
  stgsqlw <<SQL
INSERT INTO ir_config_parameter (key, value, create_uid, write_uid, create_date, write_date)
VALUES ('web.base.url', '$STG_URL', 1, 1, now(), now()),
       ('web.base.url.freeze', 'True', 1, 1, now(), now())
ON CONFLICT (key) DO UPDATE SET value = EXCLUDED.value, write_date = now();
SQL
  chk "web.base.url" "$(q <<< "SELECT value FROM ir_config_parameter WHERE key = 'web.base.url'")" \
    "$STG_URL"
  n1
  res N-1 "$([ "$F" = 0 ] && echo OK || echo FALLA)" \
    "t3, tras odoo neutralize: is_neutralized true; correo 1 (invalid); crons 1 (autovacuum)"
  info "tamaño de la BD: $(q <<< "SELECT pg_size_pretty(pg_database_size('$STG_BD'))")"
  cabd "BD" "$STG_BD desde $STG_ORIGEN ($STG_ORIGEN_DESC)"
  cabd "neutralizada" "odoo neutralize (t3): N-1 $([ "$F" = 0 ] && echo OK || echo FALLA)"
  fin "Sigue con t4."
}
lanzar t3
