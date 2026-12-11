# Restos de `pns_ai` en la 17 tras la fase 2

- **Fecha:** 30/11/2026, al cerrar la fase 2 (tanda T10b; decisión 244).
- **Propósito:** reunir en un solo sitio lo que queda abierto en la rama `17.0-pns-ai` después del port: riesgos
  aceptados, observaciones de R17 sin código, menores fuera del port y notas para la rama `14.0`. Cada entrada dice de
  dónde sale y apunta a su registro, sin copiarlo. Nada de esto bloquea la fase 3 (staging).
- **Documentos:**
  - fase 1: `docs/pendiente/fase1_pns_ai_17_3996.md` (hallazgos en la sección 5; lo que va al port y la lista del
    staging, en la sección 7);
  - fase 2: `docs/pendiente/fase2_pns_ai_17_3996.md` (decisiones al principio; una sección por tanda, de la 5 a la 17);
  - registro de parches: `docs/pendiente/parches_pns_ai.md`;
  - plan: `docs/pendiente/plan_pns_ai_17.md`.
- **Formato de cada entrada:** origen (documento, sección y decisión), efecto, por qué queda fuera y qué haría falta.
- **R17:** `pns_base` 17.0.1.2.92, `pns_ai_mcp` 17.0.3.1.996 y `pns_ai_chatboo` 17.0.2.1.597, con los parches de la
  fase 2. Las citas de líneas son de la rama en `be27e9c` y se desplazan con los cambios.

## 1. Seguridad aceptada sin corregir

- **F1-10, la tarjeta `form`:**
  - origen: fase 1, sección 5 (F1-10, decisión 99); lectura previa de T10b (fase 2, sección 17); decisión 240;
  - efecto: el modelo puede escribir en su respuesta una `o_ai_svg_card` de tipo `form` falsa. Con un clic, abre en un
    diálogo el formulario de la acción, el modelo y el `res_id` que elija: con `res_id`, el registro en edición si el
    usuario puede escribirlo; sin él, uno nuevo prellenado con sus valores como `default_*` (solo escalares visibles y
    editables; un Many2one, solo si es legible). El `context` de la acción pasa tal cual
    (`pns_ai_chatboo/utils/form_draft.py`, `form_action`). Escribir exige el «Guardar» del usuario (o un botón de la
    cabecera del formulario), con sus permisos, y sin la tarjeta del plan. Sin comprobar: los `default_*` del contexto
    se propagan a lo que creen los botones de ese diálogo, como en cualquier acción de Odoo;
  - por qué queda fuera: es el diseño del fabricante; la tarjeta legítima tampoco pasa por `safe_plan` y sus valores
    ya salen de datos externos (`ai/skills/system/bill_draft.py`). Distinguir la tarjeta del servidor de la del modelo
    pide marcar el HTML del servidor de una forma que el modelo no pueda imitar;
  - qué haría falta: esa marca (por ejemplo, un valor por página que el saneador exija) o una confirmación propia
    antes de abrir el formulario.
- **F1-10, copiar celda:**
  - origen: fase 1, sección 5 (F1-10); fase 2, sección 17; decisión 240;
  - efecto: un `o_ai_cell_copy` falso copia al portapapeles su `data-copy-text`, no el texto visible
    (`chatboo_charts.js`, `bindCellCopyOnce`); por ejemplo, una fórmula o una orden que el usuario pega en otro sitio;
  - por qué queda fuera: lo mismo que la tarjeta `form` (la marca del servidor); sin servidor ni permisos de por
    medio;
  - qué haría falta: la misma marca, o copiar el texto visible.
- **F1-10, `a.o_ai_namelink`:**
  - origen: fase 1, sección 5 (F1-10 y F1-11); fase 2, secciones 16 (48) y 17; decisión 240;
  - efecto: el enlace abre en otra pestaña un registro que el usuario ya puede abrir; al marcar la fila, el 48 ya
    descarta en el servidor lo que no existe o no se puede leer. Queda un sujeto legible distinto del que se ve, con
    una etiqueta (80 caracteres) escrita por el modelo. Cualquier escritura pasa por la tarjeta del plan, con el
    `display_name` real (el 49);
  - por qué queda fuera y qué haría falta: lo mismo que la tarjeta `form`.
