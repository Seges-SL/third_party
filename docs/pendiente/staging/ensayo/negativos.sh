#!/usr/bin/env bash
# ensayo/negativos.sh: casos negativos de las tandas en el ensayo desechable (ens_pns_ai_17).
# Cada caso provoca un fallo, lanza la tanda, busca el FALLO esperado en su salida, comprueba que
# el estado de la instancia no ha cambiado y deshace el cambio. Uso:
#   STG_ENSAYO_DIR=<carpeta> bash negativos.sh <caso> [...]   (o «todos»)
# Solo para el ensayo: escribe en la BD del ensayo con psql y cambia archivos de su carpeta.
set -euo pipefail
: "${STG_ENSAYO_DIR:?STG_ENSAYO_DIR sin definir}"
STG_ENV=${STG_ENV:-$(cd "$(dirname "$0")" && pwd)/stg.env}
export STG_ENV STG_ENSAYO_DIR
T="$STG_ENSAYO_DIR/tandas"
# shellcheck source=../comun.sh
. "$T/comun.sh"
[ "$STG_PROYECTO" = ens_pns_ai_17 ] || { echo "Solo en el ensayo (ens_pns_ai_17)"; exit 1; }

# huella del estado: usuarios, módulos, código montado, web y log
estado() {
  printf '%s|%s|%s|%s\n' \
    "$(q <<< "SELECT count(*) || ',' || sum(length(login)) FROM res_users")" \
    "$(q <<< "SELECT md5(string_agg(name || state || coalesce(latest_version, ''), ','
      ORDER BY name)) FROM ir_module_module")" "$(pns_actual)" "$(web)" | md5sum | cut -c1-12
}
# caso <nombre> <texto esperado en la salida> <tanda> [argumentos]: lanza y comprueba
caso() {
  local n=$1 p=$2 antes despues o rc
  shift 2
  antes=$(estado)
  set +e
  "$@" > /dev/null 2>&1 < /dev/null
  rc=$?
  set -e
  o=$(ls -t "$SAL"/t*.txt 2>/dev/null | head -1 || true)
  despues=$(estado)
  printf 'NEG|%s|%s|%s|rc %s|estado %s|%s\n' "$n" "${p:0:70}" \
    "$(grep -qF -- "$p" "$o" && echo 'FALLO esperado' || echo 'NO ENCONTRADO')" "$rc" \
    "$( [ "$antes" = "$despues" ] && echo igual || echo CAMBIADO)" "${o##*/}"
}
sqlw() { stgsqlw > /dev/null; }

