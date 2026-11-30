-- Comprobaciones por SQL después del -u (staging de pns_ai en la 17): S-32 (= P-03), S-14
-- (= P-04) y S-18. Solo lectura; un bloque «## id» por comprobación (psql -At -F '|').
-- S-18 no lee el mensaje (lleva el PIN): solo su id, su fecha, su canal y su longitud.
BEGIN TRANSACTION READ ONLY;
\echo '## S-32'
SELECT d.noupdate, r.active, r.perm_read, r.perm_write, r.perm_create, r.perm_unlink
  FROM ir_model_data d
  JOIN ir_rule r ON r.id = d.res_id
 WHERE d.model = 'ir.rule' AND d.module = 'pns_ai_chatboo'
   AND d.name = 'chatboo_canvas_page_admin_rule';
\echo '## S-14'
SELECT id, name, service_name, show_token, md5(coalesce(account_token, '')) AS huella_token,
       create_date, write_date
  FROM iap_account
 ORDER BY id;
\echo '## S-18'
SELECT id, create_date, channel, length(message) AS largo
  FROM bus_bus
 WHERE message LIKE '%pns_key_pin%'
 ORDER BY id DESC
 LIMIT 10;
\echo '## P-01'
SELECT name, state, latest_version
  FROM ir_module_module
 WHERE name IN ('pns_base', 'pns_ai_mcp', 'pns_ai_chatboo')
 ORDER BY name;
\echo '## MEDIAS'
SELECT count(*) FROM ir_module_module WHERE state IN ('to upgrade', 'to install', 'to remove');
\echo '## P-07'
SELECT key, value
  FROM ir_config_parameter
 WHERE key IN ('pns_ai_mcp.mcp_allowed_origins', 'web.base.url')
 ORDER BY key;
ROLLBACK;