- **Descripción del plan en Autorizaciones:**
  - origen: fase 2, sección 16 (paso 0.b de T10a);
  - efecto: los AI Administrators ven en Autorizaciones la descripción del plan ya escrita con los permisos de su
    dueño: pueden leer nombres que ellos no podrían leer (y no al revés);
  - por qué queda fuera: la descripción se escribe una vez, al crear el plan; es el diseño;
  - qué haría falta: describirla otra vez al mostrarla, con los permisos del que mira.
- **El acuse, desde Autorizaciones:**
  - origen: fase 2, sección 17 (paso 0.a de la parte 1); decisión 253;
  - efecto: si confirma un AI Administrator desde Autorizaciones (`action_confirm_and_execute`), la tarjeta de acuse
    del 51 muestra lo que puede leer él, no el dueño del plan;
  - por qué queda fuera: el acuse se escribe con el `env` de quien confirma, y el parche 51 lo respeta;
  - qué haría falta: decidir para quién es el acuse en ese camino.
- **La caja A con uid 1:**
  - origen: fase 2, sección 8 (T3, caso 24); decisiones 162 y 168; registro, «Caso 24»;
  - efecto: la caja A corre en `su` y se apagan el guardián, O1, el ACL y las reglas; solo llega a ella el código que
    ya corre como uid 1. En la 14 pasa lo mismo;
  - por qué queda fuera: resto conocido, sin código ni test (los caminos de `/mcp` que rechazan a un usuario inactivo
    dependen de la configuración);
  - qué haría falta: que el sandbox no herede `su` del llamador.

## 2. Observaciones de R17, sin código

- **`_inject_screen_arch` sin `_postprocess_access_rights`:**
  - origen: fase 2, sección 7 (T2), decisión 154;
  - efecto: hoy ninguno: las pantallas no tienen `groups=` ni los campos del mixin; solo quedarían sin marcar
    `create`, `edit` y `delete` del formulario;
  - por qué queda fuera y qué haría falta: fuera de T2; aplicarlo como el core en `get_view` si las pantallas llegan
    a tener grupos.
- **El `postcommit` de la vista previa no se vacía:**
  - origen: fase 2, sección 7 (T2), «Para las tandas siguientes»;
  - efecto: como mucho, un aviso del bus sin efecto; igual que en el core (`cr.clear()` no lo toca);
  - por qué queda fuera y qué haría falta: sin efecto conocido; vaciarlo junto con la vista previa.
- **Cursor propio con `commit` en `_persist_cache_isolated`:**
  - origen: fase 2, sección 7 (T2), «Para las tandas siguientes» (`pns_ai_mcp/models/ai_agent.py`);
  - efecto: solo localizado; no se llega a él directamente desde ningún `action_import`;
  - qué haría falta: leerlo si se toca el agente.
- **El matiz de B2, los cursores de `key_pin_desk` y `api.private`:**
  - origen: fase 2, sección 8 (T3), «Para las tandas siguientes»;
  - efecto: una escritura del ORM dentro de la caja A fallaría en `_flush` y no con `ReadOnlySqlTransaction` (no se
    pierde nada y la herramienta rechaza antes el código que escribe); los cursores de `key_pin_desk.py` se abren como
    `SUPERUSER_ID` sin la marca de la caja A (no afectan al caso 24); R17 no consulta `api.private` (sin efecto);
  - por qué queda fuera: sin efecto en el sandbox.
- **Las cabeceras de `/mcp` (F1-6):**
  - origen: fase 2, sección 13 (T7), decisión 212;
  - efecto: el preflight lo contesta el core con un `Allow-Headers` fijo, sin `X-MCP-API-Key` ni `Mcp-Session-Id`: un
    cliente de navegador solo pasa con `Authorization`, y los `OPTIONS` del módulo no se ejecutan en la 17. El 403 de
    un origen ajeno lleva ese origen en la cabecera (inocuo);
  - qué haría falta: contestar el preflight en el módulo si algún cliente de navegador lo necesita.
