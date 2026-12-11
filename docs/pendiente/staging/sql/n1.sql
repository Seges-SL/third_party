-- N-1, neutralización (staging de pns_ai en la 17; sección 2.4 del documento). Solo lectura.
-- `odoo neutralize` de la 17 (base/data/neutralize.sql) deja activo un servidor de correo
-- ficticio con smtp_host 'invalid' y el cron base.autovacuum_job; marca database.is_neutralized.
-- Salida, una línea por consulta (psql -At -F '|'):
--   1 database.is_neutralized (en minúsculas) o «ausente»
--   2 servidores de correo activos|sus smtp_host
--   3 crons activos|sus xmlid
--   4 servidores de correo entrante activos («no» si no hay fetchmail)
--   5 acciones webhook sin neutralizar
BEGIN TRANSACTION READ ONLY;
SELECT coalesce((SELECT lower(value) FROM ir_config_parameter
                  WHERE key = 'database.is_neutralized'), 'ausente');
SELECT count(*) FILTER (WHERE active) || '|'
       || coalesce(string_agg(smtp_host, ',' ORDER BY id) FILTER (WHERE active), '')
  FROM ir_mail_server;
SELECT count(*) FILTER (WHERE c.active) || '|'
       || coalesce(string_agg(coalesce(d.module || '.' || d.name, 'id ' || c.id), ','
                              ORDER BY c.id) FILTER (WHERE c.active), '')
  FROM ir_cron c
  LEFT JOIN ir_model_data d ON d.model = 'ir.cron' AND d.res_id = c.id;
SELECT CASE WHEN to_regclass('public.fetchmail_server') IS NULL THEN 'no'
            ELSE (SELECT count(*)::text FROM fetchmail_server WHERE active) END;
SELECT count(*) FROM ir_act_server
 WHERE state = 'webhook' AND coalesce(webhook_url, '') <> 'neutralization - disable webhook';
ROLLBACK;