n1_cron() {
  sqlw <<< "UPDATE ir_cron SET active = true WHERE id = (SELECT min(c.id) FROM ir_cron c
    LEFT JOIN ir_model_data d ON d.res_id = c.id AND d.model = 'ir.cron'
    WHERE coalesce(d.name, '') <> 'autovacuum_job' AND NOT c.active)
    RETURNING id"
  caso n1_cron "FALLO   N-1 crons activos" bash "$T/t5_antes.sh"
  caso n1_cron_t7 "FALLO   N-1 crons activos" bash "$T/t7_actualizar.sh"
  sqlw <<< "UPDATE ir_cron SET active = false WHERE active AND id NOT IN (SELECT res_id
    FROM ir_model_data WHERE model = 'ir.cron' AND name = 'autovacuum_job')"
}
n1_correo() {
  sqlw <<< "INSERT INTO ir_mail_server (name, smtp_host, smtp_port, smtp_encryption, active,
    smtp_authentication, sequence) VALUES ('seges_stg_neg', 'smtp.example.invalid', 25, 'none',
    true, 'login', 99)"
  caso n1_correo "FALLO   N-1 correo saliente activo" bash "$T/t5_antes.sh"
  sqlw <<< "DELETE FROM ir_mail_server WHERE name = 'seges_stg_neg'"
}
noupdate() {
  sqlw <<< "UPDATE ir_model_data SET noupdate = true WHERE module = 'pns_ai_chatboo'
    AND name = 'chatboo_canvas_page_admin_rule'"
  caso noupdate_t5 "FALLO   P-03 noupdate" bash "$T/t5_antes.sh"
  caso noupdate_t7 "FALLO   P-03 en vivo" bash "$T/t7_actualizar.sh"
  sqlw <<< "UPDATE ir_model_data SET noupdate = false WHERE module = 'pns_ai_chatboo'
    AND name = 'chatboo_canvas_page_admin_rule'"
}
p02() {
  sqlw <<< "INSERT INTO chatboo_canvas_page_user_rel (page_id, user_id) SELECT
    (SELECT min(id) FROM chatboo_canvas_page), (SELECT id FROM res_users
    WHERE login = 'seges_stg_port')"
  caso p02 "#RES|P-02|FALLA|1 lectores" bash "$T/t5_antes.sh"
  sqlw <<< "DELETE FROM chatboo_canvas_page_user_rel WHERE user_id = (SELECT id FROM res_users
    WHERE login = 'seges_stg_port')"
}
p05() {
  sqlw <<< "INSERT INTO ai_api_server (name, code, api_type, server_type, url, active,
    auth_type) VALUES ('{\"en_US\": \"seges_stg_neg\"}', 'seges_stg_neg', 'mcp', 'sse',
    '$STG_URL/web', true, 'none')"
  # la URL redirige (303 a /web/login) solo con el web en marcha
  dc up -d web > /dev/null 2>&1
  esperar_web "$(log_pos)" > /dev/null
  caso p05 "FALLO   P-05 URLs activas que redirigen" bash "$T/t5_antes.sh"
  dc stop web > /dev/null 2>&1
  sqlw <<< "DELETE FROM ai_api_server WHERE code = 'seges_stg_neg'"
}
orden() {
  local p
  p=$(pns_actual)
  fijar_pns "$(c7 "$STG_COMMIT_HEAD")"
  caso orden_t5_head "FALLO   código montado = R17" bash "$T/t5_antes.sh"
  fijar_pns "$p"
}
tandas() {
  echo "# negativo" >> "$T/t5_antes.sh"
  caso tanda_alterada "FALLO   huellas de las tandas" bash "$T/t5_antes.sh"
  sed -i '$ d' "$T/t5_antes.sh"
}
huella_head() {
  local o="$STG_TRABAJO/entrega/pns-$(c7 "$STG_COMMIT_HEAD").tar.gz"
  cp -p "$o" "$o.bak"
  printf 'x' >> "$o"
  caso huella_head "FALLO   entrega del HEAD con su huella" bash "$T/t7_actualizar.sh"
  mv -f "$o.bak" "$o"
}
sin_copia() {
  mv "$STG_TRABAJO/copias/copia_ok" "$STG_TRABAJO/copias/copia_ok.bak"
  caso sin_copia "FALLO   t6 (copia o restaurar)" bash "$T/t7_actualizar.sh"
  mv "$STG_TRABAJO/copias/copia_ok.bak" "$STG_TRABAJO/copias/copia_ok"
}
repetidas() {
  caso t1_repetida "FALLO   sin compose" env CONFIRMAR=1 bash "$T/t1_montar.sh"
  caso t3_bd_existe "FALLO   la BD $STG_BD no existe" env CONFIRMAR=1 bash "$T/t3_bd.sh"
  caso t4_repetida "FALLO   pns_* sin instalar" env CONFIRMAR=1 SEGES_STG_PASSWORD=x \
    bash "$T/t4_r17.sh"
}
s14() {
  sqlw <<< "UPDATE iap_account SET write_date = write_date + interval '1 second'
    WHERE id = (SELECT min(id) FROM iap_account)"
  caso s14 "FALLO   S-14 iap_account igual" env PARTE=http STG_CLAVE_MCP= SEGES_STG_PASSWORD= \
    bash "$T/t8_despues.sh"
  sqlw <<< "UPDATE iap_account SET write_date = write_date - interval '1 second'
    WHERE id = (SELECT min(id) FROM iap_account)"
}
analizador() {
  local L n
  L=$(ls -t "$SAL"/u-*.log 2>/dev/null | head -1 || true)
  for n in "WARNING x odoo.addons.pns_ai_mcp.models.x: aviso nuevo" "ERROR x odoo.x: fallo" \
           "INFO x odoo.x: Traceback (most recent call last):"; do
    { cat "$L"; echo "2026-11-30 00:00:00,000 1 $n"; } > "$STG_TRABAJO/tmp/neg.log"
    printf 'NEG|analizador|%s|%s\n' "${n:0:40}" "$(bash -c ". '$T/comun.sh'
      analizar_log '$STG_TRABAJO/tmp/neg.log' > /dev/null; echo \"\$F fallo(s)\"")"
  done
  grep -v 'Modules loaded.' "$L" > "$STG_TRABAJO/tmp/neg.log"
  printf 'NEG|analizador|sin «Modules loaded.»|%s\n' "$(bash -c ". '$T/comun.sh'
    analizar_log '$STG_TRABAJO/tmp/neg.log' > /dev/null; echo \"\$F fallo(s)\"")"
  rm -f "$STG_TRABAJO/tmp/neg.log"
}
# vista personalizada rota que hereda de pns_ai_chatboo: en la 17 es un WARNING (P-08)
vista_custom() {
  sqlw <<< "INSERT INTO ir_ui_view (name, type, model, inherit_id, mode, active, priority,
    arch_db) SELECT 'seges_stg_neg_vista', v.type, v.model, v.id, 'extension', true, 99,
    jsonb_build_object('en_US', '<data><xpath expr=\"//field[@name=''seges_stg_no_existe'']\"'
    || ' position=\"after\"><field name=\"id\"/></xpath></data>')
    FROM ir_ui_view v JOIN ir_model_data d ON d.model = 'ir.ui.view' AND d.res_id = v.id
    WHERE d.module = 'pns_ai_chatboo' AND v.type = 'form' AND v.inherit_id IS NULL LIMIT 1"
  caso vista_custom "FALLO   vistas personalizadas no válidas" env CONFIRMAR=1 \
    bash "$T/t7_actualizar.sh"
  echo "NEG|vista_custom|web tras el fallo|$(web) (esperado 0)"
}
# -u con ERROR: un trigger del ensayo hace fallar la actualización de la regla del 28
u_error() {
  sqlw <<'SQL'
CREATE FUNCTION seges_stg_neg() RETURNS trigger LANGUAGE plpgsql AS
$$ BEGIN RAISE EXCEPTION 'seges_stg_neg: fallo provocado en el ensayo'; END $$;
CREATE TRIGGER seges_stg_neg BEFORE UPDATE ON ir_rule FOR EACH ROW
  WHEN (OLD.perm_write AND NOT NEW.perm_write) EXECUTE FUNCTION seges_stg_neg();
SQL
  caso u_error "FALLO   líneas ERROR o CRITICAL" env CONFIRMAR=1 bash "$T/t7_actualizar.sh"
  echo "NEG|u_error|web tras el fallo|$(web) (esperado 0)"
  echo "NEG|u_error|#F3|$(grep -c '^#F3|ACT|' "$(ls -t "$SAL"/t7-*.txt | head -1)") (esperado 1)"
}

for c in "$@"; do
  case "$c" in
    todos) for x in tandas n1_cron n1_correo noupdate p02 p05 orden huella_head sin_copia \
                    repetidas; do "$x"; done ;;
    *) "$c" ;;
  esac
done