- **Los errores que siguen llevando el texto de la excepción (T8):**
  - origen: fase 2, sección 14 (T8), decisiones 218 y 219;
  - efecto: el turno asíncrono guarda `str(exc)` en `chatboo.async.request.error`, que se ve en la burbuja «🛑 MCP
    engine error» y viaja en el evento `done` del SSE (el error del motor suele ser útil); `fx.error` en
    `check_health` lleva el nombre o la URL de la fuente y el error de `urllib` (no es exposición nueva: los internos
    ya leen `ai.fx.source`); `ai.log` se puede leer desde `base.group_user`, sin recorrer; en las 4 rutas de skills, la
    traza de un error oculto sale dos veces en el log;
  - por qué queda fuera: el 46 solo cubrió `chatboo.py` (decisión 219);
  - qué haría falta: una lectura propia del motor y de `ai.log`.
- **El testigo del lienzo sin `reset`:**
  - origen: fase 2, sección 11 (T5b), «Para las tandas siguientes»;
  - efecto: el testigo queda sin `reset` si algo falla entre la apertura y el `try` de `_process`
    (`chatboo_async_request.py`). Sin efecto: el hilo es uno por job y muere, y `page_refused_in_job` compara el job;
    igual que en la 14.
- **El botón de lienzo:**
  - origen: fase 2, sección 17 (lectura previa);
  - efecto: el botón de una tabla `data-ai-dataset` manda sus filas al proveedor de diseño tras un clic del usuario:
    una tabla escrita por el modelo cuesta una llamada al proveedor y da una página con esos datos;
  - por qué queda fuera: no escribe en Odoo ni sale de los permisos del usuario.
- **WARNING del fabricante en el registro de modelos:**
  - origen: fase 2, sección 10 (T5a); se repiten en cada `actualizar` (secciones 16 y 17);
  - efecto: dos campos con la misma etiqueta en `ai.log` («Client») y en `ai.trusted.action` («Model»), y «skip
    retired unlink» de `ai_skill_disk`. Solo avisos.
- **PNS-84, `key_pin_desk`:**
  - origen: fase 1, sección 5 (las dos notas para PNS-84, decisiones 84 y 92); PNS-84 en
    `14.0:docs/pendiente/informe_seguimiento_fabricante_pns_ai.md`;
  - efecto: el aviso `pns_key_pin` lleva el PIN, el correo y el login y queda en `bus_bus` hasta el autovacuum (solo
    se lee con `sudo` o con acceso a la BD); `key_pin_desk.js` guarda en el `sessionStorage` de la pestaña, en claro,
    las claves por correo, los PIN y un token, y la lista sobrevive al cierre de sesión en esa pestaña;
  - por qué queda fuera: ya es PNS-84 (Seges asume el riesgo en la 14); la comprobación va al staging (fase 1,
    sección 7, puntos 4 y 5).
  - resultado del staging (S-17, 10/12/2026; `staging_pns_ai_17.md`, ficha de S-17 y sección 6): **observado; R
    (PNS-84)**. ADM y después AIA2 en la misma pestaña, con 2 filas ficticias en el listado de claves.
    - Las filas quedan en claro en `sessionStorage` (`pns.key.pin.vault`, `key_pin_desk.js:47-55`).
    - «Cerrar sesión» solo envía el `stop` del desk.
    - Con AIA2, la pestaña sigue con las 2 filas, el chip «Esta pestaña tiene claves» y la mesa se abre sola.
    - «Vaciar» envía `stop`.
    - Se confirma el efecto descrito arriba; sigue como resto aceptado.
- **PNS-75, copiar como TSV (corregido el 11/12/2026):**
  - origen: fase 1, sección 5 (antecedentes de F1-10); PNS-75 en `14.0:docs/pendiente/informe_fabricante_pns_ai.md`;
  - efecto: ninguno en la copia de tablas: en R17 la copia TSV neutraliza las fórmulas (`clipCellText`,
    `pns_ai_chatboo/static/src/js/chatboo_export.js:2804-2814`), y PNS-75 queda corregido por el fabricante. Lo que
    no las neutraliza es el «copiar celda» (`chatboo_charts.js:3525`, `:3553-3554`), que copia un texto que puede
    elegir el modelo: es PNS-120 (F1-10, «copiar celda», arriba). Detalle en
    `docs/pendiente/informe_3996/estado_hallazgos_3996.md`, §8.2.
