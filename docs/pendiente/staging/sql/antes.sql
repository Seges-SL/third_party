-- P-01 a P-08 y datos «antiguos» antes del -u (staging de pns_ai en la 17; sección 3 del
-- documento). Solo lectura. Un bloque «## id» por comprobación (psql -At -F '|').
BEGIN TRANSACTION READ ONLY;
\echo '## P-01'
SELECT name, state, latest_version
  FROM ir_module_module
 WHERE (name LIKE 'pns\_%' OR name LIKE 'spreadsheet%' OR name LIKE 'l10n\_in%'
        OR name IN ('mass_mailing_sms', 'crm_iap_mine', 'auth_oauth', 'auth_ldap'))
   AND (state <> 'uninstalled' OR name LIKE 'pns\_%')
 ORDER BY name;
\echo '## P-02'
SELECT count(*)
  FROM chatboo_canvas_page_user_rel r
  JOIN res_users u ON u.id = r.user_id
 WHERE u.share;
\echo '## P-03'
SELECT d.noupdate, r.active, r.perm_read, r.perm_write, r.perm_create, r.perm_unlink
  FROM ir_model_data d
  JOIN ir_rule r ON r.id = d.res_id
 WHERE d.model = 'ir.rule' AND d.module = 'pns_ai_chatboo'
   AND d.name = 'chatboo_canvas_page_admin_rule';
\echo '## P-04'
SELECT id, name, service_name, show_token, md5(coalesce(account_token, '')) AS huella_token,
       create_date, write_date
  FROM iap_account
 ORDER BY id;
\echo '## P-05'
SELECT id, name, code, server_type, api_type, url, base_url, active
  FROM ai_api_server
 ORDER BY id;
\echo '## P-06'
SELECT u.login, u.active, (coalesce(u.password, '') <> '') AS clave_local
  FROM res_users u
  JOIN res_groups_users_rel gu ON gu.uid = u.id
  JOIN ir_model_data d ON d.model = 'res.groups' AND d.res_id = gu.gid
 WHERE d.module = 'pns_ai_mcp' AND d.name = 'group_ai_admin'
 ORDER BY u.login;
\echo '## P-07'
SELECT key, value
  FROM ir_config_parameter
 WHERE key IN ('pns_ai_mcp.mcp_allowed_origins', 'web.base.url')
 ORDER BY key;
\echo '## P-08'
SELECT v.id, v.name, v.model, pd.module || '.' || pd.name AS padre,
       v.arch_db::text LIKE '%attrs%' AS en_arch_db,
       coalesce(v.arch_prev, '') LIKE '%attrs%' AS en_arch_prev
  FROM ir_ui_view v
  JOIN ir_model_data pd ON pd.model = 'ir.ui.view' AND pd.res_id = v.inherit_id
                       AND pd.module LIKE 'pns%'
  LEFT JOIN ir_model_data d ON d.model = 'ir.ui.view' AND d.res_id = v.id
 WHERE (v.arch_db::text LIKE '%attrs%' OR coalesce(v.arch_prev, '') LIKE '%attrs%')
   AND (d.id IS NULL OR d.module NOT LIKE 'pns%')
 ORDER BY v.id;
\echo '## ANTIGUOS'
SELECT 'sesiones', count(*)
  FROM chatboo_session s JOIN res_users u ON u.id = s.user_id
 WHERE u.login LIKE 'seges\_stg\_%';
SELECT 'paginas', count(*)
  FROM chatboo_canvas_page p JOIN res_users u ON u.id = p.owner_id
 WHERE u.login LIKE 'seges\_stg\_%';
SELECT 'compartidas_con_interno', count(DISTINCT r.page_id)
  FROM chatboo_canvas_page_user_rel r
  JOIN chatboo_canvas_page p ON p.id = r.page_id
  JOIN res_users o ON o.id = p.owner_id
  JOIN res_users u ON u.id = r.user_id
 WHERE o.login LIKE 'seges\_stg\_%' AND NOT u.share;
SELECT 'claves_mcp', count(*)
  FROM ai_mcp_user m JOIN res_users u ON u.id = m.user_id
 WHERE u.login LIKE 'seges\_stg\_%' AND m.mcp_api_key_hash IS NOT NULL;
SELECT 'usuarios_activos', count(*) FROM res_users WHERE login LIKE 'seges\_stg\_%' AND active;
ROLLBACK;
