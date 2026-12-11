-- S-06 (papelera del diario de cambios) antes y después de cada paso, sobre el evento de calendario
-- seges_stg_s06 (decisión de Sergio, 11/12/2026: no un contacto). Solo lectura. Un bloque «## id» por
-- comprobación (psql -At -F '|'). Sin datos: ids, estados, recuentos y marcas del after_json.
BEGIN TRANSACTION READ ONLY;
\echo '## S06-diario'
SELECT j.id, j.op, j.state, j.reversible, j.reverts_id, j.origin, j.model_name, j.safe_operation_id,
       j.after_json::jsonb #>> '{meta,quarantine}' AS cuarentena,
       j.after_json::jsonb #>> '{meta,reverted}' AS revertida
  FROM ai_change_journal j ORDER BY j.id;
\echo '## S06-papelera'
SELECT count(*) FROM ai_change_journal
 WHERE op = 'unlink' AND state = 'applied' AND reversible AND reverts_id IS NULL
   AND after_json::jsonb #>> '{meta,quarantine}' = 'true';
\echo '## S06-evento'
SELECT count(*), count(*) FILTER (WHERE active), string_agg(id::text, ',' ORDER BY id)
  FROM calendar_event WHERE name = 'seges_stg_s06';
\echo '## S06-nombre'
SELECT 'res_partner', count(*) FROM res_partner WHERE name = 'seges_stg_s06'
UNION ALL
SELECT 'calendar_event', count(*) FROM calendar_event WHERE name = 'seges_stg_s06';
\echo '## S06-planes'
SELECT id, status, operation_type, model_name, records_count, user_id, confirmed_by_uid
  FROM ai_safe_operation WHERE id > 9 ORDER BY id;
\echo '## S06-marcas'
SELECT (SELECT max(id) FROM ai_log), (SELECT max(id) FROM ai_safe_operation),
       (SELECT max(id) FROM ai_change_journal), (SELECT max(id) FROM chatboo_session),
       (SELECT max(id) FROM chatboo_async_request);
ROLLBACK;