- **Huecos de prueba** (sin efecto conocido; lo que no tiene test automático):
  - fase 2, sección 9 (T4): los subtests de `mass_mailing_sms`, `crm_iap_mine` y `l10n_in_*` se saltan porque esos
    módulos no están en el laboratorio;
  - fase 2, sección 10 (T5a): el job del botón del lienzo con el 25, uid 1 sobre una sesión ajena y
    `note_page_waiting` con el 26;
  - fase 2, sección 11 (T5b): la apertura y el `reset` del testigo en `_process`, `_finalize` en un turno real y
    `swap_pictures` con un `data:` no válido.

## 3. Menores fuera del port

Regla de los menores (fase 1, sección 7; decisiones 85, 86, 88 y 111): solo se corrigen si el port toca el archivo.

- **F1-1, `'list'` en una acción de la 17:** fase 1, sección 5 (decisión 86). Efecto: ninguno, la acción abre igual.
  Fuera porque el port no toca `res_config_settings.py`. Haría falta el umbral 18, como `version_gates.py`.
- **F1-3, `@web/core/user` sin uso y comentario falso:** fase 1, sección 5. Efecto: ninguno conocido. Fuera porque el
  port no toca `pns_web_paths.js`. Haría falta quitar el módulo y corregir el comentario.
- **F1-4, `mcp_context_list.css` repetido:** fase 1, sección 5 (decisión 112); fase 2, decisión 115. Efecto: ninguno
  conocido. Fuera porque no se cambia el manifiesto. Haría falta quitar la repetición al subir la versión.
- **F1-5, el convertidor de `attrs` trabaja sobre texto:** fase 1, sección 5 (decisión 66). Efecto: hoy, 0 casos. Fuera
  porque el port no toca `ir_ui_view_patch.py`. Haría falta convertir sobre los atributos del XML.
- **`name_get()` directo en `record_label.py:35`:** fase 1, sección 5 (decisión 88); fase 2, decisión 231. Efecto: un
  `DeprecationWarning` por proceso. Fuera porque ni el 49 ni el 51 tocan el archivo. Haría falta `display_name` con
  `show_address`.
- **`unsubscribe` muerto de `chatboo_app.js`:** fase 1, sección 5 (decisión 85); fase 2, secciones 15 y 17 (decisión
  242). Efecto: ninguno, `ChatbooApp` se monta una vez. Fuera porque no es un cambio mínimo. Haría falta el patrón del
  47 (una suscripción por página).
- **X14, `t-att-href` sin filtro de esquema en los chips:** fase 1, sección 5 (decisión 101). Efecto: hoy solo llegan
  URL del servidor. Fuera porque F1-10 no lleva código y no toca los chips. Haría falta un filtro de esquema.
- **`localStorage` sin separar por usuario:** fase 1, sección 5 (observaciones de F1.5). Efecto: pasa al siguiente
  usuario del navegador. Fuera porque solo se tocó `chatboo_app.js`. Haría falta una clave por usuario.
- **`pns_ctx_stats` por `id`:** fase 2, sección 17 (lectura previa). Efecto: ninguno (con el 50 el saneador quita los
  `id`). Fuera porque no es de F1-9. Haría falta buscarlo entre los hijos de `body`.
- **`data-msg-index` del lienzo:** fase 2, sección 17 (lectura previa). Efecto: menor (`closest` puede dar con uno del
  modelo y pedir el lienzo con otra pregunta). Fuera porque no es de F1-9. Haría falta no aceptarlo del mensaje.
- **Avisos de owl-lsp en el IDE:** extensión `mvintg.owl-lsp`; análisis del 30/11/2026 (decisión 263). Efecto:
  ninguno en ejecución (reglas estáticas por nombre de función). Fuera porque no son errores:
  - OWL003 en `pns_ai_chatboo/static/src/js/chatboo_app.js` (`useBus` no está en la lista de hooks de la regla):
    heredado de R17 (import y llamada idénticos en `bfa6b49`). `useBus` existe en el core
    (`web/static/src/core/utils/hooks.js:80-90`) y se llama dentro de `setup()`. No se toca;
  - OWL005 en `pns_ai_mcp/static/src/js/safe_operation_action_buttons.js:49-50` (`onMounted` y `onWillUnmount`,
    parche 47): se deja (decisión 228). Válido en ejecución: `getCurrent()` dentro del `setup` parcheado; lo
    ejecutan los browser_js de `test_seges_safe_plan_views`.

Detalle:

- **X14:** `pns_ai_chatboo/static/src/xml/chatboo_app.xml:126`, `:174` y `:186`. El 48 ya filtra las URL de los chips
  sin adjunto en el servidor (`_seges_chip_url_ok`).
- **`localStorage`:** `chatboo_unread` (`chatboo_systray.js` y `chatboo_overlay.js`), `chatboo.tts.enabled`
  (`chatboo_tts.js`) y el diseño de los paneles (`chatboo_dashboard.js`). Sin datos de negocio. `chatboo_provider_id`
  ya va por usuario (el 50, decisión 242).

## 4. Rama `14.0` (solo anotado; la rama 14 no se toca)

- **E3:** los nombres del 15 y del 22 siguen abiertos en la 14; en la 17 los cierra el 41 (fase 2, sección 9;
  decisión 180).
- **F1-9 a F1-12 también están en 3.1.973** (fase 1, sección 5; decisiones 91 y 104): parchearlos en la 14 es una
  decisión aparte. Los parches 48 a 51 de la 17 son el punto de partida; no se ha comprobado si
  `ack_record_card.py` (el 51) existe en 3.1.973.

## 5. Recorrido de «Para las tandas siguientes» (fase 2, secciones 5 a 16)

| Sección | Punto | Estado |
|---|---|---|
| 5 (T0) | `assertRaises` sin tuplas; `test_seges_verification.py:78` | cerrado: nota de método, aplicada |
| 6 (T1) | lint con `%`, sin `rollback`, API de la 14, batería de 356, `docker run -i` | cerrado: notas de método |
| 7 (T2) | 154, `postcommit` y `_persist_cache_isolated` | abierto: bloque 2 |
| 7 (T2) | `_FlushingSavepoint` de `config_backup.py` | cerrado: compatible con la 153 |
| 8 (T3) | caja A con uid 1 | abierto: bloque 1 |
| 8 (T3) | el 39 en T4 (decisión 170) | cerrado en T4 (sección 9) |
| 8 (T3) | matiz de B2, cursores de `key_pin_desk`, `api.private` | abierto, sin efecto: bloque 2 |
| 9 (T4) | E3 en la 14 | bloque 4 |
| 9 (T4) | comprobación de la 185 | cerrado en T7 (sección 13), con test |
| 9 (T4) | subtests de módulos no instalados | abierto: bloque 2, huecos de prueba |
| 10 (T5a) | huecos de la 14 sin test | abierto: bloque 2, huecos de prueba |
| 10 (T5a) | m3, lectores de portal ya guardados | al staging (sección 10) |
| 10 (T5a) | la 185, en T7 | cerrado en T7 |
| 10 (T5a) | WARNING de `ai.log` | abierto: bloque 2 |
| 10 (T5a) | método de la huella del laboratorio | cerrado: nota de método |
| 11 (T5b) | huecos sin test; testigo sin `reset` | abierto: bloque 2 |
| 11 (T5b) | el aviso del 34 en español (L2) | al staging (sección 11) |
| 11 (T5b) | el 38 no se porta | cerrado (clasificación, sección 6) |
| 12 (T6) | tests `browser_js` sin Chrome | cerrado: el laboratorio tiene Chrome y no se omiten |
| 12 a 15 | 1 F en el laboratorio al final de T10 (decisión 202) | cerrado: son 2 F (errata de la sección 17) |
| 12 (T6) | la 185 en T7 | cerrado en T7 |
| 13 (T7) | observaciones de F1-6 (212) | abierto: bloque 2 |
| 13 (T7) | batería de `pns_ai_mcp` de 476 | cerrado: referencia (486 al final) |
| 14 (T8) | turno asíncrono, `fx.error`, `ai.log`, traza doble (219) | abierto: bloque 2 |
| 15 (T9) | `unsubscribe` muerto | abierto: bloque 3 (decisión 242) |
| 15 (T9) | tests `browser_js` sin Chrome | cerrado, como en la sección 12 |
| 16 (T10a) | T10b | cerrado: hecha (sección 17) |
| 16 (T10a) | el resto de la 236 (`ack_record_card.py`) | cerrado por el 51 (sección 17) |
| 16 (T10a) | la nota de 0.b | abierto: bloque 1 |

## 6. Índice para la fase 3: listas «Para el staging»

Solo las referencias; el contenido, en cada sitio.

- **Staging:** la lista única de comprobaciones, reunida de estas listas, y sus resultados, en
  `docs/pendiente/staging_pns_ai_17.md` (decisiones 254 a 263).
- **Fase 1:** sección 7, «Lista de comprobaciones del staging de la fase 3» (decisión 102), puntos 1 a 5 (F1-8, F1-9,
  F1-11 y PNS-84).
- **Fase 2** (decisión 150; cada lista dice qué módulos se actualizan):
  - sección 5 (T0): sin lista;
  - sección 6 (T1), sección 7 (T2), sección 8 (T3), sección 9 (T4), sección 10 (T5a), sección 11 (T5b), sección 12
    (T6), sección 13 (T7), sección 14 (T8), sección 15 (T9), sección 16 (T10a) y sección 17 (T10b): apartado «Para el
    staging»;
  - los casos con proveedor real (decisiones 122 y 194) están en esas listas.
- **Migración 14 → 17:** las vistas de los clientes que heredan de `pns_*` con `attrs`, en
  `docs/migracion/pendiente_17.0.md`.

## 7. Observaciones del staging clasificadas como R (añadido el 11/12/2026)

- **Origen:** `docs/pendiente/staging_pns_ai_17.md`, sección 7.1, letras k) a ac). Las clasificó como **R** la
  decisión del 11/12/2026 (sección 11 del staging, «Día 4: resultados»). Ninguna es una FALLA.
- **Formato:** efecto en una línea, la línea de la 7.1 y su destino en el inventario
  (`docs/pendiente/informe_3996/estado_hallazgos_3996.md`: PNS-n en su §4; «obs.», en su §5; «fuera», en su §6).
  Ninguna tiene parche: por qué queda fuera, en la propia 7.1. Lo que haría falta, en la ficha del inventario.

- **k) Ids del plan distintos de los de la búsqueda** (stg 1472): el servidor no cruza los ids de `safe_plan_request`
  con los de la búsqueda. PNS-115.
- **l) Clave MCP generada, en claro en `ai_api_key_wizard`** (stg 1477): hasta el autovacuum. Mitigación: no generar
  claves en la preproducción hasta revisarlo y borrar las filas. PNS-127.
- **m) El PIN del desk, sin canje** (stg 1485): nada llama a `_redeem_key_pin`. PNS-128.
- **n) Chatboo lee `ir.actions.client` sin permiso** (stg 1488): `AccessError` en silencio y, con la a), el
  `KeyNotFoundError` del menú. PNS-126.
- **o) El mensaje del parche 12, en inglés** (stg 1507): es de Seges (los parches no tocan `i18n`). Fuera (nota
  interna).
- **p) Un «>» de más en el código en línea** (stg 1512): obs.
- **q) La cabecera de Chatboo no sigue al proveedor que responde** (stg 1517): con PNS-132.
- **r) `skip_sync_fallback` no hace nada** (stg 1522): obs.
- **s) Elegir proveedor no quita el failover** (stg 1525): gasta la cuota del otro. Obs.
- **t) La cabecera visible de la página la escribe Design** (stg 1529): obs.
- **u) `page_edit` rehace la presentación** (stg 1539): obs., con t).
- **v) El enrutado por palabras clave no tiene en cuenta la negación** (stg 1548): obs.
- **w) «Close» del panel de compartir, en inglés** (stg 1557): obs.
- **x) Design inventa tarjetas y gráficos sobre datos no numéricos** (stg 1563): obs.
- **y) La tarjeta del plan, en inglés en Chatboo** (stg 1570): PNS-129.
- **z) El evento `endpoint` de `/mcp/sse` va en JSON** (stg 1579): los clientes SSE estándar no conectan. PNS-130.
- **aa) `SerializationFailure` en `ai_log` con peticiones MCP simultáneas** (stg 1586): obs.
- **ab) Turno con imagen sin rol `vision`: mensaje engañoso** (stg 1594): PNS-131.
- **ac) Proveedor fuera de la cadena por su tope, sin aviso** (stg 1604): PNS-132.
