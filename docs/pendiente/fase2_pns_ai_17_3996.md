# Fase 2 de `pns_ai` en la 17: port de los parches y correcciones de la fase 1

- **Fecha:** 24/11/2026 (tandas preparadas).
- **Rama y partida:** `17.0-pns-ai`, HEAD `3aac623` (igual a `origin/17.0-pns-ai`), sin cambios locales. Módulos:
  `pns_base` 17.0.1.2.92, `pns_ai_mcp` 17.0.3.1.996 y `pns_ai_chatboo` 17.0.2.1.597 (R17), sin ningún parche.
- **Qué es la fase 2** (`docs/pendiente/plan_pns_ai_17.md`, «Plan», punto 3): «portar y aplicar los parches en esta
  rama, con sus tests».
- **Este documento:** alcance (sección 1), método (sección 2), tandas (sección 3) y estado (sección 4). El registro de
  cada tanda se añade debajo, en una sección por tanda, al hacerla.
- **Documentos de partida:** clasificación `docs/pendiente/clasificacion_parches_pns_ai_17_3996.md` (924 líneas,
  `5cb17965…ad129fe`; secciones 3, 4, 7 y 11) y fase 1 `docs/pendiente/fase1_pns_ai_17_3996.md` (1210 líneas,
  `ab4f1877…be524c`; secciones 7 y 8). Precedente: el port a 3.1.973 de la 14 (`14.0:docs/pendiente/`,
  `plan_correccion_pns_ai_3973.md` y `parches_pns_ai.md`).
- **Decisiones de Sergio (24/11/2026):**
  - **114.** Rama: se sigue en `17.0-pns-ai`, sin rama nueva. A `17.0` se llega al final de la fase 3, con PR y merge
    commit (plan, L3-4).
  - **115.** Versión de los manifiestos: no se tocan `version`, `depends`, `external_dependencies` ni `i18n`, y no se
    añade `migrations/` (como en la 14). F1-4 queda fuera, como inventario (cierra la decisión 112).
  - **116.** Tanda T0 nueva, antes de T1, solo de tests y documentos, sin código. Lleva: la infraestructura de tests de
    Seges en los módulos (`seges_common.py`, `common.py` y el bloque de Seges en `tests/__init__.py`), los tests de no
    regresión de los parches retirados (10, 13, 14, 23, 30 y 31), E0′ y el anexo de PNS-26 (como en la 14), el
    registro de parches (decisión 119) y la regla de terceros en `CLAUDE.md` (decisión 121). Se espera todo en verde;
    si algo falla, es un hallazgo y se para. En T0 se mide la línea base de las baterías.
  - **117.** Tests del laboratorio: se copian a los módulos, no se mueven; `seges_pruebas_3996` no cambia en la fase 2.
    A los módulos va el test que prueba cada parche o corrección (el `[HYPOTHESIS]`, como test normal) y los `[CHECK]`
    que protegen lo que se toca. El detalle, en la fase 1 de cada tanda.
  - **118.** Commits: tres por tanda (`[FIX]` código, `[ADD]` tests, `[DOC]` registro), como en la 14. T0, solo
    `[ADD]` y `[DOC]`.
  - **119.** Registro de parches en la 17: `docs/pendiente/parches_pns_ai.md`, corto (índice con número, id, tanda,
    estado y commit; para el detalle, remite a `14.0:docs/pendiente/parches_pns_ai.md`). Se crea en T0. Los
    marcadores, como en la 14.
  - **120.** Numeración: las correcciones de la fase 1, incluidas las tres sin número (SSE sin escapar, creador en
    `session_file`, `str(e)`), reciben número de parche desde el 40 al portarse, uno por corrección y en el orden de
    las tandas, con su F1-n como id. La numeración es común con la 14. Si el id choca con el «F1» del 27, la fase 1 de
    la tanda propone cómo distinguirlo.
  - **121.** `CLAUDE.md` de la rama: la regla de terceros de la 14, adaptada a la 17, en T0. En la fase 1 de T0 se
    comprueba antes si ese `CLAUDE.md` lo genera la plantilla del kit (`configurar_repo.py`); si lo genera, se para.
  - **122.** Los casos que necesitan un proveedor real (L2 del 34; 6c y 6d′ del 29) van a la lista del staging
    (fase 3). Cómo quedan en los tests del módulo se decide en la fase 1 de T5b.
  - **123.** E3 (alias de los parches 15 y 22) se estudia en la fase 1 de T4, con intención de cerrarlo.
  - **124.** Consta en este documento, sin reescribir la clasificación, que el 26 y el 28 sí tienen tests en la 14
    (`TestSegesCanvasPictures` y `TestSegesSharedPage`, en `test_seges_chatboo_canvas.py`); solo el 20 no tiene test.
  - **125.** Ninguna línea del documento pasa de 120 caracteres, tampoco las de las tablas. En la tabla, «N archivos»
    o nombres cortos; la lista completa, debajo de la tabla (como la sección 8 de la fase 1).
  - **126.** `CLAUDE.md`: lo genera el kit (`configurar_repo.py`); se añade a mano la regla de terceros, como en `14.0`
    (`9288d5a`), opción (a). En este repo no se usa `configurar_repo.py --force`. La opción (c), un sitio en la
    plantilla del kit para reglas propias del repo, queda como pendiente del kit, aparte.
  - **127.** `seges_common.py` y `common.py`, enteros en T0.
  - **128.** Cabeceras de los tests: las líneas históricas de la 14 sin cambios, más una línea de la 17
    (`# Seges: adaptado a la 17 (fase 2, T0): …` en los que cambian), que dice que los documentos que citan las
    líneas históricas están en `14.0`.
  - **129.** Anexo de PNS-26: se adaptan `_bus_notices` (formato del bus de la 17, `{"type", "payload"}`) y el texto
    de los `skip`.
  - **130.** Sin neutralización en T0: el código del fabricante que prueban los tests es el de `14.0` y cada archivo
    tiene su control positivo.
  - **131.** Columna «Commit» de los retirados en el registro de parches: «—»; el hash del `[ADD]` de T0, en la
    sección 5.
  - **132.** Cada `assertRaises` espera una sola excepción, la que da R17, establecida leyendo R17 y el core (si es
    `AccessError`, `assertRaises(AccessError)`, que en la 17 vacía la caché antes). En T0, `AttributeError` en los
    tres casos en Python de `test_seges_e4p.py`.
  - **133.** El FAIL del anexo de PNS-26 en la primera ejecución es un error de adaptación, no un hallazgo
    (`res.partner.comment` es Html en la 17): la comprobación `applied` compara por subcadena con un valor único.
  - **134.** La línea de la 17 va en las cabeceras de los 13 archivos de tests, también en los copiados sin cambios
    de código.
  - **135.** Tras corregir los fallos de adaptación, se vuelve a ejecutar la batería de los tres módulos y se sigue
    con el laboratorio, el lint y la comprobación del entorno, con las mismas reglas.
  - **136.** Se silencian solo las trazas que los tests provocan a propósito, para que la línea base vuelva a
    «RESULTADO: OK»: `mute_logger('odoo.http')` en `_SegesE4pRpcBase._rpc` y `mute_logger('odoo.sql_db')` solo en
    el primer intento del anexo de PNS-26. Nada más amplio.
  - **137.** El `I001` de los dos `tests/__init__.py` se deja: ordenarlo movería líneas del fabricante.
  - **138.** `test_execute_retry_is_idempotent` comprueba él mismo la carrera:
    `assertEqual(codes, [errorcodes.SERIALIZATION_FAILURE], …)`, como `PRECONDITION` (el `mute_logger` de la 136 ya
    no la deja ver en el log).
  - **139.** El asunto del commit `d7c872c` se deja como está, sin amend ni push forzado (como el cuerpo de
    `67bb15b` en su día). Su asunto real es «[ADD] pns_ai: tests de Seges de no regresión en la 17 (T0) y la
    descripción vacía.», con texto pegado por error; el acordado era «[ADD] pns_ai: tests de Seges de no regresión
    en la 17 (T0)».
- **Decisiones de Sergio en T1 (24/11/2026):**
  - **140.** `test_paap_i7_cusp_roles_out_of_reach_of_an_ai_admin` (`test_system_action.py:543-547`): opción (b). El
    cambio va dentro del parche 12, con su marcador: `assertFalse(ok)` y
    `assertIn('Only a Settings administrator', err or '')`, en el `[FIX]`. En la 14 sigue la decisión del
    23/10/2026 (F por diseño); esto es solo para la 17.
  - **141.** Neutralizaciones: una por parche (N12, N32, N16, N17, N19, N33 y N40), con la batería de `pns_ai_mcp`,
    la copia previa en el scratchpad y el sha256 comprobado al restaurar. Con la 140, N12 deja también en F
    `test_paap_i7`.
  - **142.** F1-2: al módulo, solo el `[HYPOTHESIS]` (`test_seges_display_name.py`, etiqueta `seges_t1`). El parche
    40 repite la etiqueta en `_compute_display_name` y no llama a `name_get` (el del core lee `display_name`:
    recursión). El `name_get` del fabricante no se toca. Las líneas nuevas no pasan de 110 caracteres.
  - **143.** `onchange` del e4p: `fields_spec` como `{}` (formato de la 17) y el comentario corregido.
  - **144.** Errata del 19: su diff está en `8d1c9b2`, no en `ef05eaa`. Consta como nota en la sección 6; la sección
    3 no se reescribe.
  - **145.** Estado en el registro tras T1: «Validado en el laboratorio», con el hash del `[FIX]`.
  - **146.** Lint: I001 y C0415 en `ai_trusted_action.py` se aceptan como en la 14
    (`14.0:docs/pendiente/parches_pns_ai.md:3082`, parche 32, «Lint», 05/11/2026; recogidos en `:3177` y `:3763`).
  - **147.** `test_seges_change_journal.py:284`: savepoint propio (`sp = self.env.cr.savepoint()` antes y
    `sp.close(rollback=True)` en lugar de `self.env.cr.rollback()`), con comentario y cita.
  - **148.** Marcador del 40: id «F1-2», sin prefijo; en «Marcadores» del registro, una frase sobre `F1` (27 y 29) y
    `F1-n`.
  - **149.** Se autoriza `odoo-dev 17 actualizar pns_ai_mcp` en la BD del laboratorio (`lab_pns_ai_3996_17`), que
    queda con el código de T1.
  - **150.** El plan de prueba para el staging va en un apartado «Para el staging» de la sección 6. La fase 3 reunirá
    la lista de la fase 1 (su sección 7) y las de cada tanda; el documento de la fase 1 no se toca.
  - **151.** El 40 forma la etiqueta con f-string, porque el hook de lint del kit bloquea el `%` (UP031 y C0209) en
    las líneas nuevas; la etiqueta es la misma.
  - **152.** Las 2 líneas ERROR de N16 son efecto esperado de la neutralización (sin `check_identity`, el plan llega
    a ejecutarse); se anotan en la tabla de neutralizaciones.
- **Decisiones de Sergio en T2 (24/11/2026):**
  - **153.** Parche 21 con la semántica de `_FlushingSavepoint` del core: `cr.flush()` antes del `SAVEPOINT`;
    `env.flush_all()` dentro, tras `action_import()`; `cr.clear()` y `registry.clear_cache()` tras el `ROLLBACK`; sin
    volcado en el `except` ni `contextlib`. Sustituye al punto 3 de la sección 11 de la clasificación (su orientación
    para el port) y resuelve las dudas del `precommit` y del camino de excepción.
  - **154.** La falta de `_postprocess_access_rights` en `_inject_screen_arch` es una observación de R17, fuera de T2.
  - **155.** Lectura ORM en `test_providers_review_writes_nothing`, `[GUARD]`
    `test_caller_pending_write_survives_review` y neutralizaciones N21a, N21b y N21c, como excepción a la 141 por ser
    el riesgo alto.
  - **156.** `test_admin_gets_config_backup_screens`, en un caso aparte.
  - **157.** `odoo-dev 17 actualizar pns_base` en el laboratorio (`lab_pns_ai_3996_17`), como en la 149.
  - **158.** Nombres: archivo, clase y etiqueta de la 14 y nombres de los casos del laboratorio.
  - **159.** Las 3 líneas de 89 a 91 caracteres copiadas del laboratorio se quedan tal cual (el lint no las marca).
- **Decisiones de Sergio en T3 (160 a 167, 24/11/2026; 168 a 171, 26/11/2026):**
  - **160.** O1, con los enganches de la 14: `_read_attr` (enganches 1 y 4, el de `Field`) y `__getitem__` y `mapped`
    de `base` (enganches 2 y 3). La frase de la fila de riesgo de T3 de la sección 3 sobre «el enganche de
    `Field.__get__`» (líneas 297-299 de la versión `5b07f90f`) es una errata: el enganche está en `__getitem__`.
  - **161.** Se conserva `_seges_forget_secret_columns` en `utils/seges_box_a_cache.py`, porque B2 la llama; B no se
    porta y `controller_helpers.py` no se toca. «Sin la función B» de la sección 3 (líneas 220-221 de `5b07f90f`) es
    una errata: lo que no se porta es la llamada de B.
  - **162.** Caja A con uid 1 (caso 24): resto conocido, sin código. `sandbox_secret_read.py` no se toca y T3 queda en
    7 archivos de código.
  - **163.** Las 8 neutralizaciones (N24, N18a, N18g, N18m, N18f, N18acl, N18h y N18p), como excepción a la 141
    (igual que la 155), con la lista exacta de F previstas escrita antes de ejecutar cada una.
  - **164.** Los tests del laboratorio van a `test_seges_box_a_vias.py`, con las clases
    `TestSegesBoxACacheAtOpening`, `TestSegesBoxASecretReadInside` y `TestSegesBoxAComputedSecret` y etiqueta
    `seges_e2p`.
  - **165.** `[GUARD]` `test_b2_helper_keeps_caller_pending_write`, con la caja A real.
  - **166.** Se autoriza `odoo-dev 17 actualizar pns_ai_mcp` en el laboratorio (`lab_pns_ai_3996_17`), como la 149.
  - **167.** `test_wrapper_company_not_su` se mantiene, con un docstring que dice que en la 17 `company` y `companies`
    ya no llevan `su` (`odoo/api.py:631` y `:661`) y que el caso no mide el 24.
  - **168.** Sin test para la 162: los caminos de `/mcp` que rechazan a un usuario inactivo dependen de
    `odoo.http.request` y no se monta un `HttpCase`. Que `base.user_root` está inactivo se comprobó en el core
    (`odoo/addons/base/data/base_data.sql:134`).
  - **169.** Se aceptan las tres adaptaciones de tests a la 17: `_mark()` con `invalidate_all()`; `test_icp_str_id`
    con `MissingError`, que no mide el 18 (lo dice su docstring); y `test_o1_acl_cached_field_refused`, con el valor en
    la caché de la caja A.
  - **170.** El 39 entra en T4 con `git apply -C2` o a mano: el trozo 3 de `631b924` toma como contexto la línea con
    `%` del aviso del enganche 4, que en la 17 es un f-string.
  - **171.** Se aceptan los dos `pylint: disable` (`too-many-lines` y `too-many-positional-arguments`) de
    `test_seges_box_a_vias.py`, que salen de copiar el laboratorio en ese archivo.
- **Decisiones de Sergio en T4 (26/11/2026):**
  - **172.** E3 se cierra con el parche 41, genérico, en `sandbox_attr` y solo sobre modelos (recordsets y clases de
    modelo), con las comprobaciones a y b del paso 0 de la parte 1.
  - **173.** Es el parche 41 (id `E3`), en una fila nueva del registro; las correcciones pendientes de la fase 1 se
    numeran desde el 42.
  - **174.** Los campos con un nombre de la lista no se rechazan (`_fields`); lo prueba t24.
  - **175.** Tabla por modelo: las entradas de la 14, más `get_view` y `get_views` en `iap.account`, y `authenticate`
    y `check` en `res.users` (la cifra de las entradas de la 14 la corrige la 184).
  - **176.** `cancel_ewaybill`, fuera (grupo B: escribe y bloquea antes de llegar a `get`).
  - **177.** Se quitan los 6 nombres (`install_from_urls`, `execute_callback`, `autocomplete`, `enrich_company`,
    `read_by_vat` y `start_sync`), con la comprobación c del paso 0.
  - **178.** La exportación (`test_seges_chatboo_export.py`), con `compile_sandbox`.
  - **179.** Se autoriza `odoo-dev 17 actualizar pns_ai_mcp` en el laboratorio (`lab_pns_ai_3996_17`).
  - **180.** E3 en la 14: una nota en «Para las tandas siguientes»; la rama `14.0` no se toca.
  - **181.** La frase «después, el 39, limpio» de la fase 1 de T3 (sección 8, líneas 777-778 de la versión
    `391caec9`; citada como «:776») es una errata, como la 144 y la 160: sobre el HEAD de T3, el trozo 3 de `631b924`
    solo entra con `-C2`.
  - **182.** `authenticate` y `check` se sustituyen sin `autospec`: son `classmethod` heredados en la clase del
    registro y, con `autospec`, el sustituto fallaba con `TypeError` antes de anotar la llamada (N22 daba 33 F en vez
    de 37). La comprobación en la shell demuestra el hueco que cierra la entrada de `res.users`.
  - **183.** Se acepta el `pylint: disable-next=too-many-public-methods` de `TestSegesSandboxSideEffects` (como la 171).
  - **184.** Errata de la fase 1 de T4: la tabla del 39 tiene 10 nombres en 7 modelos, no «14 entradas». Corrige la
    cifra de la 175.
  - **185.** La puerta de credenciales (`RELAXAICODE_CREDENTIAL_MODELS`) no cubre todos los modelos de `pns_*` (por
    ejemplo, `ai.provider`); lo que se dijo en la fase 1 de T4 no era exacto. No afecta a T4: t22 solo usa modelos del
    core.
- **Decisiones de Sergio en T5a (26/11/2026):**
  - **186.** Se añade `test_unlink_foreign_session_touches_nothing`, sin `assertRaises` (`try`/`except` de una sola
    excepción, `AccessError`) y con un docstring que explica por qué.
  - **187.** El marcador interior del 11 y el comentario XML del 28 se parten en dos líneas.
  - **188.** `test_seges_chatboo_access.py` entero: los 14 casos de la 14, más el nuevo.
  - **189.** El docstring del archivo del canvas, sin cambios; lo aclara la línea de la 17 de la cabecera.
  - **190.** La comprobación de la 185 va en T7; en T5a no se toca `pns_ai_mcp`.
  - **191.** Se autoriza `odoo-dev 17 actualizar pns_ai_chatboo` en el laboratorio (`lab_pns_ai_3996_17`).
  - **192.** La búsqueda de secretos en los logs no aplica: el proveedor está sustituido y las contraseñas de los
    tests son el propio login.
- **Decisiones de Sergio en T5b (27/11/2026):**
  - **193.** El logger del 29, tal como en la 14 (`_logger.info('… %s …', reason)`). La regla «sin %» va por el
    operador de formateo (decisión 151), no por los argumentos del logger. El hook de lint aceptó la línea y
    `chatboo_canvas.py` queda idéntico al de `14.0` (blob `acd5525`).
  - **194.** Los casos con proveedor real (L2 del 34; 6c y 6d′ del 29), solo en «Para el staging» (decisión 122); sin
    tests con `skip`.
  - **195.** El comentario de las esperas de `TestSegesCanvasModelData` se sustituye por el de la 17, en los dos
    sitios.
  - **196.** Se acepta `# pylint: disable=too-many-lines` en `test_seges_chatboo_canvas.py` (como la 171).
  - **197.** Docstring del archivo del canvas: la viñeta del 34 y el párrafo de la 17 (completa la 189).
  - **198.** Control del punto 6: `TestSegesCanvasModelData` sin los dos `flush_all()`, con 3 F previstas.
  - **199.** Se aceptan el `I001` y el C901 que suben en líneas sin cambios (como la 137 y la 146).
  - **200.** Se autoriza `odoo-dev 17 actualizar pns_ai_chatboo` en el laboratorio (`lab_pns_ai_3996_17`).
  - **201.** En el comentario de `_fresh` (T5a), la cita `odoo/models.py:6746` pasa a `:6747` (el `def`; `:6746` es
    el decorador).
- **Decisiones de Sergio en T6 (28/11/2026):**
  - **202.** El laboratorio no se toca (decisión 117). Se espera 4 F de 56: `test_chat_after_odoo_keeps_odoo_chart`
    pasa a verde y `test_chat_before_odoo` cae en `[SETUP]` (sección 12). La tabla de la sección 3 (T6 → 3 F) y la
    clasificación (`:452-454`) se anotan como errata en la sección 12, sin reescribirlas.
  - **203.** N20 y N20b: N20b demuestra en ejecución que el caso 3 mide el trozo 2. N20b dio 1 F
    (`test_chat_engine_is_its_own_chart`, «got Chart.js 4.3.0, date adapter luxon»).
  - **204.** `chart.umd.min.js`, idéntico al de `14.0`: `git apply` de `ef05eaa` tal cual, con los marcadores de la 14
    (blob `fd2decf`). Es una excepción a los 88 caracteres, como la 159: archivo minificado del fabricante y el lint
    no revisa JS. Se comprueba con `git hash-object`, que da `fd2decf8680c67913eda21343a43801c2f133fe7`.
  - **205.** Etiqueta `seges_t6`, como `seges_t1` del 40.
  - **206.** Se añade `test_chat_engine_is_its_own_chart`.
  - **207.** Se autoriza `odoo-dev 17 actualizar pns_ai_chatboo` en el laboratorio (`lab_pns_ai_3996_17`).
- **Decisiones de Sergio en T7 (28/11/2026):**
  - **208.** Ids: el 42 es `F1-6`; el 43, «SSE», y el 44, «session_file», sin F1-n (decisión 74).
  - **209.** Parche 44, opción (b): el sistema pasa; un usuario no interno (`env.user._is_internal()`,
    `res_users.py:1174`) no pasa; el creador solo cuenta sin `res_id`; con `res_id` decide el registro. Condición:
    si la comprobación 0.c encontraba un flujo legítimo de un usuario no interno por `session_file`, se aplicaba la
    (a). La 0.c no encontró ninguno (sección 13), así que se aplicó la (b).
  - **210.** F1-6, opción (a): `headers.remove` en `_mcp_cors_origin`, con la comprobación 0.a.
  - **211.** La 185, en una fila de «Tests sin parche» del registro.
  - **212.** Las dos observaciones de F1-6 (el preflight del core con `Allow-Headers` fijo y el 403 con el origen
    ajeno en la cabecera), a «Para las tandas siguientes».
  - **213.** Se autoriza `odoo-dev 17 actualizar pns_ai_mcp` en el laboratorio (`lab_pns_ai_3996_17`).
  - **214.** El 43 reutiliza `self._mcp_sse_jsonrpc_error(bind_err, 404)`, con la comprobación 0.b.
  - **215.** Corrección del test `test_sse_unknown_agent_stays_in_message`: `resolve_mcp_agent_code` hace `.strip()`
    (`ai_agent_consumer.py:67`), así que se compara con `code.strip()`. Era un error de adaptación del test, no del
    parche (como la 133 y la 135); lo que mide el parche ya lo comprobaba en la primera ejecución.
  - **216.** Se aceptan las 4 líneas de 91 a 97 caracteres copiadas del laboratorio en los tests (como la 159); el
    lint no las marca.
- **Decisiones de Sergio en T8 (29/11/2026):**
  - **217.** F1-7, opción (a): sin cadena, `providers` vacío y `default_provider_id` `None`, como en 3.1.973. Con la
    comprobación 0.a, que confirmó que una cadena que no resuelve (proveedores archivados, sin cuota o sin capacidad
    de conversación) no vuelve a la regla 3 con `need='conversation'` (sección 14).
  - **218.** Log, opción (i): el ayudante `_seges_error_text` registra el error oculto con la traza; las líneas de log
    de cada ruta se quedan.
  - **219.** Alcance del 46, opción (a): solo `chatboo.py` (19 sitios). El turno asíncrono
    (`chatboo_async_request.py:531` y la burbuja «🛑 MCP engine error»), `fx.error` y `ai.log`, a «Para las tandas
    siguientes».
  - **220.** `RedirectWarning`: se muestra su `args[0]`.
  - **221.** Id del 46: «str(e)».
  - **222.** Se autoriza `odoo-dev 17 actualizar pns_ai_chatboo` en el laboratorio (`lab_pns_ai_3996_17`).
- **Decisiones de Sergio en T9 (29/11/2026):**
  - **223.** Test automático, opción (a): los 3 casos `browser_js` de la fase 1 de T9, con N47. En lo automatizable
    supera la decisión 82; el bus real, los dos usuarios, el formulario sucio y las pestañas siguen en el staging.
  - **224.** Diseño (b): una suscripción por página y un `Set` de vistas montadas, con las comprobaciones 0.b y 0.c.
  - **225.** Tipo del marcador: «compatibilidad».
  - **226.** Estado del registro: «Validado en el laboratorio», sin paréntesis, como el resto (y como el 20 en T6); lo
    del navegador real va en «Para el staging» de la sección 15.
  - **227.** Se autoriza `odoo-dev 17 actualizar pns_ai_mcp` en el laboratorio (`lab_pns_ai_3996_17`).
  - **228.** El aviso OWL005 de la extensión `mvintg.owl-lsp` del IDE en las dos líneas de `onMounted` y
    `onWillUnmount` se deja así: es una regla estática por nombre de función; en ejecución la llamada es válida
    (comprobación 0.c, `getCurrent()` en `owl.js`) y el lint del kit no la marca.
- **Decisiones de Sergio en T10a (29 y 30/11/2026):**
  - **229.** T10 se parte: T10a (servidor: F1-11 y F1-12) ahora; T10b (cliente: F1-9 y F1-10) después. Secciones 16 y
    17 de este documento.
  - **230.** Numeración por el orden de las tandas (decisión 120): 48 F1-11, 49 F1-12, 50 F1-9 y 51 F1-10 (si lleva
    código).
  - **231.** F1-12, opción (a): solo `safe_plan_describe.py`, con la comprobación antes de `placed_label`.
    `ack_record_card`, en el paso 0.d.
  - **232.** El menor de los chips sin adjunto, dentro del 48 (F1-11), con el paso 0.c.
  - **233.** En la tarjeta, `#id` tanto si el registro no existe como si no se puede leer.
  - **234.** Se autoriza `odoo-dev 17 actualizar pns_ai_chatboo,pns_ai_mcp` en el laboratorio (`lab_pns_ai_3996_17`).
  - **235.** D3, D6 y D8 (F1-10, los menores de `chatboo_app.js` y el destino de lo que queda fuera) se deciden al
    empezar T10b. En T10a no se toca ningún JS.
  - **236.** `ack_record_card.py:52` (`placed_label` con `sudo` sobre los Many2one del registro que el plan acaba de
    crear o copiar) es un resto de la misma causa que F1-12: puede enseñar el nombre y la dirección de un destino que
    el usuario no puede leer (en la 17, escribir un Many2one no exige leer el destino). No se amplía T10a (decisión
    231); se decide al cerrar la fase 2, con prioridad.
  - **237.** Corrección de `test_targets_unreadable_by_id` y `test_many2one_unreadable_no_address` (las líneas se
    unen antes de comprobar): error de adaptación del test, no del parche (como la 133, la 135 y la 215).
  - **238.** `_seges_readable_ids` va sin `except Exception`: el hook de lint lo rechazó (W0718), y
    `check_access_rights(..., raise_exception=False)` no lanza con los enteros que recibe.
  - **239.** En T10a, `chatboo_session.py` (código del parche 48) entró en el commit `[ADD]` `1d4956c` y no en el
    `[FIX]` `5c1ec57`, que solo lleva `safe_plan_describe.py` (parche 49), aunque su mensaje diga «parches 48 y 49».
    El árbol de HEAD es el correcto. Los commits no se rehacen (como la 139): el registro apunta, para cada parche, al
    commit que contiene su código.
- **Decisiones de Sergio en T10b (30/11/2026):**
  - **240.** D3: F1-10 va sin código. Es un resto aceptado, que va al archivo de restos de la 244 con el matiz de la
    tarjeta `form`. El 51 no se usa para F1-10.
  - **241.** F1-9, parche 50:
    - el saneador (`chatboo_formatters.js`) quita todos los atributos `id` (fuera `id` de `_ALLOWED_ATTRS`), con la
      comprobación 0.b;
    - `_segesDropLayer` quita `position` solo si vale `fixed` o `sticky` (`relative` y `absolute` se quedan),
      `z-index` y `pointer-events`; si el `style` queda vacío, se quita el atributo;
    - las búsquedas de tarjetas solo miran los hijos directos de `<body>`: `chatboo_app.js:1867`, `:1897`
      (`_dropSafePlanCard`) y `:1969`, `_heldCardIds` con `'body > [id^="pns_verif_"]'`, y `chatboo_choice_list.js:17`.
  - **242.** D6: dentro del 50, el `esc` de reserva (`:2338-2341`, que escapa también `"` y `'`) y
    `chatboo_provider_id` por usuario (`"chatboo_provider_id_" + session.uid`, borrando la clave antigua al leer). El
    `unsubscribe` muerto, fuera (al archivo de restos).
  - **243.** La 236 se corrige ahora: parche 51, id «ack_record_card», en `ack_record_card.py`: `placed_label` solo
    para los ids que el usuario puede leer (ayudante local con `env(su=False)`, como `_seges_readable_ids` del 49, sin
    importar de `controllers`); para los demás, `#id` (como la 233). La tarjeta de acuse debe seguir saliendo siempre
    (sin `value.display_name` de un registro no legible).
  - **244.** D8: `docs/pendiente/restos_pns_ai_17.md`, en la parte 2 de T10b.
  - **245.** El laboratorio termina en 2 F: `test_t2b_no_chat_controls` sigue en rojo (F1-10 aceptado) más el
    `[SETUP]` de la 202.
  - **246.** Se autoriza `odoo-dev 17 actualizar pns_ai_chatboo,pns_ai_mcp` en el laboratorio (`lab_pns_ai_3996_17`).
  - **247.** F1-9: Baja provisional (el overlay del chat tiene `z-index:1039` frente a 20000 de las tarjetas); lo
    confirma el staging.
  - **248.** Los dos menores del 50 (el `esc` de reserva y `chatboo_provider_id` por usuario) llevan el tipo
    «robustez» (como los chips del 48).
  - **249.** Corrección de `test_card_found_next_to_fake_id`: el transpilador de la 17 guarda `export default` en
    `Symbol.for("default")` (`odoo/tools/js_transpiler.py:197-205`). Error de adaptación del test, no del parche (como
    la 215 y la 237).
  - **250.** El T2b del módulo lleva un tercer caso, `[id]` genérico (`<p id>` y `<rect id>` de SVG), por la 241.
  - **251.** Se aceptan 8 líneas de 89 a 118 caracteres copiadas del laboratorio (T1 y T2a), como la 216; `_FRAME` se
    rellena con `str.replace`.
  - **252.** El test del 51 usa `res.partner.bank` con «Account Holder» como Many2one (el `display_name` de
    `res.partner` con padre ya lleva el nombre del padre) y oculta el titular con una regla global en el cursor del
    test.
  - **253.** Matiz del paso 0.a: si confirma un AI Administrator desde Autorizaciones (`action_confirm_and_execute`),
    la tarjeta de acuse muestra lo que puede leer él.

## 1. Alcance

- **Parches que se portan (21):** 11, 12, 15 a 22, 24 a 29, 32 a 34, 36 y 39. No se portan el 35, el 37 ni el 38 (no
  aplican; clasificación, secciones 6 y 11).
- **Adaptaciones ya decididas:** el 18 como O1 ampliado con B2 y sin B (decisión 29 de la clasificación); el 20, el 21
  y el 36, «cambiado» (clasificación, sección 11, puntos 2 a 4); las listas del 22 y del 39, las del punto 7 (con
  `res.users.check` y los llamadores de la localización india).
- **Correcciones de la fase 1** (su sección 8): caso 24 (con el 18), F1-2 (con el 33), F1-6 (con el SSE sin escapar
  y el creador en `session_file`), F1-7 (con el `str(e)` del Chatboo), F1-8 y F1-9 a F1-12 (juntas, decisión 113).
- **Menores** (decisión 111): solo si el port toca su archivo. F1-4 queda fuera (decisión 115).
- **No regresión:** los tests de la 14 de los parches retirados (10, 13, 14, 23, 30 y 31), E0′ y el anexo de PNS-26,
  en T0 (decisión 116).
- **Pendiente para el port, con su tanda:** las aperturas de cursor del punto 5 localizadas y no leídas (T1), la caja
  A con uid 1 (decisión 48, T3) y el alias de los parches 15 y 22 (E3, T4; decisión 123).
- **Fuera de esta fase:** el staging (fase 3 del plan) y su lista de comprobaciones a mano (fase 1, sección 7), a la
  que se suman los casos con proveedor real (decisión 122).

## 2. Método

- **Cada tanda, en dos fases:**
  - fase 1, solo lectura: lo que falta por leer de la tanda, la adaptación de cada parche a la 17 y los tests, con
    `git apply --check` de los diffs de la 14; se presenta a Sergio y se para;
  - fase 2, tras su aprobación: los cambios en la copia de trabajo, que monta el laboratorio `lab_pns_ai_3996`;
    `odoo-dev 17 actualizar`, baterías, neutralizaciones y lint desde el laboratorio; después, el registro en este
    documento y en `docs/pendiente/parches_pns_ai.md`. Los commits y el push los hace Sergio.
- **Código:** el diff de la 14 de cada parche (sección 3) con `git apply`; lo que no entra, a mano. En un mismo
  archivo, primero el parche y después la corrección (fase 1, sección 8). Cambio mínimo, sin dependencias nuevas.
- **Marcador** junto a cada cambio, como en la 14 (decisión 119):
  `# Seges: parche N (<id>, <tipo>). Ver docs/pendiente/parches_pns_ai.md`. Las correcciones de la fase 1 llevan su
  número desde el 40 y su F1-n como id (decisión 120).
- **Manifiestos:** no se tocan `version`, `depends`, `external_dependencies` ni `i18n`, y no se añade `migrations/`
  (decisión 115).
- **Tests:**
  - los de Seges, en el módulo del parche (`tests/test_seges_*.py`, con el bloque de Seges en `tests/__init__.py`),
    adaptados de los de la 14 (clasificación, sección 7) y de los de aceptación del laboratorio;
  - los del laboratorio se copian, no se mueven: el `[HYPOTHESIS]` de cada parche o corrección, como test normal, y
    los `[CHECK]` que protegen lo que se toca (decisión 117). `seges_pruebas_3996` no cambia: sus 56 tests miden el
    avance;
  - baterías desde el laboratorio: `odoo-dev 17 tests pns_base,pns_ai_mcp,pns_ai_chatboo` y
    `odoo-dev 17 tests seges_pruebas_3996`. Referencias:
    - tres módulos sin parches: `0 failed, 0 error(s) of 249 tests`, 3 omitidos por el entorno (log
      `tests-20261123-141538.log` del laboratorio, 23/11/2026; clasificación, sección 10). La línea base con los
      tests de T0 se mide en T0 (decisión 116);
    - `seges_pruebas_3996`: `17 failed, 0 error(s) of 56 tests` (fase 1, cabecera);
  - desde T1, `test_paap_i7_cusp_roles_out_of_reach_of_an_ai_admin` espera el rechazo del parche 12, con un cambio
    dentro del propio parche (decisión 140), y la batería sigue en verde; en la 14 queda en F por diseño;
  - cada parche se neutraliza una vez en el laboratorio: sus tests dan F y el SHA-256 vuelve a ser el mismo al
    restaurar (como en la 14);
  - lint: `python3 ~/.claude/hooks/odoo_lint.py --revisar <modulo>/`.
- **Commits por tanda** (decisión 118): `[FIX]` código, `[ADD]` tests y `[DOC]` registro; T0, solo `[ADD]` y `[DOC]`.
  Patrón de la 14 (`ef05eaa`, `bc699e7`, `4542d3a`), con la tanda entre paréntesis.

## 3. Tandas

| Tanda | Parches y correcciones | Archivos | `git apply --check` (3aac623) | Lab. tras ella |
|---|---|---|---|---|
| T0 | tests de no regresión, registro y `CLAUDE.md` | 13 de tests y 2 documentos | sin código | 17 F de 56 |
| T1 | 12, 32, 16, 17, 19, 33 y F1-2 | 10 (`pns_ai_mcp`) | limpio; el 17, +6 | 16 F |
| T2 | 21 y 36 | `operation_report_wizard.py` | falla (4 de 4): a mano | 9 F |
| T3 | 24, 18 (O1 ampliado, B2 y P-22) y caso 24 | 8 (2 nuevos) | limpio; el 18 se reescribe | 4 F |
| T4 | 15, 22 y 39 (listas del punto 7) | 2 | limpio tras T3 | 4 F |
| T5a | 11, 25, 26 y 28 | 4 | limpio; sesión, +4 y +120 | 4 F |
| T5b | 27, 29 y 34 | 3 | limpio en cadena; el 34, `-C1` | 4 F |
| T6 | 20 | 2 (JS) | un archivo falla: a mano | 3 F |
| T7 | F1-6, SSE sin escapar y creador en `session_file` | 2 | sin diff de la 14 | 2 F |
| T8 | F1-7 y `str(e)` del Chatboo | 2 | sin diff de la 14 | 2 F |
| T9 | F1-8 | 1 (JS) | sin diff de la 14 | 2 F |
| T10 | F1-9, F1-10, F1-11 y F1-12, con sus menores | 10 u 11 | sin diff de la 14 | 0 F |

- **Archivos de cada tanda** (R17):
  - **T0:** `pns_ai_mcp/tests/`: `__init__.py`, `seges_common.py`, `test_seges_rpc_access.py`,
    `test_seges_safe_operation.py`, `test_seges_e4p.py` (casos del 30 y del 31), `test_seges_facade_class.py`,
    `test_seges_format_guard.py`, `test_seges_sandbox_env.py` y `test_seges_verify_execute_40001.py`;
    `pns_ai_chatboo/tests/`: `__init__.py`, `common.py`, `test_seges_skill_env.py` y `test_seges_chatboo_smoke.py`;
    `docs/pendiente/parches_pns_ai.md` (nuevo) y `CLAUDE.md`.
  - **T1:** `pns_ai_mcp/`: `models/ai_system_action.py`, `utils/privilege_cusp.py`, `models/ai_trusted_action.py`,
    `models/safe_operation.py`, `models/ai_change_journal.py`, `controllers/safe_plan_execute.py`,
    `utils/fetch_url_safe.py`, `utils/mcp_client.py`, `models/ai_provider.py` (33 y F1-2) y
    `wizard/ai_provider_usage_wizard.py`.
  - **T2:** `pns_base/models/operation_report_wizard.py`.
  - **T3:** `pns_ai_mcp/`: `controllers/context_builder.py`, `models/__init__.py`, `models/seges_box_a_read.py` y
    `utils/seges_box_a_cache.py` (nuevos), `utils/sandbox_helpers.py`, `models/key_pin_desk.py`,
    `models/mcp_api_key_wizard.py` y `models/sandbox_secret_read.py` (caso 24). No toca `controller_helpers.py`.
  - **T4:** `pns_ai_mcp/controllers/validators_base.py` y `controllers/context_builder.py`.
  - **T5a:** `pns_ai_chatboo/`: `models/chatboo_session.py`, `models/chatboo_canvas.py`,
    `models/chatboo_canvas_page.py` y `security/security.xml`.
  - **T5b:** `pns_ai_chatboo/models/`: `chatboo_canvas.py`, `chatboo_session.py` y `chatboo_async_request.py`.
  - **T6:** `pns_ai_chatboo/static/src/js/`: `chatboo_heavy_libs.js` y `chart.umd.min.js`.
  - **T7:** `pns_ai_mcp/controllers/main.py` y `controllers/session_file.py`.
  - **T8:** `pns_ai_chatboo/controllers/chatboo.py` y, si la corrección va en el método,
    `pns_ai_mcp/models/ai_execution_engine.py`.
  - **T9:** `pns_ai_mcp/static/src/js/safe_operation_action_buttons.js`.
  - **T10:** `pns_ai_chatboo/static/src/js/`: `chatboo_formatters.js`, `chatboo_app.js`, `chatboo_choice_list.js`,
    `chatboo_svg_cards.js`, `chatboo_charts.js`, `chatboo_row_marks.js` y `chatboo_turn.js`;
    `pns_ai_chatboo/models/chatboo_session.py`, `pns_ai_mcp/utils/record_marks.py`,
    `pns_ai_mcp/controllers/safe_plan_describe.py` y, si el diseño toca `held`, `pns_ai_mcp/models/safe_operation.py`.
- **Diffs de la 14** (rama `14.0`):
  - T1: `ef05eaa` (cada archivo, de un solo parche);
  - T2: `ef05eaa` (21) y `51e422c` (36);
  - T3: `5ce3365` (24) y `f922f76` (18), sin los dos trozos de `controller_helpers.py` (B y el 37) ni la función B
    de `seges_box_a_cache.py` (`_seges_forget_secret_columns`);
  - T4: `8d1c9b2` (15 y 22, en un mismo trozo de `validators_base.py`) y `631b924` (39);
  - T5a: `8d1c9b2` (el 11, el 25 y el 26 en trozos distintos de `chatboo_session.py`);
  - T5b: `52660ab` (27), `34606ab` (29), `272ebb5` y `617b9b3` (34);
  - T6: `ef05eaa`.
- **`git apply --check -v` sobre `3aac623`** (por la entrada estándar, encadenando los diffs de un mismo archivo):
  - limpios sin desplazamiento: 12, 16, 19, 24, 28, 32, 33, `chart.umd.min.js` y `safe_plan_execute.py`;
  - con desplazamiento: el 17 en `ai_change_journal.py` (+6); el 11, el 25 y el 26 en `chatboo_session.py` (+4 y
    +120); el 27 (−1); el 29 en la sesión (−2 tras el 11, el 25 y el 26); el 18 en `context_builder.py` (0 tras el 24);
  - cadenas limpias: canvas 26 → 27 → 29 → 34, `validators_base.py` 15/22 → 39 y `context_builder.py` 24 → 18 → 39;
    fallan fuera de orden (el 29 y el 34 sin el 27; el 39 sin el 18);
  - el 34 en `chatboo_async_request.py` choca solo en el contexto del `import html` (que el propio `617b9b3` quita);
    con `-C1`, la cadena entra (+4, −4 y −51);
  - fallan por la 17: `chatboo_heavy_libs.js` (20) y `operation_report_wizard.py` (21 y 36).
- **Orden:** T0 deja la base de tests sin tocar código; T1 fija el método con lo que entra limpio; T2 y T3 son lo más
  delicado y van pronto; T4 va tras T3 por `context_builder.py`; T5a y T5b, antes de T10 (decisión 113); las
  correcciones F1-n, tras los parches.

### Detalle

- **T0 (decisión 116):**
  - Tests de la 14 que entran (`14.0`), en su módulo:
    - `pns_ai_mcp`: `seges_common.py` (`_StubController`); `test_seges_rpc_access.py` (`TestSegesRpcAccess`,
      `TestSegesInternalFlows` y `TestSegesSandboxDenylist`; parches 7 a 10, 13 y 14, más un control de sesión);
      `test_seges_safe_operation.py` (`TestSegesSafeOperationCreate`; 13); `test_seges_e4p.py`, solo lo del 30 y
      el 31 (sus casos de `TestSegesE4pRpc`, `TestSegesE4pLogRows` y `TestSegesE4pChatCompletion`; lo del 32 y el
      33 entra en T1); `test_seges_facade_class.py` (`TestSegesFacadeClass` y `TestSegesSkillFormat`; 23);
      `test_seges_format_guard.py` (`TestSegesFormatGuard`; 23, con `test_pns36_cr_dbname`, el test de PNS-36 sin
      parche que cubría el 23); `test_seges_sandbox_env.py` (`TestSegesSandboxEnv`; 23: el 18 solo se cita en su
      docstring); `test_seges_verify_execute_40001.py` (`TestSegesVerifyExecute40001`; anexo de PNS-26, con dos
      casos con `skip` en la 14);
    - `pns_ai_chatboo`: `common.py` (`SegesChatbooCase`); `test_seges_skill_env.py` (`TestSegesSkillEnv`; 23) y
      `test_seges_chatboo_smoke.py` (`TestSegesChatbooSmoke`; E0′).
  - Reparto comprobado caso a caso en `14.0` (24/11/2026), con el marcador de la cabecera y el docstring del archivo
    o de la clase y, en `test_seges_rpc_access.py`, el nombre del caso (modelo y método que prueba): ningún caso es de
    un parche que se porta. El plan de la 3973 (L150) cita `test_seges_rpc_access.py` en la fila del 15 porque se
    adaptó en la fase 2b, pero no tiene casos del 15.
  - Parches 7 a 9 (PNS-90, PNS-91 y PNS-85: caché de `fetch_url`, alta de dominios y caché de parámetros de skills,
    pasados a privados): retirados en 3.1.879 porque los cubrió el fabricante (cabecera de `test_seges_rpc_access.py`
    e índice de `14.0:docs/pendiente/parches_pns_ai.md`). La clasificación no los trata (su sección 5 solo recoge los
    retirados del índice de 3.1.973); en R17 siguen privados los nombres que prueba el archivo (`git grep`:
    `fetch_cache.py:71` y `:99`, `url_whitelist.py:241`, `ai_skill_param_cache.py:95` y `:129`, `ai_skill.py:351` y
    `:360`), y la fase 1 de T0 lo confirma.
  - Fase 1: comprobar si el `CLAUDE.md` de la rama lo genera la plantilla del kit (`configurar_repo.py`; decisión
    121, si lo genera se para); los cambios de API de la 17 en esos tests (`flush`, `invalidate_cache`, `name_get`,
    `fields_view_get`…) y que los nombres privados del fabricante sigan en R17; el contenido del registro (decisión
    119) y de la regla de terceros.
  - Laboratorio: 17 F de 56, sin cambios. Baterías: todo en verde (salvo los `skip`); un fallo es un hallazgo y se
    para. Se mide la línea base.
  - Commits: «[ADD] pns_ai: tests de Seges de no regresión en la 17 (T0)» y «[DOC] pns_ai 17: registro de parches,
    regla de terceros y tanda T0 (fase 2)».
- **T1:**
  - Fase 1: las 14 aperturas de cursor del punto 5 (6 en `safe_operation.py`), `check_identity` y `has_group` en el
    contenedor, y `_compute_display_name` (F1-2).
  - Tests de la 14: `test_seges_user_groups.py` (12 y 32), `test_seges_e4p.py` (`TestSegesE4pTrustedAction`,
    `TestSegesE4pUsage` y los casos del 33 de `TestSegesE4pRpc`), `test_seges_verification.py` (16),
    `test_seges_change_journal.py` (17) y `test_seges_fetch_redirect.py` (19). Del laboratorio, el de F1-2
    (`TestDisplayName17`).
  - Riesgo: bajo (el 12 cambia permisos; el 16 pide la contraseña).
  - Commit: «[FIX] pns_ai_mcp: parches 12, 32, 16, 17, 19 y 33 portados a 17.0.3.1.996 y F1-2 (T1)».
- **T2:**
  - Fase 1: `_invalidate_after_preview_rollback` (`:295`), el `SAVEPOINT` (`:315`) y su `ROLLBACK` (`:324`),
    `Cache.invalidate` e `invalidate_all` en el contenedor, el ormcache de `has_group` y `registry.clear_cache()`;
    `_inject_screen_arch` y `postprocess_and_fields` con `sudo`. Se confirma el módulo de los tests: el código está en
    `pns_base` y la clasificación lleva los tests a `pns_ai_mcp`.
  - Tests: `TestImportReview` y `TestReviewViews` del laboratorio (sus orígenes de la 14,
    `test_seges_import_preview.py` y `test_seges_review_views.py`); opcional, un caso de `config_backup_wizard` (36).
  - Riesgo: alto. Volcar solo dentro del savepoint desharía también lo pendiente del llamador: se vuelca antes del
    `SAVEPOINT` y otra vez dentro, y después se invalida sin volcar.
  - Commit: «[FIX] pns_base: parches 21 y 36 adaptados a la 17 (PNS-20, PNS-103) (T2)».
- **T3:**
  - Fase 1: `Field.__get__` con el valor en caché, el cálculo de los no guardados, `check_field_access_rights`,
    quién abre la caja A con uid 1 (decisión 48) y los campos de P-22 con el `display_name` de la 17.
  - Tests: los 9 del laboratorio (`TestBoxACacheAtOpening`, `TestBoxASecretReadInside` y `TestBoxAComputedSecret`,
    con `_CursorSpy` en `seges_common.py`); de la 14, `test_seges_identity_su.py` (24), `test_seges_box_a_vias.py` y
    `test_seges_sandbox_credentials.py` según la clasificación (sección 11, punto 1); caso nuevo con uid 1.
  - Riesgo: el mayor. B2 invalida con `Cache.invalidate`, que tira lo pendiente: solo en la caché de la caja A, nunca
    en la del llamador (un `[GUARD]` lo comprueba). El enganche de `Field.__get__` está en el camino caliente: sale
    enseguida fuera de la caja A.
  - Commit: «[FIX] pns_ai_mcp: parches 24 y 18 (O1 ampliado y B2, con P-22 y el caso 24) portados a la 17 (PNS-102,
    PNS-19) (T3)».
- **T4:**
  - Fase 1: E3, con intención de cerrarlo (decisión 123); los 3 llamadores de la localización india; `iap_jsonrpc`
    en modo test.
  - Tests de la 14: `test_seges_sandbox_side_effects.py` (adaptado, con los casos nuevos del punto 7) y
    `pns_ai_chatboo/tests/test_seges_chatboo_export.py` (15).
  - Riesgo: medio (bloquear de más por un nombre común; de ahí la tabla por modelo).
  - Commit: «[FIX] pns_ai_mcp: parches 15, 22 y 39 portados a 17.0.3.1.996 con las listas de la 17 (T4)».
- **T5a:**
  - Fase 1: lo nuevo de R17 en `chatboo_session.py`; la regla del 28 (`noupdate="0"`: el `-u` la aplica).
  - Tests de la 14: `test_seges_chatboo_access.py` (11) y, de `test_seges_chatboo_canvas.py`,
    `TestSegesPaintCanvas` (25), `TestSegesCanvasPictures` (26) y `TestSegesSharedPage` (28). La sección 7 de la
    clasificación dice que el 26 y el 28 no tienen test propio: sí lo tienen, y solo el 20 no lo tiene (decisión 124).
  - Riesgo: bajo.
  - Commit: «[FIX] pns_ai_chatboo: parches 11, 25, 26 y 28 portados a 17.0.2.1.597 (T5a)».
- **T5b:**
  - Fase 1: la CSP en la 17 (decisión 6 de la 14), el punto 6 del 29 (sus tests, en `HttpCase` y con `flush()`) y
    `_process` del 34. Cómo quedan en los tests los casos con proveedor real (decisión 122).
  - Tests de la 14: `TestSegesCanvasHeaders` (27), `TestSegesCanvasModelData` (29) y `TestSegesNoPageNotice` (34).
  - Casos con proveedor real (L2 del 34; 6c y 6d′ del 29): a la lista del staging (decisión 122).
  - Riesgo: medio.
  - Commit: «[FIX] pns_ai_chatboo: parches 27, 29 y 34 portados a 17.0.2.1.597 (T5b)».
- **T6:**
  - Fase 1: `bindEngines` (`chatboo_charts.js:40-47`) y la opción A de la 14 (Chart.js propio del chat).
  - Tests: los 2 de `TestChatbooChartCollision` del laboratorio, a `pns_ai_chatboo` (Chrome). Sin test en la 14.
  - Riesgo: medio (librería minificada).
  - Commit: «[FIX] pns_ai_chatboo: parche 20 adaptado a la 17 (PNS-70) (T6)».
- **T7:** tests: `TestRoutes17.test_mcp_single_allow_origin` y los `[CHECK]` de CORS que proteja (pueden cambiar con
  F1-6); nuevos para el SSE con un `agent_code` hostil y para el creador en `session_file`.
- **T8:** tests nuevos: `/chatboo/providers` con un agente sin cadena y los errores de las rutas sin `str(e)`.
- **T9:** sin test automático: la reproducción va al staging (fase 1, sección 7, punto 1).
- **T10:** fase 1: el diseño (`id`, `class` y `data-*` del contenido del asistente; `held`). Tests:
  `TestSanitizer17.test_t2b_no_chat_controls` y `TestMarks17.test_t3_marks_checked_on_save`, vigilando los
  `[CHECK]` T1 y T2a. Al terminar, el laboratorio da `0 failed … of 56`.

## 4. Estado

| Tanda | Estado |
|---|---|
| T0 | hecha (24/11/2026): 0 F y 0 E de 330 tests, 5 omitidos; laboratorio, 17 F de 56; `CLAUDE.md`, con la regla |
| T1 | hecha (24/11/2026): 0 F y 0 E de 378 tests, 5 omitidos; laboratorio, 16 F de 56 |
| T2 | hecha (24/11/2026): 0 F y 0 E de 390 tests, 5 omitidos; laboratorio, 9 F de 56 |
| T3 | hecha (25/11/2026): 0 F y 0 E de 460 tests, 5 omitidos; laboratorio, 4 F de 56 |
| T4 | hecha (26/11/2026): 0 F y 0 E de 490 tests, 19 omitidos; laboratorio, 4 F de 56; parche 41 (E3) nuevo |
| T5a | hecha (26/11/2026): 0 F y 0 E de 523 tests, 19 omitidos; laboratorio, 4 F de 56 |
| T5b | hecha (27/11/2026): 0 F y 0 E de 567 tests, 19 omitidos; laboratorio, 4 F de 56 |
| T6 | hecha (28/11/2026): 0 F y 0 E de 570 tests, 19 omitidos; laboratorio, 4 F de 56 (con el `[SETUP]` de T6) |
| T7 | hecha (28/11/2026): 0 F y 0 E de 584 tests, 19 omitidos; laboratorio, 3 F de 56; parches 42, 43 y 44 y la 185 |
| T8 | hecha (29/11/2026): 0 F y 0 E de 591 tests, 19 omitidos; laboratorio, 3 F de 56; parches 45 y 46 |
| T9 | hecha (29/11/2026): 0 F y 0 E de 594 tests, 19 omitidos; laboratorio, 3 F de 56; parche 47 |
| T10a | hecha (30/11/2026): 0 F y 0 E de 604 tests, 19 omitidos; laboratorio, 2 F de 56; parches 48 y 49 |
| T10b | hecha (30/11/2026): 0 F y 0 E de 613 tests, 19 omitidos; laboratorio, 2 F de 56; parches 50 y 51 |

- **Fase 2:** cerrada (30/11/2026); sigue la fase 3 (staging).

## 5. T0: tests de no regresión, registro y `CLAUDE.md`

- **Fecha:** 24/11/2026. Partida: HEAD `b093519` («[DOC] pns_ai 17: tandas del port (fase 2)»), sin cambios
  locales.
- **Fase 1** (solo lectura, 24/11/2026). Las citas del core son del contenedor del laboratorio
  (`/usr/lib/python3/dist-packages/odoo`, Odoo 17.0-20260908), no de `/opt/odoo-src/17.0`:
  - `CLAUDE.md`: lo genera el kit (`configurar_repo.py:299`, plantilla `plantilla-repo/CLAUDE.md.tpl`; entero y
    solo si no existe, salvo `--force`, `:144-149`), sin sitio para reglas propias del repo. Por la decisión 121,
    se paró ese punto; se resolvió con la decisión 126.
  - Código del fabricante que prueban los tests (22 archivos): igual en R17 que en `14.0` salvo los parches de
    Seges (15 a 18, 22, 37, 38 y 39) y `ai_log.py` (cambios de 3.1.996; la firma de `_create_log_entry`, que los
    tests simulan, es igual). Los nombres privados de los parches 7 a 10, 13, 14, 30 y 31 siguen en R17.
  - En la 17 no existen `BaseModel.flush()`, `invalidate_cache()`, `sql_db.flush_env` ni `Transaction.towrite`;
    `get_module_resource` es un alias obsoleto que avisa.
- **Archivos (13 de tests, nuevos salvo los dos `__init__.py`):**
  - `pns_ai_mcp/tests/`: `__init__.py` (bloque de Seges al final), `seges_common.py`, `test_seges_rpc_access.py`,
    `test_seges_safe_operation.py`, `test_seges_e4p.py` (sin `TestSegesE4pTrustedAction`, `TestSegesE4pUsage` ni
    los 3 casos del 33 de `TestSegesE4pRpc`, que entran en T1), `test_seges_facade_class.py`,
    `test_seges_format_guard.py`, `test_seges_sandbox_env.py` y `test_seges_verify_execute_40001.py`;
  - `pns_ai_chatboo/tests/`: `__init__.py`, `common.py`, `test_seges_skill_env.py` y `test_seges_chatboo_smoke.py`.
- **Cambios respecto a `14.0`** (los 13 llevan en la cabecera las líneas de la 14 sin cambios y la línea de la 17,
  decisiones 128 y 134):
  - copiados sin cambios de código: `seges_common.py`, `test_seges_safe_operation.py`,
    `test_seges_facade_class.py`, `test_seges_format_guard.py` y `test_seges_chatboo_smoke.py`;
  - `test_seges_rpc_access.py`: `self.env.flush_all()` en L127 y L155 (`odoo/api.py:735`);
    `invalidate_recordset()` en L374 (`odoo/models.py:6747`); el comentario de `result` cita `odoo/http.py:2253`
    (L145);
  - `test_seges_e4p.py`: solo los casos del 30 y del 31; sin los imports `api`, `convert_file`,
    `execute_safe_plan` ni `AccessError`; `flush_all()` (L80); `mute_logger('odoo.http')` en `_rpc` (L91,
    decisión 136); `assertRaises(AttributeError)` en L224, L233 y L276 (decisión 132: el modelo solo tiene `_log_*`,
    `models/ai_execution_engine.py:425-781`, y `_chat_completion`, `:872`; el `:38` es del envoltorio del driver;
    `odoo/models.py` no tiene `__getattr__`);
  - `test_seges_sandbox_env.py`: solo el docstring (L26-30: `env.all` es la `Transaction` del cursor,
    `odoo/api.py:532`; el fabricante la rechaza, `controllers/context_builder.py:169-173`);
  - `test_seges_verify_execute_40001.py`:
    - `cache.get_dirty_fields()` en lugar de `towrite` (L113, `odoo/api.py:1260`) y `flush_all()` (L144, L154 y
      L222);
    - `applied` por subcadena (L250, decisión 133; `res_partner.py:239`, Html en la 17 y Text en la 14);
    - `_bus_notices` con `{"type", "payload"}` (L297, decisión 129; `bus/models/bus.py:111-120`;
      `safe_operation.py:1753` y `:1768-1769`);
    - `cr.flush()` (L349, `odoo/service/model.py:155`, `odoo/sql_db.py:134`) y `env_p.reset()` (L369,
      `model.py:160-161`; `api.py:501` y `:886`);
    - `mute_logger('odoo.sql_db')` solo en el primer intento (L374, decisión 136);
    - `assertEqual(codes, [errorcodes.SERIALIZATION_FAILURE], …)` en `test_execute_retry_is_idempotent` (L434-437,
      decisión 138);
    - citas del core de la 17 y de R17 en el docstring y los comentarios, y el texto de los `skip` (L410 y L473);
  - `common.py`: `flush_all()` (L57) y el docstring (`odoo/tests/common.py:1934`);
  - `test_seges_skill_env.py`: `file_path` (L27, `odoo/tools/misc.py:158`; `odoo/modules/module.py:220-240`).
- **Primera ejecución** (log `tests-20261124-165129.log`): `1 failed, 3 error(s) of 330 tests`, cuatro fallos de
  adaptación, ninguno del fabricante:
  - 3 ERROR en `test_seges_e4p.py` (`test_foreign_user_leaves_no_row`, `test_external_user_leaves_no_row` y
    `test_direct_call_refused`): en la 17, `assertRaises` no admite una tupla de excepciones
    (`odoo/tests/common.py:445-456`, `TypeError: issubclass() arg 1 must be a class`). Corrección: la decisión 132;
  - 1 FAIL en `test_execute_retry_is_idempotent`, con el mensaje `PRECONDITION`: la comprobación `applied`
    comparaba `comment` por igualdad y en la 17 es Html. Corrección: la decisión 133. Con ella, el reintento
    idempotente sí se evaluó y pasa (primer intento con 40001; el plan no se vuelve a ejecutar).
- **Segunda ejecución** (log `tests-20261124-165725.log`): `0 failed, 0 error(s) of 330 tests`, pero el resumen de
  `analizar_log.py` daba «RESULTADO: FALLO» por 26 líneas `ERROR` que los tests provocan a propósito: 25
  `odoo.http` de los 4 casos RPC de `TestSegesE4pRpc` y 1 `odoo.sql_db: bad query` del 40001 del anexo. Se
  resolvió con la decisión 136, y la 138 hace que el caso compruebe la carrera que el log ya no enseña.
- **Baterías** (desde el laboratorio):
  - tres módulos (log `tests-20261124-171048.log`): `0 failed, 0 error(s) of 330 tests`, «RESULTADO: OK», sin
    líneas `ERROR`. Omitidos (5): `crm not installed`, los 2 de «typed parameter readers/setters arrive in Odoo
    20» y los 2 del anexo de PNS-26 (sin parche, decisión del 13/11/2026);
  - `seges_pruebas_3996` (log `tests-20261124-170030.log`): `17 failed, 0 error(s) of 56 tests`, los mismos 17
    casos que en `tests-20261124-131215.log`.
- **Por archivo:**

| Archivo | Casos | Verdes | `skip` |
|---|---|---|---|
| `test_seges_rpc_access.py` | 22 | 22 | 0 |
| `test_seges_safe_operation.py` | 4 | 4 | 0 |
| `test_seges_e4p.py` | 9 | 9 | 0 |
| `test_seges_facade_class.py` | 9 | 9 | 0 |
| `test_seges_format_guard.py` | 19 | 19 | 0 |
| `test_seges_sandbox_env.py` | 12 | 12 | 0 |
| `test_seges_verify_execute_40001.py` | 3 | 1 | 2 |
| `test_seges_skill_env.py` | 1 | 1 | 0 |
| `test_seges_chatboo_smoke.py` | 2 | 2 | 0 |
| **Total T0** | **81** | **79** | **2** |

- **Línea base para T1:** `0 failed, 0 error(s) of 330 tests`, 5 omitidos. Desde T1,
  `test_paap_i7_cusp_roles_out_of_reach_of_an_ai_admin` queda en F por diseño (parche 12).
- **Lint** (`python3 ~/.claude/hooks/odoo_lint.py --revisar <modulo>/`): 0 incidencias nuevas en `pns_ai_mcp/` y
  `pns_ai_chatboo/`. Preexistentes, del fabricante: en cada `tests/__init__.py`, `UP009` (L1, `# -*- coding:
  utf-8 -*-`) e `I001` (L6, bloque de imports sin ordenar, que abarca el bloque de Seges; se deja, decisión 137).
- **Entorno:** la BD del laboratorio no se toca (los tests usan una BD nueva que se borra). Comprobado antes y
  después: `odoo-dev 17 estado` igual (BD `lab_pns_ai_3996_17`, `CONF_HASH=c5c7138b608673bb`, mismo servidor
  web), `bd-lista` sin `test_…` y el mismo sha256 de los `.py` de `seges_pruebas_3996` (`b5e46c60…`).
- **Registro:** `docs/pendiente/parches_pns_ai.md` (nuevo, 92 líneas): índice de los parches 7 a 39, tests sin
  parche y hueco desde el 40.
- **`CLAUDE.md`:** la regla de terceros, a mano (12 líneas, tras «En módulos existentes…»; decisión 126).
- **Commits** (los hace Sergio):
  - `[ADD]`: `d7c872c`. Errata (decisión 139): su asunto real es «[ADD] pns_ai: tests de Seges de no regresión
    en la 17 (T0) y la descripción vacía.»; el acordado era «[ADD] pns_ai: tests de Seges de no regresión en la
    17 (T0)»;
  - `[DOC]`: el de este registro, «[DOC] pns_ai 17: registro de parches, regla de terceros y tanda T0 (fase 2)».
- **Para las tandas siguientes:** en la 17, `assertRaises` no admite tuplas (`odoo/tests/common.py:445-456`); en
  los tests de la 14 de T1 a T6 no hay más (solo estaban en las partes de T0 del e4p). En T1, vigilar
  `test_seges_verification.py:78` (`assertFalse` sobre `comment`, que es Html en la 17). No hay comparaciones de
  igualdad con campos que pasan de Text a Html.

## 6. T1: parches 12, 32, 16, 17, 19 y 33, y el 40 (F1-2)

- **Fecha:** 24/11/2026. Partida: HEAD `146df1b` («[DOC] pns_ai 17: registro de parches, regla de terceros y tanda
  T0 (fase 2)»), sin cambios locales.
- **Fase 1** (solo lectura, 24/11/2026). Las citas del core son del contenedor del laboratorio
  (`/usr/lib/python3/dist-packages/odoo`, Odoo 17.0-20260908); las marcadas «ref.», de `/opt/odoo-src/17.0`:
  - los 10 archivos de R17 de T1 son idénticos a la base 3.1.973 de la 14 (`33ca68c`), salvo
    `ai_change_journal.py:222-227` (el `AccessError` del snapshot pasa a `warning`; de ahí el +6 del 17). Los
    parches dan el mismo código que en la 14; lo que cambia es el core;
  - `check_identity` (`odoo/addons/base/models/res_users.py:139-176`), como en la 14: exige HTTP, recuerda la
    contraseña 10 minutos y, si no, devuelve el asistente `res.users.identitycheck`; `run_check` (`:2023-2031`)
    vuelve a llamar al método y la contraseña se valida con `_check_credentials` (`:2015-2021`);
  - `has_group`: `ormcache('self._uid', 'group_ext_id')` y SQL (`res_users.py:1088-1113`), con la caché vaciada al
    escribir grupos (`:748-758` y `:1511-1522`); el `many2many` se escribe al momento (`odoo/fields.py:4906`, ref.);
  - `AccessError` sigue heredando de `UserError` (`odoo/exceptions.py:18` y `:74`); `check_access_rights` y
    `check_access_rule`, en `odoo/models.py:4139` y `:4150`; el primer `onchange` llama a `default_get`
    (`odoo/addons/web/models/models.py:970-978`), así que el 33 cubre también esa vía; `requests` 2.25.1
    (`Response.is_redirect`; `Session.post` admite `allow_redirects`);
  - las 14 aperturas de cursor del punto 5 (clasificación, sección 11) se han leído: cada una abre su cursor con su
    `Environment` y su `Transaction`, y su `commit` solo vuelca esa transacción (`odoo/sql_db.py:134-138`,
    `:176-181` y `:479-488`). Ninguna vuelca ni invalida al llamador por su cuenta y ninguna exige nada en T1.
    Por `safe_operation.py:966` y `:1085` pasan el 12, el 32 y el 17 con las claves `ai_journal_*` que pone
    `execute_plan_now` (`:1470-1479`); `key_pin_desk.py:198` y `:222` vuelven a leerse en T3 (caso 24);
  - en la 17, `TransactionCase` hace cada test en un savepoint (`odoo/tests/common.py:904-906`): el
    `self.env.cr.rollback()` de `test_seges_change_journal.py:284` lo destruiría (decisión 147).
- **Errata (decisión 144):** el diff del 19 está en `8d1c9b2` (fase 2b de la 14), no en `ef05eaa` como dice la
  sección 3. Con `8d1c9b2` entra limpio.
- **Archivos:**
  - código (`[FIX]`, 11): `pns_ai_mcp/`: `controllers/safe_plan_execute.py`, `models/ai_change_journal.py`,
    `models/ai_provider.py`, `models/ai_system_action.py`, `models/ai_trusted_action.py`, `models/safe_operation.py`,
    `utils/fetch_url_safe.py`, `utils/mcp_client.py`, `utils/privilege_cusp.py`,
    `wizard/ai_provider_usage_wizard.py` y `tests/test_system_action.py` (decisión 140);
  - tests (`[ADD]`, 7): `pns_ai_mcp/tests/`: `__init__.py` (bloque de Seges de T1), `test_seges_e4p.py` y, nuevos,
    `test_seges_user_groups.py`, `test_seges_verification.py`, `test_seges_change_journal.py`,
    `test_seges_fetch_redirect.py` y `test_seges_display_name.py`.
- **Cambios respecto a `14.0` en el código** (`git apply -v`, en el orden 12, 32, 16, 17, 19 y 33; 31 marcadores):
  - 12, 32, 16, 19 y 33: el diff de la 14 tal cual (`ef05eaa`; el 19, de `8d1c9b2`), limpio;
  - 17: el diff de `ef05eaa`; en `ai_change_journal.py`, los tres trozos con un desplazamiento de +6;
  - 40 (F1-2), a mano en `ai_provider.py`: `_compute_display_name` con `@api.depends('title', 'name')`
    (`odoo/models.py:1660-1695`) antes del `name_get` del fabricante, que no se toca; repite la etiqueta y no
    llama a `name_get` (decisión 142), con f-string (decisión 151);
  - `test_system_action.py:547-550`: `test_paap_i7` espera el rechazo del 12, con su marcador (decisión 140).
- **Cambios respecto a `14.0` en los tests** (los 7 llevan en la cabecera las líneas de la 14 sin cambios y la línea
  de la 17, decisiones 128 y 134):
  - copiados sin cambios de código: `test_seges_user_groups.py` y `test_seges_fetch_redirect.py`;
  - `test_seges_verification.py`: `flush_all()` (`odoo/api.py:735`) e `invalidate_recordset()` ×4
    (`odoo/models.py:6747`); la L78 (`assertFalse` sobre `comment`, Html) no cambia: vacío es `False` y escrito
    sería `'<p>…</p>'`;
  - `test_seges_change_journal.py`: `invalidate_recordset()` ×7, `invalidate_model()` ×1 (`odoo/models.py:6732`) y
    `flush_all()` ×2; en `test_failed_plan_row_survives_rollback`, un savepoint propio en lugar de
    `cr.rollback()` (decisión 147; `odoo/sql_db.py:84-112` y `:153-162`);
  - `test_seges_e4p.py`: las partes del 32 y el 33 (`TestSegesE4pTrustedAction`, `TestSegesE4pUsage` y los 3 casos
    del 33 de `TestSegesE4pRpc`) con sus imports y constantes; `invalidate_recordset()` ×3 e `invalidate_model()`
    ×1; `_xmlid_to_res_id` ×2 (`odoo/addons/base/models/ir_model.py:2228`); `convert_file(self.env, …)`
    (`odoo/tools/convert.py:674`); `onchange` con `fields_spec` `{}` y el comentario de la 17 (decisión 143;
    `odoo/addons/web/models/models.py:933` y `:970-978`); el docstring de T0 actualizado;
  - `test_seges_display_name.py` (nuevo): el `[HYPOTHESIS]` de `TestDisplayName17` del laboratorio, como test
    normal (decisión 142);
  - `tests/__init__.py`: el bloque de Seges de T1, debajo del de T0.
- **`odoo-dev 17 actualizar pns_ai_mcp`** (decisión 149; log `actualizar-20261124-174412.log`): «RESULTADO: OK», 0
  bloqueantes. `trusted_actions_system.xml` se recarga sin error (el 32 no rompe el `-u`). 5 WARNING del
  fabricante, ya conocidos (`instalar-20261123-132159.log` y la línea base): etiquetas repetidas en `ai.log` y
  `ai.trusted.action`, y «skip retired unlink». El servidor web se reinicia.
- **Baterías** (desde el laboratorio):
  - tres módulos (log `tests-20261124-174508.log`): `0 failed, 0 error(s) of 378 tests`, «RESULTADO: OK», sin
    líneas `ERROR`. Omitidos (5), los de T0;
  - `seges_pruebas_3996` (log `tests-20261124-174709.log`): `16 failed, 0 error(s) of 56 tests`. Frente a
    `tests-20261124-170030.log`, solo deja de fallar `TestDisplayName17.test_provider_model_label_from_name_get`.
- **Por archivo:**

| Archivo | Parche | Casos de T1 | Verdes |
|---|---|---|---|
| `test_seges_user_groups.py` | 12 | 12 | 12 |
| `test_seges_e4p.py` (28 en el archivo) | 32 y 33 | 19 | 19 |
| `test_seges_verification.py` | 16 | 2 | 2 |
| `test_seges_change_journal.py` | 17 | 11 | 11 |
| `test_seges_fetch_redirect.py` | 19 | 3 | 3 |
| `test_seges_display_name.py` | 40 | 1 | 1 |
| `test_system_action.py` (`test_paap_i7`, del fabricante) | 12 | cambiado | 1 |
| **Total T1** | | **48 nuevos** | **48** |

- **Neutralizaciones** (decisión 141): una por parche, con la batería de `pns_ai_mcp` (356 tests), la copia previa
  en el scratchpad y el sha256 comprobado al restaurar. Todas dan las F esperadas y todas las restauraciones, el
  mismo sha256. Después, los 11 archivos del `[FIX]` tienen el sha256 del final del paso de código.

| N | Qué se revierte | Log | F |
|---|---|---|---|
| N12 | `settings_admin_error` devuelve `None` | `tests-20261124-174925.log` | 12, con `test_paap_i7` (detalle debajo) |
| N32 | `_check_settings_admin` sin efecto | `tests-20261124-175107.log` | 13: los 8 negativos, con subtests |
| N16 | `safe_operation.py` de HEAD | `tests-20261124-175246.log` | 2: los de `verification` (decisión 152) |
| N17 | diario y `safe_plan_execute.py` de HEAD | `tests-20261124-175421.log` | 4 |
| N19 | `fetch_url_safe.py` y `mcp_client.py` de HEAD | `tests-20261124-175555.log` | 2 |
| N33 | alias `month_usage` y el asistente de HEAD | `tests-20261124-175727.log` | 6 en 5 tests (detalle debajo) |
| N40 | sin `_compute_display_name` | `tests-20261124-175908.log` | 1 |

  - N16 (decisión 152): 2 líneas `ERROR` de `safe_operation` («MCP: Error executing plan …» y «execute_plan_now …
    failed: You are not allowed to …»). Sin `check_identity`, la llamada por RPC llega a ejecutar el plan, que
    falla; con el parche no aparecen.
  - Detalle de N12: `test_propose_rejected_without_settings`, `test_propose_rejected_with_access_rights`,
    `test_confirmed_add_group_rejected_without_settings`, `test_confirmed_remove_group_rejected_without_settings`,
    `test_registry_edit_does_not_lift_check`, `test_direct_methods_rejected_without_settings`,
    `test_context_identities_checked`, `test_view_actions_unchanged_for_ai_admin`,
    `test_crud_res_groups_refused_without_settings`, `test_plan_confirmed_for_ai_admin_refused`,
    `test_sudo_in_plan_context_refused` y `test_paap_i7_cusp_roles_out_of_reach_of_an_ai_admin`.
  - Detalle de N17: `test_ai_admin_write_refused`, `test_ai_admin_create_refused`,
    `test_plan_unlink_requires_unlink_right` y `test_rejected_plan_journals_failed_row`. N19:
    `test_custom_auth_header_dropped_on_other_host` y `test_mcp_client_redirect_refused`. N33:
    `test_month_usage_rpc_refused` (interno y portal), `test_usage_wizard_default_get_rpc_refused` y
    `test_usage_wizard_onchange_rpc_refused` (interno), `test_month_usage_public_name_gone` y
    `test_default_get_refused_for_internal`.
- **Línea base para T2:** `0 failed, 0 error(s) of 378 tests`, 5 omitidos, «RESULTADO: OK»; laboratorio,
  `16 failed, 0 error(s) of 56 tests`. La línea base para T1 de la sección 5 («queda en F por diseño») la sustituye
  la decisión 140.
- **Lint** (`python3 ~/.claude/hooks/odoo_lint.py --revisar pns_ai_mcp/`): 2 incidencias nuevas, las de la decisión
  146 en `ai_trusted_action.py` (I001 en la L24 y C0415 en la L94), aceptadas como en la 14
  (`14.0:docs/pendiente/parches_pns_ai.md:3082`); 0 en los tests nuevos; 552 preexistentes, del fabricante.
- **Entorno:** comprobado antes y después. `odoo-dev 17 estado` igual (BD `lab_pns_ai_3996_17`,
  `CONF_HASH=c5c7138b608673bb`), `bd-lista` sin `test_…` y el mismo sha256 de los `.py` de `seges_pruebas_3996`
  (`b5e46c60…`). La BD del laboratorio queda con el código de T1 (decisión 149).
- **Registro:** en `docs/pendiente/parches_pns_ai.md`, las filas 12, 16, 17, 19, 32 y 33, «Validado en el
  laboratorio» con `f70c3c0` (decisión 145; la del 12 cita la 140); la fila del 40 (F1-2) en las correcciones de
  la fase 1, y la frase de «Marcadores» sobre `F1` y `F1-n` (decisión 148).
- **Commits** (los hace Sergio): `[FIX]` `f70c3c0` («[FIX] pns_ai_mcp: parches 12, 32, 16, 17, 19 y 33 portados a
  17.0.3.1.996 y F1-2 (T1)»); `[ADD]` `dfcf7e0` («[ADD] pns_ai_mcp: tests de Seges de los parches 12, 32, 16, 17,
  19 y 33 y de F1-2 en la 17 (T1)»); `[DOC]`, el de este registro.
- **Para el staging** (decisión 150; se actualiza `pns_ai_mcp`):
  - 16: en Autorizaciones, Confirmar pide la contraseña (una vez cada 10 minutos). Antes, comprobar que los AI
    Administrators tienen contraseña local; los usuarios sin ella (OAuth o LDAP) no pasan `check_identity`
    (`_check_credentials`);
  - 12: un AI Administrator sin Ajustes no da ni quita grupos con un plan, tampoco con «Permisos de acceso»;
  - 32: un AI Administrator sin Ajustes no crea, cambia ni borra acciones de confianza;
  - 33: «This month» del proveedor, solo para el AI Administrator;
  - 19: un servidor MCP cuya URL redirige da el error «… answered with a redirect …»; revisar antes que las URLs
    MCP configuradas son las finales;
  - 17: revertir una fila del diario y vaciar la papelera siguen funcionando para el AI Administrator;
  - 40: el modelo del proveedor se muestra como «Título (slug)» en el formulario.
- **Para las tandas siguientes:**
  - el hook de lint del kit bloquea el formato con `%` (UP031 y C0209) en las líneas escritas a mano: usar f-string
    (decisión 151). Lo que entra con `git apply` no pasa por el hook;
  - en la 17, `TransactionCase` trabaja en un savepoint por test: nada de `cr.rollback()` ni `cr.commit()` sobre el
    cursor del test. En los tests de la 14 de T3 a T5b (`test_seges_identity_su.py`, `test_seges_box_a_vias.py`,
    `test_seges_sandbox_credentials.py`, `test_seges_sandbox_side_effects.py` y los tres del Chatboo) no hay
    ningún `rollback` del cursor del test;
  - siguen haciendo falta en los tests de la 14: `invalidate_cache` → `invalidate_recordset`/`invalidate_model`,
    `flush()` → `flush_all()`, `xmlid_to_res_id` → `_xmlid_to_res_id`, `convert_file(env, …)` y la firma de
    `onchange` de la 17;
  - la batería de `pns_ai_mcp` sola tiene 356 tests tras T1: es la referencia para las neutralizaciones de las
    tandas de `pns_ai_mcp`;
  - en el contenedor, `docker run --rm -i` (sin `-i`, el heredoc no llega) y Python fuera del directorio de
    `odoo` o con `-I` (si no, `import logging` carga `odoo/logging.py`).

## 7. T2: parches 21 y 36

- **Fecha:** 24/11/2026. Partida: HEAD `22f3d85` («[DOC] pns_ai 17: registro de la tanda T1 (parches 12, 32, 16,
  17, 19, 33 y 40) (fase 2)»), sin cambios locales.
- **Fase 1** (solo lectura, 24/11/2026). Las citas del core son del contenedor del laboratorio
  (`/usr/lib/python3/dist-packages/odoo`, Odoo 17.0-20260908); las de `pns_base`, de R17 (`operation_report_wizard.py`
  de `22f3d85`):
  - `git apply --check` falla en los 4 trozos, también uno a uno: el 21 en `:4` (R17 ya no importa `ast` ni
    `json`), `:288` (`invalidate_cache()` es `self.env.invalidate_all()`, `:295`) y `:308` (`pns_import_preview` es
    `form_view_ref`, `:317`); el 36 en `:367` (las dos funciones `_inject_*` son ahora `_inject_screen_arch`,
    `:329-342`, con `postprocess_and_fields`, y `fields_view_get` es `get_view`, `:354-365`);
  - 21 en R17: sin volcado antes del `SAVEPOINT` (`:315`); tras el `ROLLBACK TO SAVEPOINT` (`:324`),
    `invalidate_all()` vuelca lo que la importación dejó pendiente (`odoo/api.py:719-728` y `:735-739`) y queda;
    `Cache.invalidate()` sin argumentos solo vacía `_data`, no `_dirty` (`api.py:1306-1307`), e `invalidate_all` no
    toca `tocompute`; `Cursor.clear()` vacía la caché con `_dirty`, `tocompute` y el `precommit`
    (`odoo/sql_db.py:140-144`, `api.py:881-884` y `:1321-1325`);
  - el core: `Cursor.flush()` es `transaction.flush()` más `precommit.run()` (`sql_db.py:134-138`, `api.py:870-879`);
    `_FlushingSavepoint` hace `cr.flush()` al abrir y `cr.clear()` en el `rollback` (`sql_db.py:101-108`). `Cursor` y
    `TestCursor` no redefinen `flush` ni `clear` (`BaseCursor`, `:121`);
  - `has_group`: `_has_group` con `ormcache('self._uid', 'group_ext_id')` (`odoo/addons/base/models/res_users.py:1098`);
    el `ROLLBACK` no lo deshace. `registry.clear_cache()` vacía `default` y `templates.cached_values`
    (`odoo/modules/registry.py:50-55` y `:716-724`) y lo avisa a los demás workers al final de la petición
    (`:858-885`); `ormcache.clear` está obsoleto y vacía más (`odoo/tools/cache.py:111-114`). Es el mismo coste que
    escribir grupos (`res_users.py:758`);
  - 36: `ir.ui.view` solo lo lee `base.group_system` (`odoo/addons/base/security/ir.model.access.csv:34-35`); `env.ref`
    no comprueba permisos (`browse` y `exists`) y el `AccessError` sale en `src.arch` (`:333`). El core lee la vista en
    `sudo` (`odoo/addons/base/models/ir_ui_view.py:2534`), la procesa con `postprocess_and_fields` en `sudo` en
    `_get_view_cache` (`:2596-2632`) y después `get_view` aplica `check_access_rights('read')` y
    `_postprocess_access_rights` con el usuario (`:2635-2666`). `get_view` de R17 solo llama a `_inject_screen_arch`
    con las dos pantallas fijas (`:356`) y ya comprobó la lectura del asistente con el usuario (`:358`);
  - comprobaciones previas de la parte 1 (paso 0): `_invalidate_after_preview_rollback` solo se llama desde
    `action_preview` (`:322` y `:326`) y nadie la redefine; en los dos caminos, tras el `ROLLBACK` van el `RELEASE`, la
    invalidación y, después, `raise` (relanza) o `_apply_import_preview` (sus escrituras en el asistente,
    `_store_operation_result`, `:225`, van siempre después); `_preview_snapshot` (`:275-292`) solo lee y devuelve
    datos simples; en los `action_import` de los 17 asistentes y en lo de `pns_*` que importan solo aparecen el
    `with env.cr.savepoint()` de `pns_ai_mcp/utils/config_backup.py:676` y el cursor propio de
    `pns_ai_mcp/models/ai_agent.py:1405` (`openapi_spec_generate_wizard.py:242` y `progress_job.py` no heredan el
    mixin);
  - módulo de los tests: `pns_ai_mcp`. `pns_base` solo depende de `web` y `mail`, y los tests necesitan los asistentes
    de `pns_ai_mcp`, `ai.mcp.user`, `ai.provider` y `group_ai_admin`; como en la 14 y en la clasificación.
- **Archivos:**
  - código (`[FIX]`, 1): `pns_base/models/operation_report_wizard.py` (387 líneas, `2b5c71f7…a17a4`);
  - tests (`[ADD]`, 3): `pns_ai_mcp/tests/`: `__init__.py` (bloque de Seges de T2; 60 líneas, `e4ee77bb…6808`) y,
    nuevos, `test_seges_import_preview.py` (258, `62a9ae32…0074`) y `test_seges_review_views.py` (245,
    `1a5178a9…d788`).
- **Cambios respecto a `14.0` en el código** (a mano; 5 marcadores; líneas nuevas de 88 caracteres como máximo, sin
  `%`):
  - 21: la 14 volcaba antes y dentro del `SAVEPOINT` (también en el `except`, con `contextlib.suppress`) y, tras el
    `ROLLBACK`, hacía `cr.precommit.clear()`, `env.clear()` y `registry.clear_caches()`. En la 17, la decisión 153:
    `cr.flush()` antes del `SAVEPOINT` (`:323-327`), `env.flush_all()` tras `action_import()` (`:331-335`) y, en
    `_invalidate_after_preview_rollback` (`:294-303`), `cr.clear()` y `registry.clear_cache()`;
  - 36: `src = self.env.ref(xmlid).sudo()` en `_inject_screen_arch` (`:350-354`), que cubre las dos pantallas (en la
    14 eran dos `.sudo()`, uno por función).
- **Cambios respecto a `14.0` en los tests** (los dos llevan en la cabecera las líneas de la 14 sin cambios y la línea
  de la 17, decisiones 128 y 134; nombres, decisión 158):
  - `test_seges_import_preview.py` (`TestSegesImportPreview`, `seges_e2p`): los 4 casos de `TestImportReview` del
    laboratorio (los de la 14 adaptados a la 17: SQL con `ctid` y valor, y `has_group` visto durante la vista
    previa); la lectura ORM sin invalidar en `test_providers_review_writes_nothing` y el `[GUARD]`
    `test_caller_pending_write_survives_review` (decisión 155: el campo, en `get_dirty_fields()` y no en el SQL antes;
    en el SQL justo tras «Review», tras `flush_all()` y por el ORM). Sin `invalidate_cache`, `env['base'].flush()`
    ni `cr.rollback()`;
  - `test_seges_review_views.py` (`TestSegesReviewViews`, `seges_e2p`): los 6 casos de `TestReviewViews` del
    laboratorio (`get_view` con `form_view_ref` en lugar de `fields_view_get` con `pns_import_preview` y
    `pns_operation_result`; `invalidate_recordset()`) y `test_admin_gets_config_backup_screens` (decisión 156);
  - los docstrings citan las líneas del archivo final; 3 líneas copiadas del laboratorio miden de 89 a 91
    caracteres (decisión 159);
  - `tests/__init__.py`: el bloque de Seges de T2, debajo del de T1.
- **`odoo-dev 17 actualizar pns_base`** (decisión 157; log `actualizar-20261124-215349.log`): «RESULTADO: OK», 0
  bloqueantes y 0 `ERROR`. Arrastra a `pns_ai_mcp` y `pns_ai_chatboo`; los 5 WARNING del fabricante de T1. El
  servidor web se reinicia.
- **Baterías** (desde el laboratorio):
  - tres módulos (log `tests-20261124-215513.log`): `0 failed, 0 error(s) of 390 tests`, «RESULTADO: OK», sin
    líneas `ERROR`. Omitidos (5), los de T0;
  - `seges_pruebas_3996` (log `tests-20261124-215843.log`): `9 failed, 0 error(s) of 56 tests`. Frente a
    `tests-20261124-174709.log`, pasan a verde los 7 `[HYPOTHESIS]` de los puntos 3 y 4 de la clasificación y no
    hay rojos nuevos: `TestImportReview` (`test_users_review_writes_nothing`, `test_providers_review_writes_nothing`
    y `test_users_review_keeps_groups`) y `TestReviewViews` (`test_admin_gets_review_screen`,
    `test_admin_gets_result_screen`, `test_admin_users_review_and_result` y `test_admin_servers_review_and_result`).
- **Por archivo:**

| Archivo | Parche | Casos de T2 | Verdes |
|---|---|---|---|
| `test_seges_import_preview.py` | 21 | 5 | 5 |
| `test_seges_review_views.py` | 36 | 7 | 7 |
| **Total T2** | | **12 nuevos** | **12** |

- **Neutralizaciones** (decisiones 141 y 155): con la batería de `pns_ai_mcp` (368 tests), la copia previa en el
  scratchpad y el sha256 comprobado al restaurar; las F previstas, escritas antes de ejecutar cada una. Todas dan las
  F previstas y todas las restauraciones, el sha256 del archivo final (`2b5c71f7…a17a4`). Las líneas `ERROR` de cada
  log son solo las de sus F y la del resumen.

| N | Qué se quita | F previstas | F obtenidas | Log |
|---|---|---|---|---|
| N21 | los cambios del 21 (el 36 se queda) | 3 | 3 (detalle debajo) | `tests-20261124-220205.log` |
| N21a | el `cr.flush()` previo | 1 | 1: `test_caller_pending_write_survives_review` | `tests-20261124-220530.log` |
| N21b | el `cr.clear()` | 1 | 1: `test_providers_review_writes_nothing` (ORM) | `tests-20261124-220832.log` |
| N21c | el `registry.clear_cache()` | 1 | 1: `test_users_review_keeps_groups` | `tests-20261124-221155.log` |
| N36 | el `.sudo()` | 5 | 5 (detalle debajo) | `tests-20261124-221517.log` |

  - N21: `test_users_review_writes_nothing` (`ctid` y etiqueta cambiados), `test_providers_review_writes_nothing`
    (la lectura ORM da 0.42) y `test_users_review_keeps_groups` (`has_group` en `True`). N21a: justo tras «Review»,
    el SQL da `None` (lo del llamador se volcó dentro del savepoint y se perdió). N21b: la caché se queda con 0.42.
  - N36: `test_admin_gets_review_screen`, `test_admin_gets_result_screen`, `test_admin_users_review_and_result`,
    `test_admin_servers_review_and_result` y `test_admin_gets_config_backup_screens`; F, no E (el `AccessError` se
    recoge en la lista de problemas).
- **Línea base para T3:** tres módulos, `0 failed, 0 error(s) of 390 tests`, 5 omitidos, «RESULTADO: OK»
  (`tests-20261124-215513.log`); `seges_pruebas_3996`, `9 failed, 0 error(s) of 56 tests`
  (`tests-20261124-215843.log`). La batería de `pns_ai_mcp` sola tiene 368 tests.
- **Lint** (`python3 ~/.claude/hooks/odoo_lint.py --revisar <modulo>/`): 0 incidencias nuevas en `pns_base/`
  (`operation_report_wizard.py`, 24 preexistentes, del fabricante) y en `pns_ai_mcp/` (los dos tests nuevos, sin
  preexistentes; `tests/__init__.py`, las 2 preexistentes: `UP009` e `I001`, decisión 137).
- **Entorno:** comprobado antes y después. `odoo-dev 17 estado` igual (BD `lab_pns_ai_3996_17`,
  `CONF_HASH=c5c7138b608673bb`), `bd-lista` sin `test_…` y el mismo sha256 de los `.py` de `seges_pruebas_3996`
  (`b5e46c60…`). La BD del laboratorio queda con el código de T2 (decisión 157).
- **Registro:** en `docs/pendiente/parches_pns_ai.md`, las filas 21 y 36, «Validado en el laboratorio» con
  `b391159`.
- **Commits** (los hace Sergio): `[FIX]` `b391159` («[FIX] pns_base: parches 21 y 36 adaptados a la 17 (PNS-20,
  PNS-103) (T2)»); `[ADD]` `0e41cab` («[ADD] pns_ai_mcp: tests de Seges de los parches 21 y 36 en la 17 (T2)»);
  `[DOC]`, el de este registro.
- **Para el staging** (decisión 150; se actualiza `pns_base`):
  - 21: como AI Administrator, pulsar «Review» en los usuarios MCP (etiqueta y AI Writer) y en los proveedores
    (temperatura). Nada cambia, el usuario no gana el grupo (menús, sin volver a entrar) y «Apply» sí aplica. Una
    importación que falle en «Review» muestra el error y no deja nada escrito. En el log aparece un INFO «Caches
    invalidated… ['default']» en cada «Review»: es esperado;
  - 36: un AI Administrator sin Ajustes, con y sin «Permisos de acceso», abre las pantallas de revisión y de
    resultado en los dos asistentes, en la copia de configuración y en otro asistente cualquiera (por ejemplo, la
    importación de skills). Un usuario sin AI Administrator sigue rechazado.
- **Para las tandas siguientes:**
  - observación de R17 (decisión 154): `_inject_screen_arch` no aplica `_postprocess_access_rights` por usuario
    (el core lo hace en `get_view`, `ir_ui_view.py:2635-2666`). No lo amplía el `sudo` y hoy no tiene efecto: las
    pantallas no tienen `groups=` ni los campos del mixin, y solo quedarían sin marcar `create`, `edit` y `delete` del
    formulario;
  - el `postcommit` de la vista previa no se vacía, igual que en el core (`cr.clear()` no lo toca); como mucho, un
    aviso del bus sin efecto;
  - `pns_ai_mcp/models/ai_agent.py:1405`, `_persist_cache_isolated`: cursor propio con `commit`; solo localizado, y
    no se llega a él directamente desde ningún `action_import`;
  - el savepoint anidado de `pns_ai_mcp/utils/config_backup.py:676` (`_FlushingSavepoint`) es compatible con la 153:
    vuelca y limpia solo lo de la vista previa, porque lo del llamador ya está volcado.

## 8. T3: parches 24 y 18

- **Fecha:** 24 a 26/11/2026. Partida: HEAD `bf33e49` («[DOC] pns_ai 17: registro de la tanda T2 (parches 21 y 36)
  (fase 2)»), sin cambios locales.
- **Fase 1** (solo lectura, 24/11/2026). Las citas del core son del contenedor del laboratorio
  (`/usr/lib/python3/dist-packages/odoo`, Odoo 17.0-20260908); las de `pns_ai_mcp`, de R17:
  - R17 y 3.1.973 tienen el mismo blob en los 6 archivos que tocan los diffs (`context_builder.py`,
    `controller_helpers.py`, `models/__init__.py`, `key_pin_desk.py`, `mcp_api_key_wizard.py` y
    `sandbox_helpers.py`); `sandbox_secret_read.py` y `sandbox_secrets.py` solo cambian los textos de rechazo
    (`SECRET_DENIED_PREFIX`), con «holds a credential» igual;
  - `git apply --check` en orden, sobre una copia de HEAD: el 24 entra limpio; después, el 18 sin
    `controller_helpers.py`, limpio en sus 7 archivos; después, el 39, limpio. Los diffs del 24 y del 18 no llevan
    nada del 39;
  - 24: `env.user` es `self(su=True)['res.users']` (`odoo/api.py:628`); en la 17, `company` sin
    `allowed_company_ids` sale con `with_env(self)` y `companies` con `self['res.company']` (`:631` y `:661`), sin
    `su`. Hace falta por `user`; `test_wrapper_company_not_su` pasa también sin él (decisión 167);
  - 18: un valor en caché se devuelve sin comprobar (`odoo/fields.py:1152-1154`) y un calculado no guardado se
    calcula sin comprobar (`:1209-1231`); solo `_fetch_field` llama a `check_field_access_rights`
    (`odoo/models.py:3805-3809`). `__getitem__` con texto pasa por `_fields[key].__get__` (`:6681-6694`); `mapped`
    con ruta, por `Field.mapped` tramo a tramo (`:6141-6144`); `sorted` y `grouped` con texto, por `itemgetter`, y
    `filtered('x')`, por `mapped`. Existen `check_access_rights` (`:4139`), los métodos de `Field` del enganche 4
    (`get_description`, `fields.py:840`; `mapped`, `compute_value`, `read`, `recompute` y `convert_to_*`) y
    `Cache.invalidate(spec)` (`odoo/api.py:1292-1319`). `Cursor` no tiene `__slots__` (`cr.__dict__`);
  - B2: cada cursor tiene su `Transaction` (`odoo/api.py:518-520`); B2 solo toca la caché de la caja A;
  - P-22: `_compute_display_name` lee `record[self._rec_name]` (`odoo/models.py:1669-1672`), así que el token del
    desk pasa por el enganche 2 y la entrada `display_name` cubre el valor en caché. Los 4 campos existen en R17;
  - caso 24: no hay `def _has_field_access` ni `def _check_field_access` en `odoo/models.py`; protege el gancho de la
    14 (`sandbox_secret_read.py:116-126`), y el 18 lo cierra por diseño. Caja A con uid 1: `Environment.__new__` pone
    `su` con el uid 1 (`odoo/api.py:507-508`) y `open_readonly_env` usa `base_env.uid` (`controller_helpers.py:211`);
    `/mcp` rechaza a los usuarios inactivos (`main.py:482`, `:701` y `:856`) y `base.user_root` lo está
    (`base_data.sql:134`); Chatboo usa el uid de quien lanza el trabajo (`chatboo_job.py:186` y `:206`). Solo llega
    con uid 1 el código que ya corre como uid 1 (un cron, un shell, una acción de servidor o la restricción
    `_check_code_body_contract` de `ai_skill.py:468`, si escribe el uid 1; localizado). Los tests del fabricante
    `TestSkillBoxA` y `TestRelaxAICodeSandboxEscapesE2E` abren la caja A con `self.env`, el uid 1;
  - `assertRaisesRegex` no pasa por el `_assertRaises` de la 17, que vacía la caché con `AccessError`
    (`odoo/tests/common.py:446-456`);
  - módulo de los tests: `pns_ai_mcp` (`depends`: `web` y `pns_base`). `auth_totp` y `auth_signup` son
    `auto_install` y se cargan en la BD de tests; los casos que los usan hacen `skipTest` si falta el campo.
- **Comprobaciones previas de la parte 1** (paso 0):
  - `read` (`_read_format`, `odoo/models.py:3798`), `web_read` (por `read`), `_export_rows` (`:1063`) y
    `copy_data` (`:5512-5519`) leen con `record[name]`; `fetch` pasa por `check_field_access_rights` (`:3898`) y por
    el ACL del modelo (`:3846` y `:3859-3861`). Ninguna vía salta los enganches;
  - la caja A es READ ONLY (`controller_helpers.py:191`) y la herramienta rechaza antes el código que escribe
    (`tools_relaxaicode.py:171-172`); el matiz de B2 va en «Para las tandas siguientes»;
  - el `[GUARD]` de la 162 no se puede probar con los stubs (decisión 168);
  - el 18 es PNS-19 (registro).
- **Archivos:**
  - código (`[FIX]`, 7): `pns_ai_mcp/controllers/context_builder.py` (1046 líneas, `49faf4e4…721d5`);
    `models/__init__.py` (51, `ce741ee8…050d4`); `models/key_pin_desk.py` (289, `d3a64a5c…a13d9`);
    `models/mcp_api_key_wizard.py` (128, `7247e774…b82be`); `utils/sandbox_helpers.py` (109, `8e627dcf…0e776`) y,
    nuevos, `models/seges_box_a_read.py` (69, `bb2fe6cb…47bde`) y `utils/seges_box_a_cache.py` (71,
    `368a5a15…b5afc`);
  - tests (`[ADD]`, 5): `pns_ai_mcp/tests/`: `__init__.py` (bloque de Seges de T3; 65, `5e1c78b7…df9d0`),
    `seges_common.py` (con `_CursorSpy`; 139, `e20a6c5c…99621`) y, nuevos, `test_seges_identity_su.py` (104,
    `5b458d5c…eceed`), `test_seges_box_a_vias.py` (1374, `232d177a…f9a31`) y `test_seges_sandbox_credentials.py`
    (432, `af29034b…0bf5e`).
- **Cambios respecto a `14.0` en el código** (`git apply` de `5ce3365` y `f922f76` sin `controller_helpers.py`, y
  después a mano; 16 marcadores: 4 del 24 y 12 del 18, 3 de ellos de P-22; líneas nuevas de 88 caracteres como
  máximo, sin `%`):
  - 24: el docstring de `_identity_no_su` dice lo de la 17 (solo `env.user` lleva `su`); el código, igual;
  - 18: el aviso del enganche 4 se construye con un f-string (`_seges_field_callable_hint`), con el mismo texto; los
    docstrings de `seges_box_a_read.py`, `seges_box_a_cache.py` y `sandbox_helpers.py` dicen lo de la 17 (caché de la
    transacción, B2 solo en la caja A, enganches de `read`, `grouped`, `_compute_display_name` y `copy_data`);
  - sin B: no se toca `controller_helpers.py` y se conserva `_seges_forget_secret_columns`, que llama B2;
  - **erratas de la sección 3** (decisiones 160 y 161; como en la 144, la sección 3 no se reescribe): la fila de
    riesgo de T3 dice «el enganche de `Field.__get__`», y es `BaseModel.__getitem__`; y la lista de diffs de T3 dice
    «sin la función B de `seges_box_a_cache.py`», y lo que queda fuera es la llamada de B.
- **Cambios respecto a `14.0` en los tests** (cabeceras de la 14 sin cambios y la línea de la 17, decisiones 128 y
  134):
  - `test_seges_identity_su.py` (`TestSegesIdentityNoSu`, `seges_e2p`): los 5 casos; docstring de
    `test_wrapper_company_not_su` (decisión 167) y nota en `test_c2_no_access_field_via_user` (en la 17,
    `totp_secret` es calculado y lo rechaza O1);
  - `test_seges_box_a_vias.py`: 24 casos de `TestSegesBoxAVias` (sin los 12 de V1 a V4 que adaptó el laboratorio, ni
    `test_computed_secret_column_refused` ni los dos `test_b_*`); los 9 del laboratorio en
    `TestSegesBoxACacheAtOpening`, `TestSegesBoxASecretReadInside` y `TestSegesBoxAComputedSecret` (decisión 164,
    `skipTest` si falta el campo); y `test_b2_helper_keeps_caller_pending_write` (decisión 165: un helper real lee el
    token en `su` en la caja A; `[SETUP]`: B2 corre allí y lo olvida; `[GUARD]`: lo pendiente del llamador sigue y se
    escribe). `test_o1_acl_cached_field_refused` carga `user_id` en la caché de la caja A con un stub, porque en la
    17 la del test no es la de la caja A y, sin valor en caché, `fetch` ya comprueba el ACL (decisión 169). Dos
    `pylint: disable` (decisión 171);
  - `test_seges_sandbox_credentials.py`: 31 casos (sin `test_box_a_engine_cache_before_run`, que sustituye el
    laboratorio, ni `test_box_a_icp_cache_before_run`, que medía B); `_mark()` pone la marca y vacía la caché, como
    la caja A de la 17; `test_icp_str_id` espera `MissingError` (`odoo/fields.py:1186`) y no mide el 18 (decisión
    169);
  - `env['base'].flush()` → `env.flush_all()`, `invalidate_cache()` → `invalidate_all()` y la cita de la
    exportación, `odoo/models.py:1139`. Sin `cr.rollback()` ni `cr.commit()` sobre el cursor del test y sin
    `assertRaises` con tupla; los `rollback` y `commit` son de cursores propios;
  - `seges_common.py`: `_CursorSpy`, copiado de `seges_pruebas_3996` (`test_side_cursors.py`);
  - `tests/__init__.py`: el bloque de Seges de T3, debajo del de T2.
- **`odoo-dev 17 actualizar pns_ai_mcp`** (decisión 166; log `actualizar-20261124-230611.log`): «RESULTADO: OK», 0
  bloqueantes y 0 `ERROR`; los 5 WARNING del fabricante de T2. El servidor web se reinicia.
- **Baterías** (desde el laboratorio):
  - tres módulos (log `tests-20261125-015217.log`): `0 failed, 0 error(s) of 460 tests`, «RESULTADO: OK», sin
    líneas `ERROR`. Omitidos (5), los de T0; ningún `skipTest` nuevo. La duración que da el log (23 793 s) es de una
    suspensión del equipo (journal: hasta las 08:28 del 25/11/2026); ningún test pasa de 5,2 s. La espera de 295 s
    de `tests-20261124-231124.log` (`test_resolve_system_slash_is_blocked`, 23:14:13) es otra suspensión;
  - antes: `tests-20261124-230718.log`, 1 F y 1 E (las adaptaciones de `_mark()` y `test_icp_str_id`, decisión
    169); `tests-20261124-231124.log` y `tests-20261124-232619.log`, en verde. Tras el retoque del docstring de
    `test_icp_str_id`: `pns_ai_mcp`, `0 failed, 0 error(s) of 438 tests` (`tests-20261126-160956.log`);
  - `seges_pruebas_3996` (log `tests-20261124-232031.log`): `4 failed, 0 error(s) of 56 tests`. Pasan a verde los 5
    `[HYPOTHESIS]` del punto 1 de la clasificación: `TestBoxASecretReadInside` (`test_v1_auth_call_preview_then_token`,
    `test_v2_user_has_mcp_api_key_then_hash` y `test_synthetic_engine_sudo_read_before_code`) y
    `TestBoxAComputedSecret` (`test_core_totp_secret_without_cache` y `test_core_signup_token_without_cache`). Quedan
    `TestChatbooChartCollision.test_chat_after_odoo_keeps_odoo_chart`, `TestMarks17.test_t3_marks_checked_on_save`,
    `TestRoutes17.test_mcp_single_allow_origin` y `TestSanitizer17.test_t2b_no_chat_controls`. Sin rojos nuevos.
- **Por archivo:**

| Archivo | Parche | Casos de T3 | Verdes |
|---|---|---|---|
| `test_seges_identity_su.py` | 24 | 5 | 5 |
| `test_seges_box_a_vias.py` | 18 | 34 | 34 |
| `test_seges_sandbox_credentials.py` | 18 | 31 | 31 |
| **Total T3** | | **70 nuevos** | **70** |

- **Neutralizaciones** (decisión 163): con la batería de `pns_ai_mcp` (438 tests), la copia previa en el
  scratchpad y el sha256 comprobado al restaurar; las F previstas, escritas antes de ejecutar ninguna. Todas dan
  exactamente las F previstas, 0 E, y todas las restauraciones, el sha256 del archivo final. Las líneas `ERROR` de
  cada log son solo las de sus F y la del resumen. Odoo cuenta cada subtest fallido como una F.

| N | Qué se quita | F previstas | F obtenidas | Log |
|---|---|---|---|---|
| N24 | `_identity_no_su` da `getattr(env, name)` | 3 | 3 (detalle debajo) | `tests-20261124-233138.log` |
| N18a | enganche 1 (`_read_attr`) | 5 | 5 | `tests-20261124-233507.log` |
| N18g | enganche 2 (`__getitem__`) | 8 | 8 | `tests-20261124-233806.log` |
| N18m | enganche 3 (`mapped`) | 5 | 5 | `tests-20261124-234107.log` |
| N18f | enganche 4 (`Field`) | 3 (5 subtests) | 3 (5 F en el log) | `tests-20261125-013633.log` |
| N18acl | `check_access_rights` de O1 | 1 | 1 | `tests-20261125-014041.log` |
| N18h | B2 | 2 | 2 | `tests-20261125-014434.log` |
| N18p | las 3 entradas de P-22 | 1 (5 subtests) | 1 (5 F en el log) | `tests-20261125-014748.log` |

  - N24: `test_identity_helper_not_su` (subtest `user`), `test_wrapper_user_not_su` y
    `test_c2_no_access_field_via_user`. N18a: `test_decision2_v3_browse`, `test_decision2_v4_browse`,
    `test_o1_str_format_refused`, `test_o1_p22_credential_models_refused` (solo el subtest del desk: los otros 4 los
    rechaza el guardián al ir a la BD) y `test_c2_no_access_field_via_user`;
  - N18g: los 5 del laboratorio, `test_o1_itemgetter_refused`, `test_o1_sorted_refused` y
    `test_o1_acl_cached_field_refused`. `test_o1_export_data_refused` no da F en la 17: `_export_rows` hace `fetch()`
    (`odoo/models.py:1030`), que pasa por el guardián del fabricante; en la 14 sí lo daba;
  - N18m: `test_v1_mapped` a `test_v4_mapped` y `test_o1_filtered_refused`. N18f: `test_o1_field_mapped_refused`,
    `test_o1_field_compute_value_refused` y `test_o1_field_callable_refused` (`read`, `recompute` y
    `convert_to_read`). N18acl: `test_o1_acl_cached_field_refused`;
  - N18h: `test_helper_sudo_read_forgotten` y `test_b2_helper_keeps_caller_pending_write` (por el `[SETUP]`: B2 no
    corre). N18p: `test_o1_p22_credential_models_refused`, en sus 5 subtests.
- **Secretos en los logs:** 0 apariciones de `seges_3996_p18_…`, `seges-3b-…` ni de UUID4 (`database.secret`) en los
  13 logs de las baterías y las neutralizaciones.
- **Línea base para T4:** tres módulos, `0 failed, 0 error(s) of 460 tests`, 5 omitidos, «RESULTADO: OK»
  (`tests-20261125-015217.log`); `seges_pruebas_3996`, `4 failed, 0 error(s) of 56 tests`
  (`tests-20261124-232031.log`). La batería de `pns_ai_mcp` sola tiene 438 tests.
- **Lint** (`python3 ~/.claude/hooks/odoo_lint.py --revisar pns_ai_mcp/`): 0 incidencias nuevas. Preexistentes, del
  fabricante: `context_builder.py` 148, `models/__init__.py` 2, `key_pin_desk.py` 3, `mcp_api_key_wizard.py` 4 y
  `sandbox_helpers.py` 4; `tests/__init__.py`, las 2 de siempre (`UP009` e `I001`, decisión 137). Los archivos
  nuevos, sin ninguna.
- **Entorno:** comprobado antes y después. `odoo-dev 17 estado` igual (BD `lab_pns_ai_3996_17`,
  `CONF_HASH=c5c7138b608673bb`), `bd-lista` sin `test_…` y el mismo sha256 de los `.py` de `seges_pruebas_3996`
  (`b5e46c60…`). La BD del laboratorio queda con el código de T3 (decisión 166).
- **Registro:** en `docs/pendiente/parches_pns_ai.md`, las filas 18 y 24, «Validado en el laboratorio» con `3af8b5b`,
  y el caso 24 en «Correcciones de la fase 1», sin número.
- **Commits** (los hace Sergio): `[FIX]` `3af8b5b` («[FIX] pns_ai_mcp: parches 24 y 18 adaptados a la 17 (PNS-102,
  PNS-19) (T3)»); `[ADD]` `3c72f2c` («[ADD] pns_ai_mcp: tests de Seges de los parches 24 y 18 en la 17 (T3)»);
  `[DOC]`, el de este registro.
- **Para el staging** (decisión 150; se actualiza `pns_ai_mcp`):
  - turno normal de Chatboo con un usuario interno: «¿cuál es mi idioma y mi compañía?», listar contactos y una skill
    con helpers (B2), sin errores;
  - pedir desde el chat una credencial (el token de un servidor API, `totp`): se rechaza con «holds a credential»;
  - el asistente de claves MCP sigue mostrando la clave generada a quien la genera, y el flujo del PIN del desk
    funciona;
  - exportaciones nativa y portable de `ai.key.pin.ask` y `ai.api.key.wizard`: los campos de P-22 salen vacíos
    (efecto aceptado en la 14);
  - en el log, sin `ERROR` y sin una latencia de turno visiblemente peor (el enganche 2 está en el camino caliente).
- **Para las tandas siguientes:**
  - caja A con uid 1 (decisiones 162 y 168): resto conocido, también en la 14. La caja A corre en `su` y se apagan el
    guardián, O1, el ACL y las reglas; solo llega a ella el código que ya corre como uid 1;
  - el 39 en T4, con `-C2` o a mano (decisión 170);
  - el matiz de B2: una escritura del ORM dentro de la caja A deja su valor pendiente hasta el volcado y, si B2 lo
    invalidara, fallaría en `_flush` (`odoo/models.py:6425-6445`) y no con `ReadOnlySqlTransaction`. No se pierde
    nada de nadie, y la herramienta rechaza antes el código que escribe (`tools_relaxaicode.py:171-172`);
  - los cursores de `key_pin_desk.py:198` y `:222` se abren como `SUPERUSER_ID` y sin la marca de la caja A: no
    afectan al caso 24;
  - `api.private`: en el contenedor, `filtered` lo lleva, pero R17 no lo consulta (`git grep`: 0); no afecta al
    sandbox.

## 9. T4: parches 15, 22, 39 y 41

- **Fecha:** 26/11/2026. Partida: HEAD `9e34401` («[DOC] pns_ai 17: registro de la tanda T3 (parches 24 y 18)
  (fase 2)»), sin cambios locales.
- **Fase 1** (solo lectura, 26/11/2026). Las citas del core son del contenedor del laboratorio
  (`/usr/lib/python3/dist-packages/odoo`, Odoo 17.0-20260908); las de `pns_ai_mcp`, de R17:
  - R17 y 3.1.973 tienen el mismo contenido en `validators_base.py` y `context_builder.py` (`33ca68c` frente a
    `bfa6b49`); en HEAD, `validators_base.py` sigue igual a R17 (428 líneas) y `context_builder.py` lleva T3 (1046);
  - `git apply --check` en orden, sobre una copia de HEAD: `8d1c9b2` (15 y 22), limpio; `631b924` (39) sin él, falla
    en `validators_base.py:301` (la cadena); tras él, falla el trozo 3 en `context_builder.py:301`, porque su contexto
    es la línea con `%` que T3 cambió por `_seges_field_callable_hint`; con `-C2` entra («Hunk #3 tuvo éxito en 310
    (6 líneas compensadas)»). Las líneas nuevas del 39 ya no llevan `%` (decisión 170; errata de la 181);
  - 15: los 9 nombres siguen públicos en R17 (`mark_seen`, `chatboo_async_request.py:1484`, con cursor propio en
    `:1491`; `sandbox_helpers`, `chatboo_session.py:831`; los asistentes de skills y de OpenAPI);
  - 22: `get_services` envía por JSON-RPC los tokens de todas las cuentas, leídos con `sudo()`
    (`addons/iap/models/iap_account.py:95-112`), y lo llama `get_view` con `tree` (`:45-50`); `get_views` llama a
    `get_view` (`odoo/addons/base/models/ir_ui_view.py:2446`, `:2475`); `load_views` no existe. `authenticate` y
    `check` son `classmethod` con cursor propio (`res_users.py:905-930` y `:932-946`; cursores en `:884`, `:918` y
    `:941`);
  - 39: `iap.account.get` (`iap_account.py:124-171`) hace `flush_all()` del llamador antes de cada cursor propio
    (`:139`, `:155`) y, en modo test, crea la cuenta en el mismo cursor (`:145-147`); `iap_jsonrpc` lanza `AccessError`
    en modo test (`addons/iap/tools/iap_tools.py:117-118`). Por eso los tests sustituyen el método;
  - localización india: `l10n_in_edi_test` (`l10n_in_edi/models/res_config_settings.py:30` →
    `account_edi_format.py:686`) y `l10n_in_edi_ewaybill_test` (`l10n_in_edi_ewaybill/models/res_config_settings.py:17`
    → `account_edi_format.py:610`) llegan a `get` sin escribir antes (grupo A); `l10n_in_edi_buy_iap` (`:47`), por
    `get_credits_url`. `cancel_ewaybill` escribe antes (`l10n_in_ewaybill_stock/wizard/l10n_in_ewaybill_cancel.py:21`)
    y bloquea con `FOR UPDATE NOWAIT` (`l10n_in_ewaybill.py:424`, `:390`): grupo B, fuera (decisión 176);
  - E3: `sandbox_attr` llama a `_refuse_attr_name(name, dynamic=False)` (`context_builder.py:351`), que no aplica la
    lista global, y el AST solo marca llamadas (`validators_checks.py:481-485`); afecta a todos los nombres de la lista.
    En la 14, D-2 de E1 y D40d (`14.0:docs/pendiente/parches_pns_ai.md:5077-5080` y `:5214-5217`). En R17 no hay
    lecturas sin llamada de los 71 nombres (`git grep`); ningún campo de R17 se llama como ellos, y en el core sí,
    `send_email` o `send_mail`, en 4 asistentes de fuera del laboratorio (`mail_group`, `survey`, `website_slides` y
    `hr_recruitment`): de ahí la 174.
- **Paso 0 de la parte 1** (solo lectura; ninguna comprobación contradice el diseño):
  - a: los builtins de la caja A (`context_builder.py:686-718`) solo dan atributos por `getattr`, que es
    `guarded_getattr` (`:716`), y por `hasattr`, que solo da un booleano; no están `vars`, `dir`, `super`, `object`,
    `eval` ni `exec`. Los módulos (`validators_base.py:88-103`) pasan por la fachada (`context_builder.py:511-537`),
    con `attrgetter` y `methodcaller` guardados (`_operator` es el mismo objeto); en el contenedor, ningún nombre
    público de los módulos seguros es el `getattr` real, `vars`, `dir`, `object.__getattribute__`, `getattr_static`,
    `eval`, `exec`, `super` ni `object`. Los dunders están rechazados (`validators_base.py:116-134`); `str.format` con
    campos pasa por `sandbox_attr` (`context_builder.py:365-368`); `type(rec).mro()` da clases de `BaseModel`, que
    cubre el 41. Los dos `exec` compilan con `compile_sandbox` (`tools_relaxaicode.py:190` y `:223`;
    `skill_runtime.py:258`);
  - b: `_SegesBaseModel` (`context_builder.py:272-276`) solo vale `None` si falla el import, fuera de Odoo; el
    `[SETUP]` de t24 comprueba que es `odoo.models.BaseModel`;
  - c: `install_from_urls` y `execute_callback` no existen en el contenedor; los cuatro de `partner_autocomplete`
    devuelven `[]`, `{}`, `[]` y `pass` (`res_partner.py:73-84`, `res_partner_autocomplete_sync.py:17-18`);
  - d: cada test sustituye el método con efecto en la clase del registro (`mock.patch.object`), así que ni con el
    parche ni con una neutralización se ejecuta el real; como segunda capa, `smtplib.SMTP` y `SMTP_SSL`,
    `requests.get`, `requests.post`, `requests.Session.request` e `iap_tools.iap_jsonrpc`. Los argumentos respetan las
    firmas del contenedor (con `autospec`, una firma distinta daría `TypeError` antes de anotar la llamada).

| Test | Método sustituido |
|---|---|
| t3, t4 | `ir.mail_server.send_email`, `connect` |
| t5 | `ir.qweb.field.image.load_remote_url` |
| t6, t7 | `ir.actions.server.run`, `ir.cron.method_direct_trigger` |
| t8 | `mail.mail.process_email_queue` y `send` |
| t9 | `iap.account.get_credits`, `res.partner.autocomplete_by_name` |
| t10 | `ir.module.module.button_immediate_install_app` |
| t11, t12 | `iap.account.get` |
| t14, t15 | los 13 del grupo A, el suyo en cada subtest |
| t16 | `iap.account.get_services`, `get_view` y `get_views` |
| t17 | `base_import.import.execute_import` |
| t18 | los 5 de `partner_autocomplete` y `res.company.iap_enrich_auto` |
| t19 | `res.users.authenticate` y `check`, sin `autospec` (decisión 182) |
| t20 | `discuss.channel.rtc.session.action_disconnect` |
| t21, t22 | el método de cada alias |
| t1, t2, t13, t23, t24 | ninguno: no ejecutan métodos con efecto |

- **Archivos:**
  - código (`[FIX]`, 2): `pns_ai_mcp/controllers/validators_base.py` (513 líneas, `bc18ef33…35efb`) y
    `controllers/context_builder.py` (1097, `5fce7107…1a1a9`);
  - tests (`[ADD]`, 4): `pns_ai_mcp/tests/__init__.py` (bloque de T4; 68, `ceddc63a…b37d9`) y, nuevo,
    `test_seges_sandbox_side_effects.py` (405, `6dd34224…95289`); `pns_ai_chatboo/tests/__init__.py` (bloque de T4;
    14, `71ddbd80…d6d76`) y, nuevo, `test_seges_chatboo_export.py` (236, `ecb4e5fa…28f90`). `seges_common.py` no se
    toca.
- **Cambios respecto a `14.0` en el código** (6 marcadores nuevos en `validators_base.py` y 6 en `context_builder.py`,
  4 del 39 y 2 del 41; líneas nuevas de 85 caracteres como máximo, sin `%`):
  - `git apply` de `8d1c9b2` y `git apply -C2` de `631b924`, este antes de editar la lista del 22, porque su trozo de
    `validators_base.py` toma como contexto el final de ese bloque;
  - lista del 22 de la 17: salen 6 (`install_from_urls`, `execute_callback`, `autocomplete`, `enrich_company`,
    `read_by_vat` y `start_sync`; decisión 177) y entran 10, con un comentario: los cinco `autocomplete_by_*` y
    `enrich_by_*`, `iap_enrich_auto`, `get_services`, `execute_import`, `button_immediate_install_app` y
    `action_disconnect`;
  - lista del 39: los 3 de la localización india tras `action_submit` (`l10n_in_edi_buy_iap`, `l10n_in_edi_test` y
    `l10n_in_edi_ewaybill_test`);
  - tabla por modelo: las 10 entradas de la 14 (decisión 184) y, con marcador del 22, `get_view` y `get_views` en
    `iap.account`, y `authenticate` y `check` en `res.users` (decisión 175);
  - parche 41, nuevo: `_seges_check_side_effect_alias`, tras `_seges_check_model_method`, llamado en `sandbox_attr`:
    rechaza un nombre de la lista global leído de un recordset o de una clase de modelo, salvo si es un campo
    (decisiones 172 y 174).
- **Cambios respecto a `14.0` en los tests** (cabeceras de la 14 sin cambios y la línea de la 17, decisiones 128 y
  134):
  - `test_seges_sandbox_side_effects.py` (`TestSegesSandboxSideEffects`, `seges_e2p`): `_StubController` de
    `seges_common.py`; los 15 casos de la 14 (`E2P_NAMES` con 32 nombres; `test_box_a_iap_refused` con
    `autocomplete_by_name`; `test_box_a_module_from_urls_refused` con `button_immediate_install_app`; el indirecto y el
    alias del 39, con 13 casos: los 9 de la 14, `action_buy_credits` de `crm.iap.lead.mining.request` y los 3 de la
    India) y 9 nuevos: `iap_services`, `import_url`, `partner_autocomplete`, `login_check`, `rtc_disconnect`,
    `new_names_alias` (14 subtests), `alias_of_listed_names` (41, 6 subtests), `alias_controls_pass` y
    `test_alias_check_keeps_fields` (t24, con su `[SETUP]`). Segunda capa de sustituciones (paso 0 d); `authenticate`
    y `check` sin `autospec` (decisión 182); `pylint: disable-next=too-many-public-methods` (decisión 183);
    contraseña ficticia `seges-t4-pw-e3c1`;
  - `test_seges_chatboo_export.py` (`TestSegesChatbooExport`, 5 casos, y `TestSegesChatbooExportOwn`, 1;
    `seges_e1p`): `env['base'].flush()` → `env.flush_all()` (3) y `compile_sandbox` (decisión 178);
  - sin `cr.rollback()` ni `cr.commit()` sobre el cursor del test y sin `assertRaises` con tupla; los `rollback` son de
    la caja A y el `commit` de `_purge`, de un cursor propio;
  - `tests/__init__.py` de los dos módulos: el bloque de Seges de T4.
- **`odoo-dev 17 actualizar pns_ai_mcp`** (decisión 179; log `actualizar-20261126-164204.log`): «RESULTADO: OK», 0
  bloqueantes y 0 `ERROR`; los 5 WARNING del fabricante. El servidor web se reinicia.
- **Baterías** (desde el laboratorio):
  - tres módulos (log `tests-20261126-165651.log`): `0 failed, 0 error(s) of 490 tests`, «RESULTADO: OK».
    Omitidos (19): los 5 de T0 (`crm` no instalado, los 2 de «Odoo 20» y los 2 del anexo de PNS-26) y 14 subtests,
    7 en `test_box_a_iap_get_indirect_refused` y 7 en `test_box_a_iap_get_alias_refused`: en cada uno,
    `mailing.mailing.action_buy_sms_credits` y `mailing.sms.test.action_send_sms` (`mass_mailing_sms` no instalado),
    `crm.iap.lead.mining.request.action_submit` y `action_buy_credits` (`crm_iap_mine`) y los 3 de
    `res.config.settings` (`l10n_in_edi` y `l10n_in_edi_ewaybill`). `pns_ai_mcp` sola tiene 462 tests;
  - antes: `tests-20261126-164247.log`, 490 en verde, antes del retoque de `authenticate` y `check` (decisión 182);
  - `seges_pruebas_3996` (log `tests-20261126-164510.log`): `4 failed, 0 error(s) of 56 tests`, los mismos 4 de T3.
- **Por archivo:**

| Archivo | Parche | Casos de T4 | Verdes |
|---|---|---|---|
| `test_seges_sandbox_side_effects.py` | 22, 39 y 41 | 24 | 24 |
| `test_seges_chatboo_export.py` | 15 | 6 | 6 |
| **Total T4** | | **30 nuevos** | **30** |

- **Neutralizaciones** (decisión 141, sin excepciones): N15 con las baterías de `pns_ai_mcp` y `pns_ai_chatboo` (489
  tests) y las demás con la de `pns_ai_mcp` (462); copia previa en el scratchpad, F previstas escritas antes de
  ejecutar ninguna y sha256 comprobado al restaurar. Ronda final: todas dan exactamente las F previstas, 0 E, y todas
  las restauraciones, el sha256 del archivo final. Las líneas `ERROR` son solo las de sus F y la del resumen (decisión
  152). Odoo cuenta cada subtest fallido como una F.

| N | Qué se quita | F previstas | F obtenidas | Log |
|---|---|---|---|---|
| N15 | el bloque del 15 | 2 | 2 | `tests-20261126-165838.log` |
| N22 | el bloque del 22 (26 nombres) y sus 2 entradas de la tabla | 37 (13 tests) | 37 | `tests-20261126-170028.log` |
| N39 | el bloque del 39 (11 nombres) y sus 10 entradas de la tabla | 21 (4 tests) | 21 | `tests-20261126-170213.log` |
| N41 | la llamada en `sandbox_attr` | 16 (2 tests) | 16 | `tests-20261126-170400.log` |

  - N15: `test_names_in_denylist` y `test_ast_flags_literal_call` de la exportación;
  - N22: `test_names_in_denylist`, `test_ast_flags_literal_call`, `connect`, `load_remote_url`, `iap_refused`,
    `module_from_urls`, `import_url`, `rtc_disconnect` (1 cada uno), `iap_services` (3), `partner_autocomplete` (6),
    `login_check` (2), `new_names_alias` (14) y `alias_of_listed_names` (4: `connect`, `get_credits`, `message_route`
    y `connect` por la clase);
  - N39: `iap_get_refused`, `iap_get_dynamic_refused`, `iap_get_indirect_refused` (13: 6 instalados y 7 en el
    `assertIn`) e `iap_get_alias_refused` (6 instalados);
  - N41: `new_names_alias` (los 10 nombres solo globales; `get_view`, `get_views`, `authenticate` y `check` los sigue
    rechazando la tabla) y `alias_of_listed_names` (6);
  - primera ronda (logs `tests-20261126-164756.log`, `…165017.log`, `…165212.log` y `…165357.log`): N15 2, N39 21 y
    N41 16, como en la final; N22, 33 en vez de 37. Faltaban `login_check` (2) y los subtests `authenticate` y
    `check` de `new_names_alias`: con `autospec`, el sustituto fallaba con `TypeError` antes de anotar la llamada.
    En `odoo-dev 17 shell` (la tabla, cambiada solo en memoria; savepoint y `rollback`), sin `autospec`, la caja A
    llega a los dos métodos y devuelve «1»: es el hueco que cierra la entrada de `res.users` (decisión 182);
  - nada real ejecutado: el método se sustituye siempre y ninguna aserción de la segunda capa falla; 0 líneas
    «Unavailable during tests» y 0 de peticiones bloqueadas; los «Login successful» son de usuarios de test de otros
    casos (108 en la batería completa, como en T3) y no hay instalaciones.
- **Secretos en los logs:** 0 apariciones de `seges-t4-pw-e3c1` y de tokens de IAP (`account_token`, `services-token`)
  en los 11 logs de las baterías y las neutralizaciones.
- **Línea base para T5a:** tres módulos, `0 failed, 0 error(s) of 490 tests`, 19 omitidos, «RESULTADO: OK»
  (`tests-20261126-165651.log`); `seges_pruebas_3996`, `4 failed, 0 error(s) of 56 tests`
  (`tests-20261126-164510.log`). La batería de `pns_ai_mcp` sola tiene 462 tests.
- **Lint** (`python3 ~/.claude/hooks/odoo_lint.py --revisar`): 0 incidencias nuevas. Preexistentes: en `pns_ai_mcp/`,
  `context_builder.py` 148, `validators_base.py` 14 y `tests/__init__.py` 2; en `pns_ai_chatboo/`, `tests/__init__.py`
  2. El hook marcó `R0904 too-many-public-methods` (25 de 20) en `TestSegesSandboxSideEffects`: se desactiva solo en
  la clase con `pylint: disable-next` (decisión 183). Las 5 líneas de más de 88 caracteres de
  `test_seges_chatboo_export.py` son de la 14.
- **Entorno:** comprobado antes y después. `odoo-dev 17 estado` igual (BD `lab_pns_ai_3996_17`,
  `CONF_HASH=c5c7138b608673bb`), `bd-lista` sin `test_…` y el mismo sha256 de los `.py` de `seges_pruebas_3996`
  (`b5e46c60…`). La BD del laboratorio queda con el código de T4 (decisión 179).
- **Registro:** en `docs/pendiente/parches_pns_ai.md`, las filas 15, 22 y 39, «Validado en el laboratorio» con
  `e5b6600`; la fila nueva del 41 (E3), igual; y, en «Correcciones de la fase 1», la numeración desde el 42
  (decisión 173).
- **Commits** (los hace Sergio): `[FIX]` `e5b6600` («[FIX] pns_ai_mcp: parches 15, 22, 39 y 41 adaptados a la 17
  (PNS-07, PNS-100, PNS-107, E3) (T4)»); `[ADD]` `160a293` («[ADD] pns_ai_mcp, pns_ai_chatboo: tests de Seges de los
  parches 15, 22, 39 y 41 en la 17 (T4)»); `[DOC]`, el de este registro.
- **Erratas** (como la 144; las secciones anteriores no se reescriben):
  - decisión 181: la fase 1 de T3 (sección 8) dice «después, el 39, limpio»; sobre el HEAD de T3, el trozo 3 de
    `631b924` solo entra con `-C2`;
  - decisión 184: la fase 1 de T4 habló de «14 entradas» en la tabla del 39; son 10 nombres en 7 modelos.
- **Para el staging** (decisión 150; se actualiza `pns_ai_mcp`):
  - un turno normal de Chatboo y MCP (contactos, correo, la lista de cuentas IAP con `search`) y varias skills de
    fábrica, sin errores;
  - desde el chat: `env['res.partner'].autocomplete_by_name('x')` se rechaza como escritura;
    `f = env['ir.mail_server'].connect` se rechaza con «writes outside RelaxAICode's rollback»; y
    `env['iap.account'].get_view(view_type='tree')` se rechaza;
  - `iap_account` igual antes y después, y en el log, sin `ERROR`.
- **Para las tandas siguientes:**
  - E3 sigue abierto en la 14 (los nombres del 15 y del 22); la decisión, más adelante (decisión 180);
  - decisión 185: modelos de `pns_*` con columnas de credencial que no están en la puerta de credenciales (por
    nombre, con el criterio de `utils/sandbox_secrets.py`; localizado):
    - `ai.provider.api_key` (`models/ai_provider.py:207`): lo cubren tests de T3 en la caja A
      (`test_seges_sandbox_credentials.py`, `test_read_group`, `:153-155`; `test_read_group_alias_provider`, `:213`;
      `test_provider_read_no_fields`, `:305-310`);
    - `ai.api.server.auth_token` (`models/external_server.py:194`): el modelo lo cierra la puerta del catálogo
      (`validators_base.py:149`; `test_gate_env_getitem`, `test_seges_sandbox_credentials.py:128-131`), y V1 de
      `test_seges_box_a_vias.py` (`:338`) prueba la columna;
    - **comprobación pendiente**, sin test en la caja A: `ai.api.server.key.token` (`models/api_server_key.py:52`) y
      `ai.safe.operation.confirm_token_hash` (`models/safe_operation.py:221`, con `groups='base.group_system'`); son
      `Char` con «token» en el nombre, así que el guardián de columnas los trata como secretos
      (`utils/sandbox_secrets.py`, `field_is_secret`), pero no se ha probado en ejecución. `confirm_token_at`
      (`:227`) es un `Datetime`: no es una credencial y el guardián no lo trata como secreto;
  - los subtests de `mass_mailing_sms`, `crm_iap_mine` y `l10n_in_*` se saltan en el laboratorio porque esos módulos
    no están instalados: no se han probado en ejecución.

## 10. T5a: parches 11, 25, 26 y 28

- **Fecha:** 26/11/2026 (fase 1 y parte 1 de la fase 2); registro, 27/11/2026. Partida: HEAD `3a80278` («[DOC] pns_ai
  17: registro de la tanda T4 (parches 15, 22, 39 y 41) (fase 2)»), sin cambios locales.
- **Fase 1** (solo lectura, 26/11/2026). Las citas del core son del contenedor del laboratorio
  (`/usr/lib/python3/dist-packages/odoo`, Odoo 17.0-20260908); las de `pns_ai_chatboo`, de R17:
  - `chatboo_canvas.py`, `chatboo_canvas_page.py` y `security.xml` son iguales en 3.1.973 (`33ca68c`), R17
    (`bfa6b49`) y HEAD; `chatboo_session.py` cambia en R17 (+123 −3: el helper `read_attachment`, `:851-857`;
    `_session_of_this_turn`, `:1305-1319`; `_read_attachment` y `_store_documents`, `:1329-1434`, que guardan
    documentos en la sesión, no adjuntos), fuera de los trozos parcheados;
  - `git apply --check` de `8d1c9b2` limitado a `pns_ai_chatboo/`, sobre una copia de HEAD: limpio (en la sesión, +4
    y +120). En el canvas, el trozo de `8d1c9b2` es solo el del 26: no adelanta nada del 27, el 29 ni el 34. El 27
    (`52660ab`) entra limpio tras el 26, sin desplazamiento, y también sin él (−1): no comparten contexto;
  - 11: el `unlink` de R17 borra en `sudo` los jobs y los adjuntos antes de `super().unlink()`
    (`chatboo_session.py:2125-2160`), que es donde el core comprueba el acceso (`odoo/models.py:4227-4228`);
    `check_access_rights` y `check_access_rule` siguen en la 17 (`models.py:4138` y `:4150`). `assertRaises` del core
    abre un savepoint y lo deshace (`odoo/tests/common.py:446-456`): por RPC o con `assertRaises`, ningún test de la
    14 mide la comprobación de acceso (de ahí la decisión 186);
  - 25: el `_` ya lo cierra por RPC (`check_method_name`, `models.py:145`), pero `_session_of_this_turn` deja pasar
    a uid 1 sobre sesiones ajenas (`chatboo_canvas.py:643-644`) y R17 no comprueba el dueño en `_paint_canvas`
    (`chatboo_session.py:1070`): defensa en profundidad;
  - 26: los helpers se publican en `sudo` (`pns_ai_mcp/utils/sandbox_helpers.py:73-75`) y `_web_image_picture`
    busca con el entorno que recibe (`chatboo_canvas.py:677-697`). `Environment.__call__(…, su=None)`
    (`odoo/api.py:569-585`): con `su=False` solo cae `su`;
  - 28: `Many2many.write_real` deja la relación nueva en la caché (`odoo/fields.py:4980-4982`) antes de
    `_validate_fields` (`models.py:4476` en `write` y `:4918` en `create`): la restricción ve al lector de portal.
    `Many2many.read` aplica el `domain` (`fields.py:4874-4877`): sigue la observación m3 de la 14;
  - APIs de los tests: `invalidate_cache` y `BaseModel.flush` no existen en la 17 (`invalidate_recordset`,
    `models.py:6746`; `Environment.flush_all`, `api.py:735`).
- **Paso 0 de la parte 1** (solo lectura; ninguna comprobación contradice el diseño):
  - a: `_paint_canvas` solo lo llaman `open_page` (`chatboo_canvas.py:924`) y `edit_page` (`:948`). Se llega por
    los helpers del turno (`page_url` y `page_edit`, `chatboo_session.py:858-859`, `:907` y `:974`), por la página
    en espera (`fulfill`, `:877-883`, que ejecuta `fulfill_waiting_page`, `pns_ai_mcp/utils/result_page.py:157-178`,
    desde el motor: `engine_tool_run.py:394` y `engine_presentation.py:231`) y por el job del botón Canvas
    (`chatboo_canvas_job.py:107-117`). El turno corre con el uid de quien creó el job (`chatboo_job.py:184`, `:206`),
    que solo puede crearlo en su sesión (`:149-159`); el job de Canvas lo arranca `/chatboo/canvas_build` con
    `_own_session` (`controllers/chatboo.py:360` y `:101-108`), con `user_id = env.uid` (`chatboo_canvas_job.py:60`)
    y un hilo con ese uid. El cron (`cron_maintenance`) solo marca los jobs atascados (`_reclaim_stuck`,
    `chatboo_job.py:355-420`); no relanza ninguno. Ningún camino llega con otro uid;
  - b: ACL `group_user 1,1,1,1` y regla `user_id = user.id`; no hay regla de AI Administrator ni de Ajustes sobre
    `chatboo.session`, así que hoy tampoco borran sesiones ajenas. Las rutas de borrado filtran por
    `user_id = uid` (`chatboo.py:488-491` y `:508-516`); el cron `_cleanup_old_sessions` va en `sudo`
    (`chatboo_session.py:2191`), y en `su` pasan las dos comprobaciones (`odoo/addons/base/models/ir_model.py:2049` y
    `models.py:4157`). Nadie pierde el borrado;
  - c: `odoo-dev 17 tests` borra la BD `test_…`, la crea con `-i` desde el código montado (la copia de trabajo, con
    `security.xml`) y la borra al acabar: la regla neutralizada se carga.

| Efecto | Dónde | Tratamiento |
|---|---|---|
| Proveedor de diseño (red) | `_ask_design` (`chatboo_session.py:1209-1231`) | `mock.patch(LLM)` |
| Cursores propios con `commit` | 4 métodos (debajo) | modo test |
| Correo | `_tell_new_readers` → `message_notify` | modo test y segunda capa |
| HTTP | `requests.get` y `requests.post` | segunda capa |
| HTTP de `HttpCase` | `requests.Session.request` | sin sustituir |
| Archivos | `ir.attachment.unlink` | filestore de la BD de tests |

  - proveedor: `_ask_design` importa `llm_completion_for_agent` al llamar, así que `mock.patch(LLM)` lo sustituye,
    como en la 14; es una función de módulo (la decisión 182 no aplica);
  - modo test: `HttpCase` pone el registro en modo test (`odoo/tests/common.py:1934`); los cursores propios
    (`_store_design`, `_store_title`, `_store_documents` y `_is_cancel_requested`) son `TestCursor` y no confirman
    nada;
  - correo: `ir.mail_server.send_email` y `connect` no envían en modo test (`ir_mail_server.py:733` y `:368`). La
    segunda capa, en `_SegesCanvasCase.setUp`: `smtplib.SMTP`, `SMTP_SSL`, `requests.get` y `requests.post` con
    `startPatcher`, y un `addCleanup` que da E (`RuntimeError`) si alguno se llama;
  - `requests.Session.request` no se sustituye: el `Opener` de `HttpCase` es un `requests.Session`
    (`common.py:1951`) y rompería `_rpc` y `_get`;
  - archivos: `unlink` solo marca para el GC el filestore de la BD de tests, que se borra al acabar.
- **Archivos:**
  - código (`[FIX]`, 4): `pns_ai_chatboo/models/chatboo_session.py` (2214 líneas, `9fc450b1…72647`),
    `models/chatboo_canvas.py` (2258, `d5178aea…d54c5a`), `models/chatboo_canvas_page.py` (198, `a0864f3e…7647d9`) y
    `security/security.xml` (82, `ef29f9d0…5da6`);
  - tests (`[ADD]`, 3): `pns_ai_chatboo/tests/__init__.py` (bloque de T5a; 18, `1595009c…91debe`) y, nuevos,
    `test_seges_chatboo_access.py` (415, `50360eea…507017`) y `test_seges_chatboo_canvas.py` (290,
    `3dbd3df2…424442605`).
- **Cambios respecto a `14.0` en el código** (8 marcadores; líneas nuevas de 88 caracteres como máximo, sin `%`):
  - `git apply` de `8d1c9b2` limitado a `pns_ai_chatboo/` y los dos cortes de la decisión 187 (el marcador interior
    del 11, de 96 caracteres, y la segunda línea del comentario XML del 28, de 98);
  - `chatboo_canvas.py` y `chatboo_canvas_page.py` quedan idénticos a los de `14.0` (blobs `7a074fa` y `da75369`).
- **Cambios respecto a `14.0` en los tests** (cabeceras de la 14 sin cambios y la línea de la 17, decisiones 128 y
  134):
  - `test_seges_chatboo_access.py` (`TestSegesChatbooRpc`, 7; `TestSegesChatbooFlows`, 7; `TestSegesChatbooSandbox`,
    1; `seges_e0`): entero (decisión 188); `env['base'].flush()` → `env.flush_all()` (4), el import de `AccessError`
    y el caso nuevo `test_unlink_foreign_session_touches_nothing` (decisión 186);
  - `test_seges_chatboo_canvas.py` (`TestSegesPaintCanvas`, 4; `TestSegesCanvasPictures`, 5; `TestSegesSharedPage`,
    9; `seges_e3p`): solo lo de los parches 25, 26 y 28, sin los imports ni las constantes del 27; docstring de la
    14 (decisión 189); `invalidate_recordset()` en `_fresh`, `flush_all()` en el `setUp` de Pictures y la segunda
    capa;
  - sin `cr.rollback()` ni `cr.commit()` sobre el cursor del test y sin `assertRaises` con tupla. Las líneas de más
    de 88 caracteres (5 y 9) son de la 14;
  - `tests/__init__.py`: el bloque de Seges de T5a.
- **`odoo-dev 17 actualizar pns_ai_chatboo`** (decisión 191; log `actualizar-20261126-174816.log`): «RESULTADO: OK», 0
  bloqueantes y 0 `ERROR`; un WARNING del fabricante (`ai.log`, dos campos con la etiqueta «Client»). El servidor web
  se reinicia. En la BD del laboratorio (`SELECT`), `chatboo_canvas_page_admin_rule` queda con `perm_read` y
  `perm_unlink`, sin `perm_write` ni `perm_create`, y `noupdate` falso. La BD se actualizó antes del arreglo del
  espacio de `owner ={` (debajo): sin efecto en los datos, y el servidor carga el código definitivo al arrancar.
- **Baterías** (desde el laboratorio):
  - tres módulos, la definitiva (log `tests-20261126-180308.log`): `0 failed, 0 error(s) of 523 tests`, «RESULTADO:
    OK», 0 `ERROR`. Omitidos (19): los de T4. Se ejecutan los 33 casos nuevos, ninguno omitido;
  - antes: `tests-20261126-174838.log`, 523 en verde, con `owner ={s.id…`. El corte de la decisión 187 se hizo
    reemplazando un texto que acababa en espacio, y ese espacio se perdió. No cambia el comportamiento, pero la línea
    debe ser la de la 14; se vio al preparar N11, se corrigió (ahora todas las líneas añadidas de `8d1c9b2` están
    exactas en la sesión) y se repitió la batería;
  - control de `pns_ai_chatboo` (log `tests-20261126-175325.log`): `0 failed … of 60 tests`. No estaba previsto: el
    primer intento de N11 falló en su comprobación sin cambiar nada (el texto buscado no casaba, por el espacio), pero
    la batería se lanzó igual. Desde entonces, la batería solo se lanza si el cambio se aplicó;
  - `seges_pruebas_3996` (log `tests-20261126-175116.log`): `4 failed, 0 error(s) of 56 tests`, los mismos 4 de T4.
- **Por archivo:**

| Archivo | Parche | Casos de T5a | Verdes |
|---|---|---|---|
| `test_seges_chatboo_access.py` | 11 (y no regresión de 3.1.879) | 15 | 15 |
| `test_seges_chatboo_canvas.py` | 25, 26 y 28 | 18 | 18 |
| **Total T5a** | | **33 nuevos** | **33** |

- **Neutralizaciones** (decisión 141, sin excepciones), con la batería de `pns_ai_chatboo` (60 tests); copia previa
  en el scratchpad, F previstas escritas antes de ejecutar ninguna y sha256 comprobado al restaurar. Todas dan
  exactamente las F previstas y 0 E. Las líneas `ERROR` son solo las de sus F y la del resumen (decisión 152).

| N | Qué se quita | F previstas | F obtenidas | Log |
|---|---|---|---|---|
| N11 | la comprobación de acceso y el filtro de adjuntos | 3 | 3 | `tests-20261126-175529.log` |
| N25 | la comprobación del dueño en `_paint_canvas` | 1 | 1 | `tests-20261126-175709.log` |
| N26 | `su=False` en las dos llamadas | 2 | 2 | `tests-20261126-175855.log` |
| N28 | la restricción, y la regla vuelve a `True` | 2 | 2 | `tests-20261126-180051.log` |

  - N11: `test_unlink_own_session_keeps_foreign`, `test_cron_unlink_sudo_keeps_foreign` (el filtro) y
    `test_unlink_foreign_session_touches_nothing` (la comprobación);
  - N25: `test_foreign_session_refused`, con «AccessError not raised»: sin el parche, el pintado de la sesión ajena
    se completa (con el proveedor sustituido);
  - N26: `test_page_html_hidden_picture` y `test_page_url_hidden_picture`;
  - N28: `test_portal_reader_refused` y `test_ai_admin_cannot_write_foreign`;
  - nada real ejecutado: la segunda capa no se llamó nunca (0 E y 0 «salida real intentada» en los seis logs de
    `pns_ai_chatboo` y de los tres módulos) y el proveedor estuvo siempre sustituido. Los `mail.mail` del log (354 en
    cada ejecución, también en el control) son los de restablecer contraseña de `new_test_user`; N28 suma 3, los
    avisos al lector de portal (el `write`, el alta y el `write` en `sudo`). Todos pasan por
    `ir.mail_server.send_email`, que en modo test vuelve sin enviar (`ir_mail_server.py:733`).
- **Secretos en los logs:** no aplica (decisión 192).
- **Línea base para T5b:** tres módulos, `0 failed, 0 error(s) of 523 tests`, 19 omitidos, «RESULTADO: OK»
  (`tests-20261126-180308.log`); `seges_pruebas_3996`, `4 failed, 0 error(s) of 56 tests`
  (`tests-20261126-175116.log`). La batería de `pns_ai_chatboo` sola tiene 60 tests.
- **Lint** (`python3 ~/.claude/hooks/odoo_lint.py --revisar pns_ai_chatboo/`): 0 incidencias nuevas. Preexistentes:
  `chatboo_canvas.py` 104, `chatboo_canvas_page.py` 11, `chatboo_session.py` 175 y `tests/__init__.py` 2.
- **Entorno:** comprobado antes y después. `odoo-dev 17 estado` igual (BD `lab_pns_ai_3996_17`,
  `CONF_HASH=c5c7138b608673bb`, no neutralizada; solo cambia el tiempo del contenedor web, que `actualizar`
  reinició) y `bd-lista` sin `test_…`. Los `.py` de `seges_pruebas_3996`, sin cambios: en la parte 1 se comprobó con
  otro método (concatenación, `b46296ff…`, igual antes y después); recalculado el 27/11/2026 con el de las secciones 8
  y 9, `b5e46c60…`. La BD del laboratorio queda con el código de T5a (decisión 191).
- **Registro:** en `docs/pendiente/parches_pns_ai.md`, las filas 11, 25, 26 y 28, «Validado en el laboratorio» con
  `30e75f7`.
- **Commits** (los hace Sergio): `[FIX]` `30e75f7` («[FIX] pns_ai_chatboo: parches 11, 25, 26 y 28 en la 17 (PNS-82,
  M1, M2, D1) (T5a)»); `[ADD]` `f259667` («[ADD] pns_ai_chatboo: tests de Seges de los parches 11, 25, 26 y 28 en la
  17 (T5a)»); `[DOC]`, el de este registro.
- **Para el staging** (decisión 150; se actualiza `pns_ai_chatboo`):
  - antes del `-u`: `SELECT count(*) FROM chatboo_canvas_page_user_rel r JOIN res_users u ON u.id = r.user_id
    WHERE u.share;` (m3) y el `noupdate` de `pns_ai_chatboo.chatboo_canvas_page_admin_rule` en `ir_model_data`;
  - después del `-u`: la regla, con `perm_write` y `perm_create` en `false`;
  - borrar del historial una sesión propia con imágenes: se borran la sesión y sus adjuntos, sin `ERROR` en el log;
  - Canvas: una página con fotos de contactos propios se ve con las imágenes; con un usuario sin acceso a los
    contactos de otra compañía, esa foto no sale; el botón Canvas y `page_edit` siguen funcionando;
  - páginas compartidas: compartir con un interno envía el aviso; el AI Administrator abre y borra una página ajena,
    pero guardarla o «Stop sharing» da `AccessError`.
- **Para las tandas siguientes:**
  - huecos de la 14 que siguen sin test: el job del botón Canvas con el 25 (el paso 0 a lo comprueba leyendo), uid 1
    sobre una sesión ajena y `note_page_waiting` con el 26;
  - m3: la restricción no detecta los lectores de portal ya guardados (se mira en el staging);
  - la comprobación de la 185, en T7 (decisión 190);
  - el WARNING del fabricante en `ai.log` (dos campos con la etiqueta «Client»), solo anotado;
  - la huella de los `.py` de `seges_pruebas_3996` se calcula con el método de las secciones 8 y 9: desde la raíz
    del laboratorio, `find seges_pruebas_3996 -name '*.py' | sort | xargs sha256sum | sha256sum` (`b5e46c60…`).

## 11. T5b: parches 27, 29 y 34

- **Fecha:** 27/11/2026 (fase 1 y parte 1 de la fase 2); registro, 28/11/2026. Partida: HEAD `db9f2e9` («[DOC] pns_ai
  17: registro de la tanda T5a (parches 11, 25, 26 y 28) (fase 2)»), sin cambios locales.
- **Fase 1** (solo lectura, 27/11/2026). Las citas del core son del contenedor del laboratorio
  (`/usr/lib/python3/dist-packages/odoo`, Odoo 17.0-20260908); las de `pns_ai_chatboo`, de R17:
  - `chatboo_canvas.py` es el mismo blob en 3.1.973 (`33ca68c`) y en R17 (`bfa6b49`), `3971bfb`; en HEAD, `7a074fa`
    (con el 26), que es la base de `52660ab` en la 14. `chatboo_session.py` cambia en R17 fuera de los trozos del 29.
    `chatboo_async_request.py` cambia en R17 (+19 −70: la lectura de PDF pasa a `document_reading` y entra su import
    en `:22`, que es el contexto con el que choca el trozo 2 del 34); HEAD es igual a R17 (`d89f289`);
  - `git apply --check` en cadena sobre una copia de HEAD: el 27, limpio; el 29, limpio en el canvas y −2 en los tres
    trozos de la sesión; el 34 (`272ebb5`) falla sin `-C1` y con `-C1` entra (+4 con el contexto reducido, −4 y −51);
    `617b9b3`, con `-C1`, −51. El canvas resultante es el de `14.0` (blob `acd5525`);
  - cabeceras: el fabricante pone su CSP y `nosniff` en las dos carcasas (`controllers/chatboo.py:1160-1172`) y solo
    `nosniff` en las descargas (`:1277-1284` y `:1305-1312`). El core, en `post_dispatch`, llama a `set_csp`
    (`odoo/http.py:2088` y `:2358-2368`): reescribe `X-Content-Type-Options` con el mismo valor, no toca una CSP que
    ya exista y solo añade `default-src 'none'` a `image/*`. `X-Frame-Options` solo la pone en `/web`
    (`addons/web/controllers/home.py:60`) y en el login (`:134-135`). El 27 no añade cabeceras: su `<meta>` se suma
    a la del fabricante en el `srcdoc` (más estricta) y es la única política de la descarga. No se duplica ni choca;
    `PAGE_CSP` del test es igual a `_PAGE_CSP` de R17;
  - JSON en `<script>`: el core tiene `odoo.tools.json.scriptsafe` (`odoo/tools/json.py:9-20` y `:27-55`), con los
    mismos caracteres (`<>&\u2028\u2029`), pero solo escapa en `__html__` (QWeb). El lienzo arma el HTML concatenando
    cadenas, así que se queda `_script_json`, como en la 14;
  - punto 6 del 29: `_store_design` escribe con `registry.cursor()` (`chatboo_session.py:1012`), que en modo test es
    un `TestCursor` con `savepoint(flush=False)` (`odoo/modules/registry.py:935-937`, `odoo/sql_db.py:553`): no vuelca
    lo pendiente del test. `_fresh` llama a `invalidate_recordset()`, que vuelca antes de invalidar
    (`odoo/models.py:6757-6758`) y pisaría la página guardada. El `flush_all()` hace falta también sin el 38;
  - 34: el turno corre en el hilo del job (`chatboo_job.py:223`); el único hilo aparte es el del latido (`:298`), que
    no llama a `log_no_page` (los mismos 3 `Thread(` en 3.1.973 y en R17). `_save_to_session` (`:1133` de R17) no
    abre cursores ni confirma; `_assistant_content`, en `:1202` y `:1501-1502`;
  - laboratorio: ningún test de `seges_pruebas_3996` pasa por lo que cambia T5b; las 4 F siguen;
  - los 17 casos puros de las cinco clases se simularon en el contenedor (`python3 -I`, por la entrada estándar, sin
    BD) con la copia parcheada y con N27 y N29: son las F marcadas [C] abajo. Las [R] se razonaron leyendo el código.
- **Paso 0 de la parte 1** (solo lectura): HEAD `db9f2e9`, árbol limpio; huella del laboratorio `b5e46c60…`;
  `odoo-dev 17 estado` (BD `lab_pns_ai_3996_17`, `CONF_HASH=c5c7138b608673bb`, no neutralizada) y `bd-lista` sin
  `test_…`.

| Efecto | Dónde | Tratamiento |
|---|---|---|
| Proveedor de diseño (red) | `_ask_design` | `mock.patch(LLM)` (`_answers`); función de módulo, la 182 no aplica |
| Cursores propios con `commit` | `_store_design`, `_store_title` y `ai.log` | modo test (`TestCursor`) |
| Correo y HTTP saliente | — | segunda capa de `_SegesCanvasCase`, sin cambios |
| HTTP de `HttpCase` | `_get` de Shell y Headers | sin sustituir (`requests.Session.request`) |
| Hilos y bus | `_process` y `_spawn` no se llaman; `_save_to_session` no notifica | testigo con `addCleanup` |

- **Archivos:**
  - código (`[FIX]`, 3): `pns_ai_chatboo/models/chatboo_canvas.py` (2571 líneas, `78ee3ea4…198a61`),
    `models/chatboo_session.py` (2249, `4fea3b7d…684f7f`) y `models/chatboo_async_request.py` (1661,
    `3552a1e8…631fc9`);
  - tests (`[ADD]`, 1): `pns_ai_chatboo/tests/test_seges_chatboo_canvas.py` (1027, `d628813e…a2da11`).
    `tests/__init__.py` no cambia.
- **Cambios respecto a `14.0` en el código** (37 marcadores: 12 del 27, 14 del 29 y 11 del 34; líneas nuevas de 88
  caracteres como máximo; el único `%` nuevo es el argumento del logger, decisión 193):
  - `git apply` de `52660ab` y de `34606ab`, y `git apply -C1` de `272ebb5` y de `617b9b3`, en ese orden;
  - cortes (como la 187): el marcador interior de la sesión (92 caracteres) y, en el async, el marcador al final de la
    línea de `'content'` (114) y el de `'original_content'` (92), cada uno en dos líneas;
  - `chatboo_canvas.py` queda idéntico al de `14.0` (blob `acd5525`);
  - el 34, trozo por trozo, frente a `14.0` (ninguno cae en otro sitio):

| Trozo (17) | Función en la 17 | En `14.0` | Comprobación |
|---|---|---|---|
| `+19` | cabecera (import de `chatboo_canvas`) | cabecera (`:19`) | el mismo import |
| `+161` | `_process`, tras `_notify('thinking')` (`:160`), antes del `try` de `:391` | `_process` (`:164`) | igual |
| `+533` | `_process`, primera línea del `finally` (`:532`) | `_process` (`:536`) | igual |
| `+1308` | `_save_to_session`, rama `else` (`:1307`), tras `incomplete` y `error` | rama `else` (`:1358`) | idéntico |
| `+1378` | `_save_to_session`, el `messages.append` de esa rama | `:1429-1430` | solo los cortes |

- **Cambios respecto a `14.0` en los tests** (cabeceras de la 14 sin cambios y la línea de la 17, decisiones 128 y
  134):
  - las cinco clases, en el orden de la 14: `TestSegesCanvasScriptJson` (8), `TestSegesCanvasShell` (8) y
    `TestSegesCanvasHeaders` (3), del 27; `TestSegesCanvasModelData` (16), del 29; `TestSegesNoPageNotice` (9,
    `seges_e4p`), del 34. Con los imports del 27 (`html`, `json`, `re` y `chatboo_canvas as canvas`) y sus
    constantes y helpers (`EVIL`, `EVIL_COMMENT`, `BREAKOUTS`, `PAGE_CSP`, `_json_after`, `B1_DESIGNS` y
    `_assert_csp_served`);
  - la línea de la 17 de la cabecera, nueva para T5a y T5b, con `# pylint: disable=too-many-lines` (decisión 196);
  - el docstring, con la viñeta del 34 y el párrafo de la 17 (decisión 197);
  - las dos esperas de `TestSegesCanvasModelData`, con el comentario de la 17 (decisión 195), y 4 `flush_all()`
    (`setUp` de Shell y de Headers y las dos esperas);
  - en `_fresh`, la cita pasa a `odoo/models.py:6747` (decisión 201);
  - sin `cr.rollback()` ni `cr.commit()` sobre el cursor del test y sin `assertRaises`. 62 casos (18 de T5a y 44
    nuevos); 23 líneas nuevas, de 88 caracteres como máximo y sin `%`; las de más de 88 son de la 14 o de T5a.
- **`odoo-dev 17 actualizar pns_ai_chatboo`** (decisión 200; log `actualizar-20261127-170359.log`): «RESULTADO: OK», 0
  bloqueantes y 0 `ERROR`; el WARNING del fabricante de T5a (`ai.log`, dos campos con la etiqueta «Client»). El
  servidor web se reinicia.
- **Baterías** (desde el laboratorio):
  - tres módulos (log `tests-20261127-170448.log`): `0 failed, 0 error(s) of 567 tests`, «RESULTADO: OK», 0 `ERROR`.
    Omitidos (19, 5 casos y 14 subtests): los de T4. Se ejecutan los 44 casos nuevos, ninguno omitido;
  - `seges_pruebas_3996` (log `tests-20261127-170936.log`): `4 failed, 0 error(s) of 56 tests`, los mismos 4 de T5a.
- **Por archivo:**

| Archivo | Parche | Casos de T5b | Verdes |
|---|---|---|---|
| `test_seges_chatboo_canvas.py` | 27, 29 y 34 | 44 | 44 |
| **Total T5b** | | **44 nuevos** | **44** |

- **Neutralizaciones** (decisión 141, sin excepciones), con la batería de `pns_ai_chatboo` (104 tests); copia previa
  en el scratchpad, F previstas escritas antes de ejecutar ninguna (separando las [C] de las [R]), la batería solo si
  el cambio se aplicó y sha256 comprobado al restaurar (los cuatro archivos, iguales las cuatro veces). Todas dan
  exactamente las F previstas, caso por caso, y 0 E. Las líneas `ERROR` son solo las de sus F y la del resumen
  (decisión 152).

| N | Qué se quita | F previstas | F obtenidas | Log |
|---|---|---|---|---|
| N27 | 27 a, a′ y b (debajo) | 44 (30 C, 14 R) | 44 | `tests-20261127-171326.log` |
| N29 | 29 A, B, C1, comillas, formas y D (debajo) | 27 (15 C, 12 R) | 27 | `tests-20261127-171623.log` |
| N34 | el aviso de `_save_to_session` (debajo) | 4 (R) | 4 | `tests-20261127-171926.log` |
| P6 | los dos `flush_all()` de ModelData (debajo) | 3 (R) | 3 | `tests-20261127-172229.log` |

  - qué se quita: N27, `_script_safe` devuelve el texto sin escapar, `_with_csp` devuelve el diseño sin prefijo y
    `_picture_of` acepta cualquier `data:`; N29, `place_rows_on_page` devuelve la página sin consultar A ni B, la
    muestra va sin `_script_safe` (C1), `quote=False` en `_cell_html` y `_rows_as_table`, las formas de
    `_page_shows_rows` vuelven a las del fabricante y, en la sesión, `if page and not _blocks_for_page(rows):` pasa a
    `if False:` (D); N34, `if page_refused_in_job(…)` pasa a `if False:` (como N34s de la 14); P6, los dos
    `self.env.flush_all()` de las esperas de `TestSegesCanvasModelData` pasan a `pass`. La regla del prompt no se
    neutraliza (es un texto; la comprueban `test_design_rule` y `test_design_rule_text_content`);
  - N27, [C]: los 8 de ScriptJson; los 14 subtests de `test_csp_prefix_cases`; los 7 subtests de
    `test_raw_value_in_markup` (también `R&D Ltd`: el DATA del servidor deja en crudo los valores hostiles de esas
    filas); `test_hostile_rows_design_kept`. [R]: `test_canvas_shell`, `test_page_shell`, `test_canvas_download`,
    `test_page_download`; los 2 subtests de `test_p9_downloads`; los 3 `test_sample_copied_*`,
    `test_page_html_hostile_template`, `test_edit_rebinds_rows`, `test_edit_unescaped_data`,
    `test_edit_raw_value_in_markup` y `test_design_prompt_escaped`;
  - N29, [C]: los 6 subtests de `test_data_not_written_by_server`; 6 de los 7 de `test_raw_value_in_markup` (el de
    `R&D Ltd` pasa); `test_hostile_rows_design_kept`; los 2 de `test_quoted_values_in_server_table`. [R]: los 3
    `test_sample_copied_*`, `test_page_html_hostile_template`, los 3 `test_edit_*`, `test_design_prompt_escaped` y 4
    subtests de `test_edit_page_without_data` («(2) hostil», «(2) hostil, filas escalares», «(3) sin DATA ni tabla» y
    «dos pasos, hostil»);
  - N34, [R]: `test_notice_after_refusal`, `test_notice_unknown_session`, `test_notice_empty_answer` y
    `test_notice_html_answer`;
  - nada real ejecutado: la segunda capa no se llamó nunca (0 E y 0 «salida real intentada» ni `RuntimeError` en los
    cuatro logs ni en el de los tres módulos) y el proveedor estuvo siempre sustituido. Los `mail.mail` del log son
    los de restablecer contraseña de `new_test_user`, que en modo test no se envían (`ir_mail_server.py:733`).
- **Control del punto 6 (P6, decisión 198):** fallan los 3 subtests previstos de `test_edit_page_without_data`,
  «(2) inocente», «dos pasos, hostil» y «dos pasos, inocente». Los dos inocentes dan `1 != 2` en `canvas_rev`. «dos
  pasos, hostil» pasa la comprobación de la revisión y falla en `assertNotIn(EVIL, page_rows_texts(step1))` (`:853`):
  el volcado de `_fresh` pisó `canvas_design` con la página anterior y dejó la revisión nueva, que no estaba
  pendiente. Es el mismo pisado de lo pendiente, no un fallo del test. Queda confirmada la predicción de la
  clasificación (sección 11, punto 6): verde con `flush_all()` y 3 subtests en rojo sin él.
- **Secretos en los logs:** no aplica (decisión 192).
- **Línea base para T6:** tres módulos, `0 failed, 0 error(s) of 567 tests`, 19 omitidos, «RESULTADO: OK»
  (`tests-20261127-170448.log`); `seges_pruebas_3996`, `4 failed, 0 error(s) of 56 tests`
  (`tests-20261127-170936.log`). La batería de `pns_ai_chatboo` sola tiene 104 tests.
- **Lint** (`python3 ~/.claude/hooks/odoo_lint.py --revisar pns_ai_chatboo/`): 0 incidencias nuevas. Preexistentes:
  `chatboo_async_request.py` 167, `chatboo_canvas.py` 102, `chatboo_session.py` 176 y
  `test_seges_chatboo_canvas.py` 0. El `I001` de la cabecera de imports del canvas y los C901 de `_paint_canvas` y
  `_save_to_session` suben en líneas sin cambios (decisión 199).
- **Entorno:** comprobado antes y después. `odoo-dev 17 estado` igual (BD `lab_pns_ai_3996_17`,
  `CONF_HASH=c5c7138b608673bb`, no neutralizada; solo cambia el tiempo del contenedor web, que `actualizar` reinició)
  y `bd-lista` sin `test_…`. Huella de los `.py` de `seges_pruebas_3996`, `b5e46c60…`, igual antes y después. La BD
  del laboratorio queda con el código de T5b (decisión 200).
- **Registro:** en `docs/pendiente/parches_pns_ai.md`, las filas 27, 29 y 34, «Validado en el laboratorio» con
  `3f65651`.
- **Commits** (los hace Sergio): `[FIX]` `3f65651` («[FIX] pns_ai_chatboo: parches 27, 29 y 34 en la 17 (F1, P-8e a,
  PNS-96) (T5b)»); `[ADD]` `f2575f3` («[ADD] pns_ai_chatboo: tests de Seges de los parches 27, 29 y 34 en la 17
  (T5b)»); `[DOC]`, el de este registro.
- **Para el staging** (decisión 150; se actualiza `pns_ai_chatboo`):
  - 27: en el lienzo y en una página compartida, el `srcdoc` empieza por el prefijo con la `<meta>` de CSP; un diseño
    que cargue una librería o una fuente externa sale «Refused» en la consola; las dos descargas se abren sin
    conexión y llevan la `<meta>`; las fotos `data:` se siguen viendo;
  - 29: 6c, un contacto con el nombre `</script><script>alert(1)</script>` no da `alert` y sale escapado o en la
    página de rescate (el contacto hostil se borra al acabar la prueba); 6d′, editar sin filas una página antigua
    («fondo azul») con el proveedor real; un valor con `"` se ve con sus comillas;
  - 34: L2, un turno con la página rechazada (un agente sin Design) muestra el aviso en línea llana, en vivo y tras
    recargar, y un turno que crea la página no lo muestra. Mirar en qué idioma sale el aviso: `es.po` lo traduce
    (`pns_ai_chatboo/i18n/es.po:2500-2501`, «No se ha creado la página. El motivo está en el Historial IA.»);
  - regresión: el botón Canvas, `page_edit` y compartir; en el log, las líneas «Chatboo canvas: the page kept …».
- **Para las tandas siguientes:**
  - huecos sin test: la apertura y el `reset` del testigo en `_process`, `_finalize` en un turno real y
    `swap_pictures` con un `data:` no válido;
  - el testigo queda sin `reset` si algo falla entre `chatboo_async_request.py:161` (apertura) y el `try` de `:391`.
    Sin efecto: el hilo es uno por job y muere, y `page_refused_in_job` compara el job; igual que en la 14;
  - el aviso del 34: el msgid está en `es.po` (`:2500-2501`), con la referencia a `chatboo_canvas_job.py`, que usa el
    mismo texto (`:133` y `:156`). El del 34 (`chatboo_async_request.py:1311`) solo sale en español si el entorno del
    hilo del job lleva el idioma del usuario; no se ha comprobado y se mira en el staging (L2). T5b no toca `i18n`;
  - el 38 no se porta (clasificación, sección 6); el punto 6 queda confirmado por P6.

## 12. T6: parche 20

- **Fecha:** 28/11/2026 (fase 1, partes 1 y 2 de la fase 2). Partida: HEAD `db6c390` («[DOC] pns_ai 17: registro de la
  tanda T5b (parches 27, 29 y 34) (fase 2)»), sin cambios locales.
- **Fase 1** (solo lectura, 28/11/2026). Las citas del core son del contenedor del laboratorio
  (`/usr/lib/python3/dist-packages/odoo`, Odoo 17.0-20260908); las de `pns_ai_chatboo`, de R17:
  - `git apply --check` de `ef05eaa`: `chart.umd.min.js` entra limpio (en HEAD es el blob `9d6df8e`, el mismo que el
    original de la 14, `ef05eaa~1`; md5 `45f5b4f1…`, 206 553 bytes, tokens en los desplazamientos 584 y 206491, como
    en 3.1.879); `chatboo_heavy_libs.js` falla en `:13`. R17 lo reescribe como módulo ES (`/** @odoo-module **/`,
    `import { loadJS } from "@web/core/assets"` en `:7`, bucle `async` en `:21-35`), sin `odoo.define` ni `web.ajax`,
    y añade `jspdf_umd_pre.js` y `jspdf_umd_post.js` a `VENDOR` (`:12` y `:15`). Ninguna tanda anterior lo toca;
  - `loadJS` está memorizado por la URL exacta (`addons/web/static/src/core/assets.js:30`, `memoize` de
    `core/utils/functions.js:11-22`; exportado en `assets.js:204`) y `/static` se sirve con una semana de caché
    (`odoo/http.py:294` y `:1934`): `?seges=20` da una URL nueva, que no reutiliza la copia cacheada, como en la 14;
  - en R17, `window.Chart` solo se lee en `chatboo_heavy_libs.js:27`; `chatboo_charts.js` usa su copia `ChartLib`
    (`:36-46`, `:1636` y `:2006`), que recibe por `bindEngines` (expuesto en `window.ChatbooCharts`, `:3477`). Ningún
    `.py` ni `.xml` de `pns_*` carga `chart.umd`;
  - el Chart.js de Odoo es el 4.3.0 con `chartjs-adapter-luxon` (`addons/web/__manifest__.py:458-460`), que cargan a
    demanda la vista de gráficos (`graph_renderer.js:63`), `gauge_field`, `journal_dashboard_graph`, `spreadsheet` y
    otros. El parche sigue haciendo falta (clasificación, sección 11, punto 2);
  - simulación en el contenedor (`node` 12, la librería por la entrada estándar, sin escribir nada): la original
    define `Chart` (4.4.8) y no `PnsChatbooChart`; la de `14.0` define `PnsChatbooChart` (4.4.8) y no `Chart`. Por eso
    `test_chat_before_odoo` del laboratorio (`test_chart_collision.py:129-132`) cae en `[SETUP]` con el parche;
  - laboratorio: los otros 3 F no pasan por lo que cambia T6 (`TestMarks17` es un `TransactionCase`, `TestRoutes17`
    prueba rutas y `TestSanitizer17` usa `chatboo_formatters`, no `chatboo_heavy_libs`).
- **Paso 0 de la parte 1** (solo lectura): HEAD `db6c390`, árbol limpio; huella del laboratorio `b5e46c60…`;
  `odoo-dev 17 estado` (BD `lab_pns_ai_3996_17`, `CONF_HASH=c5c7138b608673bb`, no neutralizada) y `bd-lista` sin
  `test_…`. La imagen `odoo-dev:17-lab_pns_ai_3996` tiene `/usr/bin/google-chrome-stable` (Google Chrome
  158.0.8127.36): los `browser_js` no se saltan.

| Efecto | Dónde | Tratamiento |
|---|---|---|
| Red | Chrome headless, solo contra el servidor del test (127.0.0.1) | sin sustituir, como en `pns_base` |
| Proveedor LLM y correo | no se abre el chat ni hay turno (solo `loadHeavyLibs`) | — |
| Cursores y commits | las peticiones del servidor usan el cursor del test (modo test) | — |
| Hilos y bus | el websocket del bus de `/web`, local | — |
| `mock` | ninguno | la 182 no aplica |

- **Archivos:**
  - código (`[FIX]`, 2): `pns_ai_chatboo/static/src/js/chatboo_heavy_libs.js` (39 líneas, `1af19cd9…26a9c7`) y
    `static/src/js/chart.umd.min.js` (22, `6062337d…2d1ed1`);
  - tests (`[ADD]`, 2): `pns_ai_chatboo/tests/test_seges_chart_collision.py` (226, nuevo, `43787f38…062e8c`) y
    `tests/__init__.py` (21, `235237a5…578879`), con el bloque de T6 al final.
- **Cambios respecto a `14.0` en el código** (4 marcadores: 2 en cada archivo):
  - `chart.umd.min.js`: `git apply` de `ef05eaa` tal cual; queda idéntico al de `14.0` (`git hash-object`,
    `fd2decf8680c67913eda21343a43801c2f133fe7`; decisión 204). Tokens: `PnsChatbooChart=e()` y
    `window.PnsChatbooChart=An`, 1 de cada; `.Chart=e()` y `window.Chart=An`, 0; `An.Chart=An`, sin tocar;
  - `chatboo_heavy_libs.js`, a mano, en dos trozos: la URL pasa a `chart.umd.min.js?seges=20` (con el marcador y la
    línea «New url…») y `bindEngines` recibe `window.PnsChatbooChart`. El marcador interior, en dos líneas (como la
    187). Líneas nuevas de 49 a 86 caracteres (`awk`), sin `%`.
- **Cambios respecto a `14.0` en los tests:** en la 14 no había test (P-70 era manual; decisión 124). Se copian del
  laboratorio (decisión 117) a `TestSegesChatbooChartCollision` (`HttpCase`, etiqueta `seges_t6`, decisión 205), con la
  cabecera y el docstring del patrón del 40:
  - `_HELPERS` y `test_chat_after_odoo_keeps_odoo_chart` (el `[HYPOTHESIS]`), idénticos al laboratorio (`diff`);
  - `test_chat_before_odoo`, el testigo, adaptado: comprueba que las librerías del chat no cambian `window.Chart`, que
    definen `PnsChatbooChart` y que después Odoo tiene el suyo con luxon, sin confundirse;
  - `test_chat_engine_is_its_own_chart`, nuevo (decisión 206): un espía sobre `ChatbooCharts.bindEngines` comprueba
    que recibe `PnsChatbooChart` y que no es `window.Chart`;
  - sin `cr.rollback()` ni `cr.commit()` sobre el cursor del test y sin `assertRaises`; 0 líneas de más de 88
    caracteres y sin `%`.
- **`odoo-dev 17 actualizar pns_ai_chatboo`** (decisión 207; log `actualizar-20261128-164614.log`): «RESULTADO: OK», 0
  bloqueantes y 0 `ERROR`; el WARNING del fabricante de T5a (`ai.log`, dos campos con la etiqueta «Client»). El
  servidor web se reinicia.
- **Baterías** (desde el laboratorio):
  - tres módulos (log `tests-20261128-164643.log`): `0 failed, 0 error(s) of 570 tests`, «RESULTADO: OK», 0 `ERROR`.
    Omitidos (19): los mismos de T4 (`diff` con el log de T5b). Se ejecutan los 3 casos nuevos, ninguno omitido;
  - `seges_pruebas_3996` (log `tests-20261128-165228.log`): `4 failed, 0 error(s) of 56 tests`. Cambia la
    composición: `test_chat_after_odoo_keeps_odoo_chart` pasa a verde y `test_chat_before_odoo` cae en
    `[SETUP] the chat libraries did not define window.Chart | found: window.Chart is undefined` (decisión 202). Los
    otros 3 (`test_t3_marks_checked_on_save`, `test_mcp_single_allow_origin` y `test_t2b_no_chat_controls`) dan los
    mismos mensajes que en T5b (`diff`).
- **Por archivo:**

| Archivo | Parche | Casos de T6 | Verdes |
|---|---|---|---|
| `test_seges_chart_collision.py` | 20 | 3 | 3 |
| **Total T6** | | **3 nuevos** | **3** |

- **Neutralizaciones** (decisiones 141 y 203), con la batería de `pns_ai_chatboo` (107 tests); copia previa en el
  scratchpad, F previstas escritas antes de ejecutar ninguna, la batería solo si el sha256 de lo neutralizado era el
  de R17 y sha256 comprobado al restaurar (y `git hash-object` de `chart.umd.min.js`, `fd2decf…`, las dos veces).
  Las dos dan exactamente las F previstas y 0 E. Las líneas `ERROR` son solo las de sus F y la del resumen (decisión
  152): 7 en N20 y 3 en N20b.

| N | Qué se quita | F previstas | F obtenidas | Log |
|---|---|---|---|---|
| N20 | los dos JS vuelven a R17 | 3 (los tres casos) | 3 | `tests-20261128-165600.log` |
| N20b | solo `chatboo_heavy_libs.js` vuelve a R17 | 1 (el caso 3, debajo) | 1 | `tests-20261128-165920.log` |

  - N20: el caso 1, «[HYPOTHESIS] window.Chart was replaced: expected Odoo's Chart.js 4.3.0 with luxon | found:
    Chart.js 4.4.8, date adapter undefined»; el caso 2, «[HYPOTHESIS] the chat libraries replaced window.Chart»; el
    caso 3, «[HYPOTHESIS] bindEngines did not get the chat's Chart.js: got Chart.js 4.4.8, date adapter undefined»;
  - N20b: los casos 1 y 2, en verde; el caso 3, «[HYPOTHESIS] bindEngines did not get the chat's Chart.js: got
    Chart.js 4.3.0, date adapter luxon»: `bindEngines` recibe el Chart.js de Odoo. El caso 3 mide el trozo 2;
  - nada real ejecutado: solo cambia JS estático; no se abre el chat ni hay turno ni proveedor.
- **Secretos en los logs:** no aplica (decisión 192).
- **Línea base para T7:** tres módulos, `0 failed, 0 error(s) of 570 tests`, 19 omitidos, «RESULTADO: OK»
  (`tests-20261128-164643.log`); `seges_pruebas_3996`, `4 failed, 0 error(s) of 56 tests`
  (`tests-20261128-165228.log`): los 3 `[HYPOTHESIS]` de T7 a T10 y el `[SETUP]` de `test_chat_before_odoo`. La
  batería de `pns_ai_chatboo` sola tiene 107 tests.
- **Lint** (`python3 ~/.claude/hooks/odoo_lint.py --revisar pns_ai_chatboo/`): 0 incidencias nuevas;
  `test_seges_chart_collision.py`, 0 preexistentes; `tests/__init__.py`, 2 preexistentes en líneas sin cambios. El
  lint solo revisa `.py` y `.xml`: las líneas nuevas del JS se comprueban con `awk`.
- **Entorno:** comprobado antes y después. `odoo-dev 17 estado` igual (BD `lab_pns_ai_3996_17`,
  `CONF_HASH=c5c7138b608673bb`, no neutralizada; solo cambia el tiempo del contenedor web, que `actualizar` reinició)
  y `bd-lista` sin `test_…`. Huella de los `.py` de `seges_pruebas_3996`, `b5e46c60…`, igual antes y después. La BD
  del laboratorio queda con el código de T6 (decisión 207).
- **Registro:** en `docs/pendiente/parches_pns_ai.md`, la fila 20, «Validado en el laboratorio» con `381fac2`.
- **Commits** (los hace Sergio): `[FIX]` `381fac2` («[FIX] pns_ai_chatboo: parche 20 adaptado a la 17 (PNS-70)
  (T6)»); `[ADD]` `cf5d3f1` («[ADD] pns_ai_chatboo: tests de Seges del parche 20 en la 17 (T6)»); `[DOC]`, el de este
  registro.
- **Erratas** (decisión 202, como la 144; no se reescriben):
  - la tabla de la sección 3 (línea 263) da «3 F» para el laboratorio tras T6: con el 20 queda en 4 F, porque
    `test_chat_before_odoo` exige que las librerías del chat definan `window.Chart`, que es lo que el parche quita;
  - la clasificación (`clasificacion_parches_pns_ai_17_3996.md:452-454`) dice que `test_chat_before_odoo` «tiene que
    seguir en verde»: con el parche cae en `[SETUP]`, que según su docstring no dice nada de la hipótesis;
  - en consecuencia, las cifras de T7 a T10 de esa tabla tienen 1 F más y T10 terminará en 1 F (el `[SETUP]`), no en
    0.
- **Para el staging** (decisión 150; se actualiza `pns_ai_chatboo`). En la consola del navegador, en cada paso:
  `[window.Chart && Chart.version, window.PnsChatbooChart && PnsChatbooChart.version]`; se espera
  `["4.3.0", "4.4.8"]` tras abrir el chat:
  1. vista de gráfico de `sale.order` → abrir el chat y pedir un gráfico con el proveedor real → volver sin F5 y
     cambiar a barras, líneas y circular, sin errores en la consola;
  2. el tablero de Facturación (`journal_dashboard_graph`) y, si está instalado, una hoja de `spreadsheet` con eje de
     fecha, sin el aviso de luxon;
  3. el orden inverso: F5, abrir el chat y después las vistas de gráfico;
  4. una sesión antigua con gráfico: se pinta;
  5. con la caché normal, en un navegador que abrió el chat antes del parche: en la pestaña Red se pide
     `chart.umd.min.js?seges=20`.
- **Para las tandas siguientes:**
  - los 3 tests de T6 son `browser_js`: sin Chrome (la imagen `odoo-dev:17` del kit no lo tiene) se omiten, y la
    batería de los tres módulos daría 22 omitidos;
  - el objetivo del laboratorio al final de T10 queda en 1 F, el `[SETUP]` de `test_chat_before_odoo` (decisión 202);
  - T7 incluye la comprobación de la 185 (decisión 190).

## 13. T7: parches 42, 43 y 44, y la decisión 185

- **Fecha:** 28/11/2026 (fase 1, partes 1 y 2 de la fase 2). Partida: HEAD `bb56a77` («[DOC] pns_ai 17: registro de la
  tanda T6 (parche 20) (fase 2)»), sin cambios locales. `main.py` y `session_file.py` no los había tocado ninguna
  tanda: en HEAD son los de R17.
- **Fase 1** (solo lectura, 28/11/2026). Las citas del core son del contenedor del laboratorio
  (`/usr/lib/python3/dist-packages/odoo`, Odoo 17.0-20260908, werkzeug 2.0.2; `http.py` `b2d1e3e2…` e
  `ir_attachment.py` `3ad507ef…`); las de `pns_ai_mcp`, de R17. Sin diff de la 14: son correcciones de la fase 1 de
  la 17 (fase 1, sección 7, y su sección 8):
  - **F1-6** (`Access-Control-Allow-Origin` repetida): las 14 rutas de `/mcp*` llevan `cors='*'`. El core pone su
    valor en `request.future_response` (`odoo/http.py:2055-2057`), contesta él los `OPTIONS` con 204 antes del
    controlador (`:2067`) y en `post_dispatch` (`:2087`) añade sus cabeceras a la respuesta con `headers.extend`
    (`:1805`), que no sustituye: con la del módulo (`_mcp_cors_origin`, `pns_ai_mcp/controllers/main.py:327-331`, y
    sus 20 llamadas) quedan dos valores (en werkzeug 2.0.2, `['https://a.test', '*']`). Un navegador en un origen
    permitido no deja leer la respuesta; Baja, sin seguridad. Diseño de la fase 1: «la del módulo»;
  - **SSE sin escapar** (`main.py:532-539`): el error de `/mcp/<agent_code>/sse` mete el mensaje de
    `_bind_mcp_agent` (`ai_agent_consumer.py:65-75`, que incluye el código de la URL) en un f-string sin
    `json.dumps`. Las demás salidas de `/mcp*` lo codifican (`main.py:394-402`, `:648-654`, `:769-775`). El core de
    la 17 no tiene SSE (ni `event-stream` en `odoo` ni en `addons/bus`; el JSON, con `json.dumps`, `http.py:1841`).
    Simulado con el router de werkzeug 2.0.2 y el mismo f-string: `<string:agent_code>` acepta `%22` y `%0A`
    decodificados, y la URL
    `/mcp/x%22%7D%7D%0A%0Aevent%3A%20endpoint%0Adata%3A%20%7B%22url%22%3A%22https%3A%5Cu002f%5Cu002fevil.test…/sse`
    da 3 eventos, uno `event: endpoint` con otra URL; con `json.dumps`, uno. Lo recibe solo quien hace la
    petición, con estado 404; que un cliente procese ese cuerpo depende del cliente (no comprobado). Baja;
  - **creador en `session_file`** (`session_file.py:21-36`): el creador pasaba siempre, antes de mirar el registro,
    y la ruta (`auth='user'`, portal incluido) sirve cualquier `ir.attachment` por id salvo los `res_field`
    (`:46-47`). El core (`ir.attachment.check`, `odoo/addons/base/models/ir_attachment.py:459-505`) exige usuario
    interno (`:464`), solo se fía del creador sin `res_id` (`:476`) y, si lo hay, mira el registro (`:483`). Los
    archivos de turno los crea el usuario del turno: `sudo().create` conserva el uid (`session_download.py:380-384`
    y `:436-441`); `_claim_turn_file_chips` los engancha solo a la sesión del creador (`chatboo_session.py:498-504`),
    que el dueño lee (`pns_ai_chatboo/security/security.xml:9-18`). Permitía: quien creó un adjunto en un registro
    que ya no puede leer (otra compañía, un grupo retirado, un registro borrado) lo seguía descargando por id, y un
    usuario de portal, sus adjuntos; `/web/content` se lo negaba;
  - laboratorio: `TestRoutes17.test_mcp_single_allow_origin` pasa a verde con el 42; ningún test del laboratorio
    toca el SSE ni `session_file`, y los otros 3 F no pasan por `main.py` ni `session_file.py`.
- **Paso 0 de la parte 1** (solo lectura): HEAD `bb56a77`, árbol limpio; huella del laboratorio `b5e46c60…`;
  `odoo-dev 17 estado` (BD `lab_pns_ai_3996_17`, `CONF_HASH=c5c7138b608673bb`, no neutralizada) y `bd-lista` sin
  `test_…`. Las tres comprobaciones, sin contradicciones:
  - a (decisión 210): todas las llamadas a `_mcp_cors_origin` y a los ayudantes que lo usan
    (`_mcp_json_http_response`, `_mcp_sse_jsonrpc_error`, `_mcp_origin_error`, `_json_error`) están en
    `main.py:250-1029`, dentro de un manejador de ruta y antes de devolver la respuesta. Ninguna está en `stream()`
    (`:559-563`) ni en `_sse_stream_generator` (`:498-521`), ni hay hilos en `main.py`; la de `:570` corre al
    construir la respuesta, antes de que empiece el generador. `request.future_response` existe en toda petición
    (`http.py:1578`) y se inyecta en `post_dispatch` (`:2087`);
  - b (decisión 214): con `bind_err` sin comillas, el f-string de R17 y `_mcp_sse_jsonrpc_error(bind_err, 404)` dan
    los mismos bytes y cabeceras (simulado con `werkzeug.wrappers.Response` en el contenedor):

    ```
    404 · Content-Type: text/event-stream; charset=utf-8 · Content-Length: 194 · Access-Control-Allow-Origin: <origen>
    data: {"jsonrpc":"2.0","error":{"code":-32000,"message":"MCP agent 'seges_t7_unknown' is not configured or
    inactive. Install the module that owns this agent or check the URL path."},"id":null}
    ```

    (la línea `data:` es una sola; aquí va partida por la decisión 125). El código, -32000, no cambia;
  - c (decisión 209): `/pns_ai_mcp/session_file/` la usan los chips de descarga de los turnos
    (`session_download.py:95`, `svg_download.py:427-441`) y el cliente del Chatboo (`chatboo_app.js:2813`). Los
    archivos de turno solo los crean usuarios con turno: Chatboo (ACL de `chatboo.session` solo para
    `base.group_user`) o MCP (`ai.mcp.user` solo se da de alta con `share=False`, `mcp_user.py:394-397`). Todos los
    grupos de IA implican `base.group_user` (`security_groups.xml:20`, `:27`, `:36` y `:43`; `group_ai_admin`, por
    ellos). Ningún uso legítimo por un usuario no interno: se aplica la (b).

| Efecto | Dónde | Tratamiento |
|---|---|---|
| Red | `url_open` del `HttpCase`, solo contra el servidor del test (127.0.0.1) | sin sustituir |
| Streams e hilos | ningún caso abre un SSE (404, 401 antes de `SessionStore.create`, 405 y 400) | — |
| Bus y correo | `ai.safe.operation` con `sudo().create`, sin `create_verification` (`safe_operation.py:540`) | — |
| Cursores y commits | las peticiones usan el cursor del test (modo test); sin `rollback` ni `commit` | — |
| `mock` | ninguno | la 182 no aplica |

- **Archivos:**
  - código (`[FIX]`, 2): `pns_ai_mcp/controllers/main.py` y `controllers/session_file.py`;
  - tests (`[ADD]`, 4): `pns_ai_mcp/tests/test_seges_mcp_routes.py` y `test_seges_session_file.py` (nuevos),
    `test_seges_sandbox_credentials.py` y `tests/__init__.py`, con el bloque de T7 al final.

| Archivo | Líneas | sha256 |
|---|---|---|
| `controllers/main.py` | 1657 | `09ed9d636ca1c74aa834ccf3f0729522e3a277f6740a1dc01530bcaa2f07beb0` |
| `controllers/session_file.py` | 87 | `1db15e2435463c4fb5ee13d711da5277c30d434994474f664421ffb55c345688` |
| `tests/test_seges_mcp_routes.py` | 220 | `87bd27ece7ed97ecfdbb5a533c35ae50c4da23fea3483fdf2703e15952c4a68c` |
| `tests/test_seges_session_file.py` | 134 | `afaa71b00fa43ee92498ee9f609625e805f385cf6086631a35dccfddc4c217cc` |
| `tests/test_seges_sandbox_credentials.py` | 494 | `a52c4fb3c093209b550162e29c00897ce6f5ecf61544b91a472da1d5fc073798` |
| `tests/__init__.py` | 72 | `e32274ff12009a6aeeec591076045ec167303ccf97cdf0bd6056f8239c0fdce0` |

- **Cambios en el código** (sin diff de la 14; 3 marcadores, uno por parche; líneas nuevas de hasta 87 caracteres,
  sin `%`):
  - 42 (`main.py`, en `_mcp_cors_origin`): `request.future_response.headers.remove('Access-Control-Allow-Origin')`
    antes del `return`; `Headers.remove` no falla si no está. El preflight de 204 del core no cambia (corta antes
    del controlador) y las respuestas que no ponen cabecera propia se quedan con la única del core;
  - 43 (`main.py`, bloque `if bind_err:` del SSE): `return self._mcp_sse_jsonrpc_error(bind_err, 404)` en lugar
    del f-string, la `Response` y la cabecera (decisión 214);
  - 44 (`session_file.py`, `_may_read`): el sistema pasa; un usuario no interno, no; sin `res_id`, el creador;
    con `res_id`, el registro (decisión 209), con la cita del core. El docstring del fabricante no se toca.
- **Cambios en los tests** (etiqueta `seges_t7`; en la 14 no hay tests de estas correcciones):
  - `test_seges_mcp_routes.py`: `TestSegesMcpCors` (`HttpCase`), con 4 casos copiados de
    `seges_pruebas_3996/tests/test_routes_17.py` (decisión 117: el `[HYPOTHESIS]` `test_mcp_single_allow_origin` y
    los `[CHECK]` `test_mcp_post_json_no_key`, `test_mcp_foreign_origin` y `test_mcp_preflight_by_core`) y
    `test_mcp_one_allow_origin_on_other_answers`, nuevo, con 4 subtests (`GET /mcp` 405, `GET /mcp/sse` 401,
    `GET /mcp/seges_t7_unknown/sse` 404 y `POST /mcp/message` 400); `TestSegesMcpSseError` (`HttpCase`), con
    `test_sse_unknown_agent_stays_in_message` (subtests «quote» y «line breaks»: un evento, una línea `data:`, JSON
    con -32000 e `id` nulo y el código en el mensaje) y el control `test_sse_reserved_segment_message`. Del
    laboratorio cambia `_json` (`return self.fail(...)`, partido, por el pylint R1710); 4 líneas copiadas, de 91 a
    97 caracteres, se quedan (decisión 216);
  - `test_seges_session_file.py`: `TestSegesSessionFileCreator` (`HttpCase`), 5 casos. A, solo en la compañía
    principal; el contacto de otra compañía, sin usuarios, se lo oculta `res_partner_rule`; los adjuntos se crean
    en sudo con el uid de su creador. `[HYPOTHESIS]`: `test_creator_without_record_access_refused` y
    `test_portal_creator_orphan_refused`; `[CHECK]`: `test_creator_orphan_served` (huérfano y `res_id` 0),
    `test_creator_with_record_access_served` y `test_core_refuses_same_attachment` (`/web/content` niega lo mismo).
    Los adjuntos se llaman `seges_t7_…`, para no confundirse con los tokens en la búsqueda de secretos;
  - `test_seges_sandbox_credentials.py`: la línea de la 17 de T7 en la cabecera (decisión 128) y, en
    `TestSegesSandboxCredentials`, `_seges_185_refused` (4 vías: `__getitem__`, `read`, `read_group` y dominio) y
    los casos `test_api_server_key_token` y `test_safe_operation_confirm_token_hash` (con `aa` y con un usuario
    interno sin sistema), sin código (como T0, decisión 130). Tokens `seges-t7-…` con `secrets.token_hex`;
  - sin `cr.rollback()` ni `cr.commit()` sobre el cursor del test, sin `assertRaises` con tupla y sin `mock`.
- **Comprobación de la 185** (decisión 190; fase 1 en la shell, con un savepoint deshecho y sin crear registros, y
  después los dos casos): `ai.api.server.key.token` y `ai.safe.operation.confirm_token_hash` son secretos para
  `field_is_secret` (`utils/sandbox_secrets.py:71-94`, por la palabra `token`) y tienen `prefetch` en `False`;
  `confirm_token_at` no lo es. Con `admin` (sistema) y con `demo` (sin sistema), las 16 lecturas dan «RelaxAICode
  cannot read … it holds a credential». Primero rechaza el guardián: su `check_field_access_rights` mira la columna
  antes del `super()` (`models/sandbox_secret_read.py:117-123`), que es donde el core compara los grupos
  (`odoo/models.py:3470-3505`); igual en `read` (`:3582`), `_fetch_field` (`:3809`), `read_group` (`:2142-2144`),
  `_flush_search` (`:5443`, antes de `_where_calc`) y en los enganches del 18 (`seges_box_a_read.py:47-54`). Ninguno
  daba F con el código de R17: no es un hallazgo.
- **`odoo-dev 17 actualizar pns_ai_mcp`** (decisión 213; log `actualizar-20261128-173015.log`): «RESULTADO: OK», 0
  bloqueantes y 0 `ERROR`. Los WARNING del fabricante («Client» en `ai.log` y «Model» en `ai.trusted.action`), los
  mismos que en los `actualizar pns_ai_mcp` de T1, T3 y T4. El servidor web se reinicia.
- **Baterías** (desde el laboratorio):
  - tres módulos, primera ejecución (log `tests-20261128-173142.log`): `1 failed, 0 error(s) of 584 tests`, el
    subtest «line breaks» de `test_sse_unknown_agent_stays_in_message`: el mensaje llega sin los `\n\n` finales del
    código. Corregido el test (decisión 215);
  - tres módulos (log `tests-20261128-173630.log`): `0 failed, 0 error(s) of 584 tests`, «RESULTADO: OK», 0
    `ERROR`. Omitidos (19): los mismos de T6 (`diff`). Se ejecutan los 14 casos nuevos, ninguno omitido;
  - `seges_pruebas_3996` (log `tests-20261128-174142.log`): `3 failed, 0 error(s) of 56 tests`.
    `test_mcp_single_allow_origin` pasa a verde; los otros 3 (`test_chat_before_odoo`, en `[SETUP]`,
    `test_t3_marks_checked_on_save` y `test_t2b_no_chat_controls`) dan los mismos mensajes que en T6 (mismo md5).
- **Por archivo:**

| Archivo | Parche | Casos de T7 | Verdes |
|---|---|---|---|
| `test_seges_mcp_routes.py` | 42 y 43 | 7 (4 copiados del laboratorio) | 7 |
| `test_seges_session_file.py` | 44 | 5 | 5 |
| `test_seges_sandbox_credentials.py` | decisión 185 (sin código) | 2 | 2 |
| **Total T7** | | **14 nuevos** | **14** |

- **Neutralizaciones** (decisión 141), con la batería de `pns_ai_mcp` (476 tests); copia previa en el scratchpad, F
  previstas escritas antes de ejecutar ninguna, la batería solo si la neutralización se había aplicado y sha256
  comprobado al restaurar (`main.py` `09ed9d63…`, `session_file.py` `1db15e24…`). Las tres dan exactamente las F
  previstas y 0 E; las líneas `ERROR` son solo las de sus F y la del resumen (decisión 152). Los casos de la 185 no
  se neutralizan (decisión 130).

| N | Qué se quita | F previstas | F obtenidas | Log |
|---|---|---|---|---|
| N42 | el `remove` del 42 | 5 (el caso 4 copiado y 4 subtests) | 5 | `tests-20261128-174458.log` |
| N43 | el bloque vuelve al f-string de R17 | 2 (los 2 subtests) | 2 | `tests-20261128-174839.log` |
| N44 | `session_file.py` de R17 (`cc9cb32b…`) | 2 | 2 | `tests-20261128-175220.log` |

  - N42: `test_mcp_single_allow_origin` y los 4 subtests de `test_mcp_one_allow_origin_on_other_answers`, todos con
    `['https://allowed.lab-3996.test', '*']`;
  - N43: «quote», «[HYPOTHESIS] … the data line is not JSON»; «line breaks», «[HYPOTHESIS] … expected one event
    with one data line»; el control `test_sse_reserved_segment_message`, en verde;
  - N44: `test_creator_without_record_access_refused` y `test_portal_creator_orphan_refused`; los dos controles y el
    `[CHECK]` de `/web/content`, en verde;
  - nada real ejecutado: no hay proveedor, ni stream, ni clave MCP.
- **Secretos en los logs:** `seges-t7-` aparece 0 veces en los 7 logs (`actualizar` y las 6 baterías).
- **Línea base para T8:** tres módulos, `0 failed, 0 error(s) of 584 tests`, 19 omitidos, «RESULTADO: OK»
  (`tests-20261128-173630.log`); `seges_pruebas_3996`, `3 failed, 0 error(s) of 56 tests`
  (`tests-20261128-174142.log`): los 2 `[HYPOTHESIS]` de T8 a T10 y el `[SETUP]` de la 202. La batería de
  `pns_ai_mcp` sola tiene 476 tests.
- **Lint** (`python3 ~/.claude/hooks/odoo_lint.py --revisar pns_ai_mcp/`): 0 incidencias nuevas; 193
  preexistentes en líneas sin cambios (`main.py` 186, `session_file.py` 5 y `tests/__init__.py` 2); los dos
  archivos nuevos y `test_seges_sandbox_credentials.py`, 0. `zip(…, strict=True)` por el B905 (Python 3.10).
- **Entorno:** comprobado antes y después. `odoo-dev 17 estado` igual (BD `lab_pns_ai_3996_17`,
  `CONF_HASH=c5c7138b608673bb`, no neutralizada; solo cambia el tiempo del contenedor web, que `actualizar` reinició)
  y `bd-lista` sin `test_…`. Huella de los `.py` de `seges_pruebas_3996`, `b5e46c60…`, igual antes y después. La BD
  del laboratorio queda con el código de T7 (decisión 213).
- **Registro:** en `docs/pendiente/parches_pns_ai.md`, las filas 42 (`F1-6`), 43 (SSE) y 44 (`session_file`) de
  «Correcciones de la fase 1», «Validado en el laboratorio» con `e4ef82a`; las pendientes, desde el 45; y la 185 en
  «Tests sin parche», con `18d16a6` (decisión 211).
- **Commits** (los hace Sergio): `[FIX]` `e4ef82a` («[FIX] pns_ai_mcp: parches 42, 43 y 44 en la 17 (F1-6, SSE,
  session_file) (T7)»); `[ADD]` `18d16a6` («[ADD] pns_ai_mcp: tests de Seges de los parches 42, 43 y 44 y de la
  decisión 185 en la 17 (T7)»); `[DOC]`, el de este registro.
- **Erratas** (como la 144; no se reescribe): la tabla de la sección 3 (línea 276 de la versión `b8d30fe2`) da «2 F»
  para el laboratorio tras T7; son 3, por el `[SETUP]` de `test_chat_before_odoo` (consecuencia de la 202).
- **Para el staging** (decisión 150; se actualiza `pns_ai_mcp`):
  1. F1-6: desde una página en un origen de `pns_ai_mcp.mcp_allowed_origins`, `fetch` POST a `/mcp` con
     `Authorization: Bearer`: la respuesta se lee y la pestaña Red muestra una sola `Access-Control-Allow-Origin`;
     un cliente de escritorio (sin `Origin`) sigue funcionando;
  2. SSE: `curl -i` a `/mcp/x%22%0A%0Aevent%3A%20endpoint%0Adata%3A%20%7B%7D/sse` da un único `data:`; un cliente
     SSE real, con su clave, recibe `event: endpoint` y usa herramientas;
  3. `session_file`: un turno con descarga se abre, también tras guardarse en la sesión, y una sesión antigua con
     chips descarga; un adjunto creado por A en un registro que ya no ve da 404 (como en `/web/content`); el
     administrador lo abre; un usuario de portal recibe 404.
- **Para las tandas siguientes:**
  - observaciones de F1-6 (decisión 212), solo anotadas: el preflight lo contesta el core con un `Allow-Headers`
    fijo (`http.py:2063-2067`), sin `X-MCP-API-Key` ni `Mcp-Session-Id`, así que un cliente de navegador solo pasa
    con `Authorization` y los `OPTIONS` del módulo (`main.py:242-284`) no se ejecutan en la 17; y el 403 de un
    origen ajeno lleva ese origen en la cabecera (inocuo: el cuerpo solo dice «Origin not allowed»);
  - la batería de `pns_ai_mcp` sola tiene 476 tests (referencia para las neutralizaciones de T8 a T10);
  - el objetivo del laboratorio al final de T10 sigue en 1 F, el `[SETUP]` de `test_chat_before_odoo` (decisión
    202).

## 14. T8: parches 45 y 46

- **Fecha:** 29/11/2026 (fase 1, partes 1 y 2 de la fase 2). Partida: HEAD `df66594` («[DOC] pns_ai 17: registro de la
  tanda T7 (parches 42, 43 y 44) (fase 2)»), sin cambios locales. `chatboo.py` no lo había tocado ninguna tanda: en
  HEAD es el de R17 (`70cdc6a7…`, igual que en `bfa6b49`).
- **Fase 1** (solo lectura, 29/11/2026). Las citas del core son del contenedor del laboratorio
  (`/usr/lib/python3/dist-packages/odoo`, Odoo 17.0-20260908, Python 3.10.12; `http.py` `b2d1e3e2…` y `exceptions.py`
  `8bb084f9…`); las de los módulos, de R17 (`ai_execution_engine.py` `80b0f584…`, sin cambios de Seges). Sin diff de
  la 14: son correcciones de la fase 1 de la 17 (fase 1, secciones 5, 7 y 8):
  - **F1-7** (Baja, regresión de PNS-71; decisión 77 de la fase 1): `list_providers`
    (`pns_ai_chatboo/controllers/chatboo.py:751-785`) llama a `get_providers_for_agent(agent_code,
    need='conversation')`. Sin cadena, el motor busca con `sudo` todos los proveedores activos
    (`ai_execution_engine.py:233-236`, regla 3 de su docstring, `:209-210`), y la ruta los devuelve a cualquier
    usuario con acceso al Chatboo (id, nombre, protocolo, modelo, alias y, a veces, el host: `_serialize_provider`,
    `chatboo.py:1063`). En la 14 la ruta solo usaba `get_failovers` y, sin cadena, devolvía una lista vacía
    (`14.0:pns_ai_chatboo/controllers/chatboo.py:769-781`). El docstring de R17 lo justifica («every active provider
    when it has none, as the engine resolves a text turn», `:753-757`). No se toca el motor: la regla 3 la usan todos
    los turnos sin cadena. El cliente admite la lista vacía (`chatboo_app.js:739-755`: `selectedProviderId` queda
    `null` y el turno sale sin `providerId`, `:1588`; el menú no se abre con uno o ninguno, `:771`);
  - **`str(e)` del Chatboo** (observación de la fase 1, decisiones 74 y 79; Baja): 23 `str(e)` en 19 rutas
    (`chatboo.py:228-744`), 5 de ellos en un `except UserError` (`:669`, `:685`, `:703`, `:727` y `:744`), que se
    quedan, más `getattr(test_error, 'name', None) or str(test_error)` en `test_connection` (`:250-252`), que la fase
    1 no contó: 19 sitios bajo `except Exception`. El texto de una excepción cualquiera puede llevar errores de
    PostgreSQL con su `DETAIL` y su `CONTEXT` (`sessions/save` hace `SET LOCAL lock_timeout = '10s'`, `:441`,
    porque un turno puede tener la fila bloqueada; una restricción única da el valor de otro registro en el
    `DETAIL`), textos de Python con datos de la entrada (`int()`, `KeyError`) o rutas. No se encontraron claves:
    `ai.provider.test_connection` ya pasa sus errores por `safe_error_message` y los convierte en `UserError`
    (`ai_provider.py:1299-1303`);
  - **core de la 17:** en las rutas `type='http'`, `HttpDispatcher.handle_error` (`http.py:2155-2159`) da
    `Forbidden(exc.args[0])` para `AccessDenied` y `AccessError`, `BadRequest(exc.args[0])` para `UserError` y, para
    lo demás, `InternalServerError()  # hide the real error`; en las `type='json'` (las del Chatboo,
    `JSON_ROUTE_TYPE = 'json'`, `pns_base/utils/compat.py:18`), `JsonRPCDispatcher.handle_error` (`:2232-2246`)
    serializa cualquier excepción con la traza (`serialize_exception`, `:425-435`), como muestra el `[CHECK]`
    `test_json_route_error_format` del laboratorio (`test_routes_17.py:170-183`). El log del core: `UserError` y
    `AccessError` en `warning`; lo demás, `error` con traza (`:2430-2433`). `AccessDenied`, `AccessError`,
    `MissingError` y `ValidationError` heredan de `UserError` (`exceptions.py:55`, `:74`, `:95` y `:104`);
    `RedirectWarning` no (`:32`), y su `str()` es la tupla de sus argumentos (probado en el contenedor);
  - **el fabricante:** `_chatboo_failed` («A fixed sentence. The exception stays in the log.», `chatboo.py:49-51`)
    ya lo usan `check_health` (`:186-189`), `canvas/build` (`:368-370`), `open-form` (`:745-747`), `providers`
    (`:779-784`) y `stream` (`:1001-1005`). El 46 sigue ese patrón con la regla del core en `http`;
  - **fuera de `chatboo.py`** (decisión 219): el turno asíncrono, `fx.error` y `ai.log` (ver «Para las tandas
    siguientes»);
  - laboratorio: ningún test de `seges_pruebas_3996` llama a `/chatboo/providers` ni a los 19 sitios;
    `test_json_route_error_format` falla con `TypeError` antes de entrar en el método. Sigue en 3 F.
- **Paso 0 de la parte 1** (solo lectura): HEAD `df66594`, árbol limpio; huella del laboratorio `b5e46c60…`;
  `odoo-dev 17 estado` (BD `lab_pns_ai_3996_17`, `CONF_HASH=c5c7138b608673bb`, no neutralizada) y `bd-lista` sin
  `test_…`. Las tres comprobaciones, sin contradicciones:
  - a (decisión 217): con `need='conversation'`, una cadena que no resuelve no vuelve a la regla 3:

| Caso | Motor (`ai_execution_engine.py`) | Con el 45 |
|---|---|---|
| Cadena con proveedores archivados | `get_failovers` los descarta (`:194-199`): vacío | vacío (el turno, regla 3) |
| Sin cuota | cadena vacía y `UserError` (`:296-299`) | lo recoge `except UserError`: vacío |
| Sin capacidad de conversación | la búsqueda de todos (`:262`) exige `need != 'conversation'`; sale en `:268` | vacío |
| Orden | `_specialists_first` no reordena con `conversation` (`:316-317`) | — |

  - b: los 19 sitios, todos bajo `except Exception` (no hay ningún `BaseException` en el archivo; líneas de R17):

| # | Línea | Ruta | `except` | `except UserError` previo |
|---|---|---|---|---|
| 1 | 228 | `/chatboo/prefs` | 226 | — |
| 2 | 252 | `/chatboo/test_connection` (interno) | 251 | — |
| 3 | 256 | `/chatboo/test_connection` (externo) | 254 | — |
| 4 | 281 | `/chatboo/sessions/list` | 279 | — |
| 5 | 308 | `/chatboo/sessions/create` | 306 | — |
| 6 | 331 | `/chatboo/sessions/load` | 329 | — |
| 7 | 353 | `/chatboo/sessions/fulfill_export` | 351 | — |
| 8 | 425 | `/chatboo/export/xlsx` | 423 | — |
| 9 | 465 | `/chatboo/sessions/save` | 463 | — |
| 10 | 481 | `/chatboo/sessions/rename` | 479 | — |
| 11 | 495 | `/chatboo/sessions/delete` | 493 | — |
| 12 | 520 | `/chatboo/sessions/bulk_delete` | 518 | — |
| 13 | 593 | `/chatboo/async/poll` | 591 | — |
| 14 | 619 | `/chatboo/async/cancel` | 617 | — |
| 15 | 645 | `/chatboo/skills/list` | 643 | — |
| 16 | 672 | `/chatboo/create-skill` | 670 | 668-669, se queda |
| 17 | 688 | `/chatboo/delete-skill` | 686 | 684-685, se queda |
| 18 | 706 | `/chatboo/rename-skill` | 704 | 702-703, se queda |
| 19 | 730 | `/chatboo/edit-skill` | 728 | 726-727, se queda |

  `/chatboo/open-form` solo tiene el `except UserError` (`:743-744`), que se queda;
  - c: lo que captura `assertLogs` no llega al archivo de log. En Python 3.10 sustituye los handlers del logger y
    pone `propagate = False` (`/usr/lib/python3.10/unittest/_log.py:55-58`); los handlers de Odoo cuelgan del raíz
    (`odoo/netsvc.py:297` y `:310`) y Odoo 17 no redefine `assertLogs` (solo un `assertNoLogs` para Python < 3.10,
    `odoo/tests/common.py:475-486`); `mute_logger` hace lo mismo (`odoo/tools/misc.py:814-815`). En el contenedor, un
    `warning` con `exc_info` desde otro hilo dentro del `with` dejó 0 apariciones en el handler raíz, y 1 fuera.

| Efecto | Dónde | Tratamiento |
|---|---|---|
| Red y proveedor | proveedores sin `endpoint` y con `pns_skip_speech_gate` (`ai_provider.py:719-735`) | sin sondeo |
| Proveedor en `test_connection` | `_resolve_active_provider` sustituido | da un `Mock` que lanza el error |
| Streams e hilos | ningún caso llama a `/chatboo/stream` ni crea `chatboo.async.request` | — |
| Bus | `mark_seen` no se alcanza o va sustituido | — |
| Cursores y commits | `_reclaim_stuck` sustituido; `SET LOCAL` de `save`, en el del test | sin `rollback` ni `commit` |
| `mock` | `patch.object` sin `autospec`: métodos `@api.model` o del controlador, no `classmethod` | la 182 no aplica |

- **Archivos:**
  - código (`[FIX]`, 1): `pns_ai_chatboo/controllers/chatboo.py`;
  - tests (`[ADD]`, 3): `pns_ai_chatboo/tests/test_seges_chatboo_providers.py` y `test_seges_chatboo_errors.py`
    (nuevos) y `tests/__init__.py`, con el bloque de T8 al final.

| Archivo | Líneas | sha256 |
|---|---|---|
| `controllers/chatboo.py` | 1371 | `5cb1de93a0ccfc80557330a76be7ef0b5ec4f76c2bbfca9e27fe6f55b5f4d9b6` |
| `tests/test_seges_chatboo_providers.py` | 91 | `450f711914cb411f2003ca485fcf66108332598344736a5f1f0e21f02ff3f2a4` |
| `tests/test_seges_chatboo_errors.py` | 206 | `2a714852d9ba125dcd19c4a4be0cec81d89145a14b20f4f76d08b3766530b2cf` |
| `tests/__init__.py` | 25 | `a37403708ab0dc7ee7557912a9933390b934556b9034919fc2bfd4a741fbccab` |

- **Cambios en el código** (sin diff de la 14; 22 marcadores, 1 del 45 y 21 del 46; líneas nuevas de hasta 88
  caracteres, sin `%`):
  - 45 (`list_providers`): `if engine.get_failovers(agent_code):` antes de `get_providers_for_agent`; sin cadena,
    `providers` vacío y `default_provider_id` `None` (decisión 217). El marcador, en dos líneas (con la sangría pasa
    de 88). El docstring del fabricante no se toca;
  - 46: `RedirectWarning` en el import; `_seges_error_text(exc)`, tras `_chatboo_failed`: `UserError` (y sus
    subclases) y `RedirectWarning` dan `str(exc.args[0])` (decisión 220); lo demás, `_logger.warning("Chatboo: %s
    hidden from the client", …, exc_info=exc)` y la frase fija (decisión 218); en los 19 sitios, `str(e)` (o
    `str(test_error)`) pasa a `self._seges_error_text(e)`, con un marcador por sitio (el de `:252`, en dos líneas).
    Las líneas de log de cada ruta y los 5 `except UserError` no cambian.
- **Cambios en los tests** (etiqueta `seges_t8`; en la 14 no hay tests de estas correcciones; ninguno copiado del
  laboratorio, decisión 117):
  - `test_seges_chatboo_providers.py`: `TestSegesChatbooProviders` (`SegesChatbooCase`), 3 casos. Cada uno archiva
    los enlaces del agente `pns_ai_chatboo` y los demás proveedores activos y crea `seges_t8_a` y `seges_t8_b`.
    `[HYPOTHESIS]`: `test_no_chain_lists_no_provider`; `[CHECK]`: `test_chain_lists_its_providers` (con cadena, solo
    ella) y `test_engine_still_falls_back` (sin cadena, el motor sigue usando todos los activos);
  - `test_seges_chatboo_errors.py`: `TestSegesChatbooErrors` (`SegesChatbooCase`), 4 casos. Cada sitio se alcanza
    sustituyendo el primer método que llama la ruta dentro de su `try`. `test_internal_error_hidden` (19 subtests:
    frase fija, el texto fuera de la respuesta y, en el log capturado, «hidden from the client» con la traza);
    `test_user_error_shown` (19 subtests, `[CHECK]`: un `UserError` se ve tal cual); `test_user_error_kinds` (5
    subtests en `sessions/list`: `UserError`, `AccessError`, `ValidationError`, `MissingError` y `RedirectWarning`);
    `test_open_form_control` (`[CHECK]`: `open-form`, ya corregido en R17, oculta el error);
  - textos de prueba `seges-t8-<token_hex>`, nunca en los mensajes de las aserciones; sin `cr.rollback()` ni
    `cr.commit()` sobre el cursor del test y sin `assertRaises`.
- **`odoo-dev 17 actualizar pns_ai_chatboo`** (decisión 222; log `actualizar-20261129-210232.log`): «RESULTADO: OK», 0
  bloqueantes y 0 `ERROR`. Un WARNING del fabricante («Client» en `ai.log`). El servidor web se reinicia.
- **Baterías** (desde el laboratorio):
  - tres módulos (log `tests-20261129-210301.log`): `0 failed, 0 error(s) of 591 tests`, «RESULTADO: OK», 0 `ERROR`.
    Omitidos (19): los mismos de T7 (`diff`). Se ejecutan los 7 casos nuevos, ninguno omitido;
  - `seges_pruebas_3996` (log `tests-20261129-210805.log`): `3 failed, 0 error(s) of 56 tests`
    (`test_chat_before_odoo`, en `[SETUP]`, `test_t3_marks_checked_on_save` y `test_t2b_no_chat_controls`); el
    extracto de los `FAIL` (195 líneas) da el mismo md5 que en T7 (`99982586…`).
- **Por archivo:**

| Archivo | Parche | Casos de T8 | Verdes |
|---|---|---|---|
| `test_seges_chatboo_providers.py` | 45 | 3 | 3 |
| `test_seges_chatboo_errors.py` | 46 | 4 (19, 19 y 5 subtests, y el control) | 4 |
| **Total T8** | | **7 nuevos** | **7** |

- **Neutralizaciones** (decisión 141), con la batería de `pns_ai_chatboo` (114 tests); copia previa en el
  scratchpad, F previstas escritas antes de ejecutar ninguna, la batería solo si la neutralización se había aplicado y
  sha256 comprobado al restaurar (`chatboo.py` `5cb1de93…`). Las dos dan exactamente las F previstas y 0 E; las
  líneas `ERROR` son solo las de sus F y la del resumen (decisión 152).

| N | Qué se quita | F previstas | F obtenidas | Log |
|---|---|---|---|---|
| N45 | vuelve el bloque de R17 en `list_providers` | 1 | 1 | `tests-20261129-211142.log` |
| N46 | `chatboo.py` de R17 con el 45 puesto | 20 (19 subtests y 1 subtest) | 20 | `tests-20261129-211507.log` |

  - N45: `test_no_chain_lists_no_provider`, con `([5, 6], 5)` (los dos proveedores del test) en lugar de
    `([], None)`; los dos `[CHECK]`, en verde;
  - N46: los 19 subtests de `test_internal_error_hidden` y el subtest «RedirectWarning» de `test_user_error_kinds`
    (R17 da la tupla). En 16 sitios, «the client must get the fixed sentence»; en `async/poll`, `async/cancel` y
    `test_connection` (interno) falla antes el `assertLogs` («no logs of level WARNING…»), porque R17 los registra en
    `debug` o no los registra. `test_user_error_shown`, los otros 4 tipos y `test_open_form_control`, en verde;
  - nada real ejecutado: ni proveedor, ni red, ni stream, ni bus.
- **Secretos en los logs:** `seges-t8-` aparece 0 veces en los 5 logs (`actualizar`, las dos baterías y las dos
  neutralizaciones), y «hidden from the client» tampoco: lo que registran las rutas lo captura `assertLogs` (o lo
  silencia `mute_logger`) sin que llegue al archivo (paso 0.c), y los mensajes de las aserciones no repiten el texto.
- **Línea base para T9:** tres módulos, `0 failed, 0 error(s) of 591 tests`, 19 omitidos, «RESULTADO: OK»
  (`tests-20261129-210301.log`); `seges_pruebas_3996`, `3 failed, 0 error(s) of 56 tests`
  (`tests-20261129-210805.log`): los 2 `[HYPOTHESIS]` de T10 y el `[SETUP]` de la 202. La batería de
  `pns_ai_chatboo` sola tiene 114 tests.
- **Lint** (`python3 ~/.claude/hooks/odoo_lint.py --revisar pns_ai_chatboo/`): 0 incidencias nuevas; 100
  preexistentes en líneas sin cambios (`chatboo.py` 98 y `tests/__init__.py` 2); los dos archivos nuevos, 0.
- **Entorno:** comprobado antes y después. `odoo-dev 17 estado` igual (BD `lab_pns_ai_3996_17`,
  `CONF_HASH=c5c7138b608673bb`, no neutralizada; solo cambia el tiempo del contenedor web, que `actualizar` reinició)
  y `bd-lista` sin `test_…`. Huella de los `.py` de `seges_pruebas_3996`, `b5e46c60…`, igual antes y después. La BD
  del laboratorio queda con el código de T8 (decisión 222).
- **Registro:** en `docs/pendiente/parches_pns_ai.md`, las filas 45 (`F1-7`) y 46 (`str(e)`) de «Correcciones de la
  fase 1», «Validado en el laboratorio» con `63a6882`; las pendientes, desde el 47; el 46, sin F1-n (decisiones 74 y
  221).
- **Commits** (los hace Sergio): `[FIX]` `63a6882` («[FIX] pns_ai_chatboo: parches 45 y 46 en la 17 (F1-7, str(e))
  (T8)»); `[ADD]` `5248c25` («[ADD] pns_ai_chatboo: tests de Seges de los parches 45 y 46 en la 17 (T8)»); `[DOC]`,
  el de este registro.
- **Erratas** (como la 144; no se reescribe): la tabla de la sección 3 da «2 F» para el laboratorio tras T8; son 3,
  por el `[SETUP]` de `test_chat_before_odoo` (consecuencia de la 202).
- **Para el staging** (decisión 150; se actualiza `pns_ai_chatboo`):
  1. F1-7: con el agente `pns_ai_chatboo` sin cadena y dos o más proveedores activos, un usuario de Chatboo no ve el
     menú de proveedores y `/chatboo/providers` (pestaña Red) da `providers: []`; el chat responde igual; con cadena,
     el menú lista solo los de la cadena y el elegido se usa;
  2. `str(e)`: provocar un error interno (por ejemplo, renombrar una sesión mientras un turno la tiene bloqueada, si
     se consigue): el usuario ve «Chatboo could not complete that request.» y el log del servidor, «hidden from the
     client» con la traza; un `UserError` real (`/delete-skill` de una skill ajena o inexistente) sigue mostrando su
     mensaje.
- **Para las tandas siguientes** (decisión 219; solo anotado, sin código):
  - el error del turno asíncrono: `chatboo_async_request.py:531` guarda `str(exc)` en `chatboo.async.request.error`,
    que se persiste en la burbuja «🛑 MCP engine error» de la sesión (`:1297-1302`) y viaja en el evento `done` del SSE
    (`chatboo.py:975-976`); el bus solo lleva `is_error` (`chatboo_async_request.py:1642-1648`). Ahí el error del
    motor suele ser útil («No AI provider has available quota this month»): necesita su propia lectura del motor;
  - `fx.error` en `check_health` (`chatboo.py:1106`, `fx_rates.py:22`; el cliente lo pone en el `title` del chip,
    `chatboo_app.js:2681`): lo arma `ai.fx.source` con el nombre o la URL de la fuente y el error de `urllib`
    (`ai_fx_source.py:114-116`); los internos ya leen `ai.fx.source` con su URL (`access_ai_fx_source_user`), así que
    no es exposición nueva;
  - `ai.log`: lectura para `base.group_user` (`access_ai_log_user`, `1,0,0,0`), sin recorrer;
  - en las 4 rutas de skills (`create-skill`, `delete-skill`, `rename-skill` y `edit-skill`), que ya usan
    `_logger.exception`, la traza de un error oculto sale dos veces en el log (decisión 218);
  - el objetivo del laboratorio al final de T10 sigue en 1 F, el `[SETUP]` de `test_chat_before_odoo` (decisión
    202).

## 15. T9: parche 47 (F1-8)

- **Fecha:** 29/11/2026 (fase 1, partes 1 y 2 de la fase 2). Partida: HEAD `ea285cc` («[DOC] pns_ai 17: registro de la
  tanda T8 (parches 45 y 46) (fase 2)»), sin cambios locales. `safe_operation_action_buttons.js` no lo había tocado
  ninguna tanda: en HEAD es el de R17 (77 líneas, `606fddf3…`, igual que en `bfa6b49`).
- **Fase 1** (solo lectura, 29/11/2026). Las citas del core son del contenedor del laboratorio
  (`/usr/lib/python3/dist-packages/odoo`, Odoo 17.0-20260908; `bus_service.js`, 241 líneas, `2a5b9b80…`); las del
  módulo, de R17. Sin diff de la 14: es una corrección de la fase 1 de la 17 (fase 1, secciones 5, 7 y 8):
  - **F1-8** (Baja; decisión 82 de la fase 1): `_bindSafePlanBus` (`safe_operation_action_buttons.js:35-43`) se
    suscribe a `pns_safe_plan` en cada `setup` de un `ListController` o `FormController` de `ai.safe.operation`
    (`:45-57`), y `_reloadSafePlanView` (`:24-33`) solo mira `_isSafePlanView` (`:17-22`, `props.resModel`), que un
    controlador ya destruido sigue cumpliendo: cada aviso recarga el cliente web estés donde estés;
  - **el bus de la 17:** `subscribe` hace `notificationBus.addEventListener(type, ({detail}) => callback(detail))`
    (`bus_service.js:232-235`), con una función anónima y sin `unsubscribe`; `handleMessage` reparte con
    `notificationBus.trigger(type, payload)` (`:73`). El servicio expone además `addEventListener`,
    `removeEventListener` y `trigger` del bus del evento `"notification"` (`:197-209`, `:107`). `EventBus` de OWL es
    un `EventTarget` con `trigger` (`web/static/lib/owl/owl.js:328-331`);
  - **`useBus`** (`web/static/src/core/utils/hooks.js:80-90`) añade el oyente con `useEffect` y lo quita al
    desmontar; el fabricante lo usa con `"notification"` (`chatboo_systray.js:55`), que según su comentario
    desaparece en la 19 (`chatboo_systray.js:48`);
  - **`ActionContainer`** pinta un solo controlador, con `t-key="info.id"` (`action_container.js:27`): al cambiar de
    acción, el anterior se destruye y se ejecuta su `onWillUnmount`;
  - **la acción `reload`** hace `browser.location.assign(url)` (`webclient/actions/client_actions.js:55-79`), y
    `beforeLeave` y `beforeUnload` del formulario llaman a `urgentSave` (`form_controller.js:210-211` y `:374-384`):
    un formulario a medias se guarda solo;
  - **emisores** (`_notify_safe_plan_hosts`, `safe_operation.py:1729-1779`, al dueño y a los AI Administrators):
    creación (`:540` y `controllers/safe_plan.py:210`), confirmación (`:778`), caducidad (`:759` y `:1834`), ejecución
    (`:880`) y cancelación (`:1225`);
  - **diseño, tres opciones:** (a) una bandera de vida por controlador (las suscripciones se siguen acumulando); (b)
    una suscripción por página y un `Set` de vistas montadas, el patrón del propio fabricante en
    `key_pin_desk.js:243-262` (bandera `listening`), que sigue usando `subscribe`; (c) `useBus` con
    `"notification"`, que cambia de canal. Elegida la (b) (decisión 224);
  - laboratorio: ningún test de `seges_pruebas_3996` carga este JS ni abre Autorizaciones en un navegador
    (`test_bus_17.py` prueba el emisor del servidor, caso 20). Sigue en 3 F.
- **«(staging)» en la tabla de la sección 3:** viene de la decisión 82 (la reproducción manual, a la lista del
  staging). Lo que solo se puede comprobar allí es el bus real de extremo a extremo (`_sendone` → `bus.bus` →
  websocket → `SharedWorker` → pestaña; en los tests el bus no reparte solo, `bus/tests/common.py:113-117`), un plan
  creado por un agente con proveedor real (decisión 122) y dos usuarios, el formulario sucio y las pestañas. La lógica
  del cliente (qué controladores siguen suscritos y si llaman a `reload`) sí se reproduce en Chrome en el laboratorio,
  con un test que distingue R17 del parche: por eso la decisión 223 supera a la 82 en lo automatizable.
- **Paso 0 de la parte 1** (solo lectura): HEAD `ea285cc`, árbol limpio; huella del laboratorio `b5e46c60…`;
  `odoo-dev 17 estado` (BD `lab_pns_ai_3996_17`, `CONF_HASH=c5c7138b608673bb`, no neutralizada) y `bd-lista` sin
  `test_…`. Las tres comprobaciones, sin contradicciones:
  - a: en `pns_*/static`, el otro oyente de `pns_safe_plan` es el del Chatboo (`chatboo_app.js:468`), en el `setup`
    de `ChatbooApp`, que solo se monta al abrir el chat (`chatboo_overlay.xml:5`, `t-if="state.chatMounted"`;
    `chatboo_overlay.js:119-123`); el systray solo escucha `pns_chatboo_sync` (`chatboo_systray.js:51`) y el core,
    ninguno de este tipo. Al cargar `/web` no hay oyentes de `pns_safe_plan`. El test toma la línea base al instalar
    su envoltorio, con el cliente ya cargado, y exige con un `[SETUP]` que el chat no esté montado;
  - b: ir a otro menú, abrir un registro desde la lista (`switchView`, `action_service.js:1353`) y volver por
    breadcrumbs (`restore`, `:1392`) pasan por `_updateUI`, que lanza `ACTION_MANAGER:UPDATE` con un `id` nuevo
    (`:868-874`): con el `t-key`, el controlador anterior se desmonta. Con `target: "new"` la acción se añade como
    diálogo y vuelve sin tocar el contenedor (`:795-822`): la lista de debajo sigue montada y recarga (como en R17);
    una acción principal nueva cierra los diálogos (`dialog.closeAll()`, `:873`). Ningún caso deja una vista de
    Autorizaciones en pantalla sin montar ni montada fuera de pantalla;
  - c: `_bindSafePlanBus` se llama, síncrona, dentro del `setup()` de los dos `pnsPatch` (`:45-57`); `onMounted` y
    `onWillUnmount` usan `getCurrent()`, que lanza «No active component» fuera de `setup` (`owl.js:2393-2397`,
    `:2783-2802`).

| Efecto | Dónde | Tratamiento |
|---|---|---|
| Recarga de la página | acción cliente `reload` (`client_actions.js:79`) | sustituida por un contador (`force: true`) |
| Bus y websocket | `_sendone`, `bus.bus`, `SharedWorker` | no se usan: `dispatchEvent` en el bus interno capturado |
| Datos | `admin` en `group_ai_admin`, en el cursor del test | sin `rollback` ni `commit`; sin `write` heredado |
| Red y proveedor | ninguno | — |
| `mock` | ninguno en Python | la 182 no aplica |

- **Archivos:**
  - código (`[FIX]`, 1): `pns_ai_mcp/static/src/js/safe_operation_action_buttons.js`;
  - tests (`[ADD]`, 2): `pns_ai_mcp/tests/test_seges_safe_plan_views.py` (nuevo) y `tests/__init__.py`, con el
    bloque de T9 al final.

| Archivo | Líneas | sha256 |
|---|---|---|
| `.../js/safe_operation_action_buttons.js` | 95 | `94fe7c26bc9006da3d54242e32dfd79402bcdca4375b064e48a035012cebb63a` |
| `tests/test_seges_safe_plan_views.py` | 207 | `f272757995de854f17d5ae9abf5056ff0d2752337910519fba7bb8f10101e946` |
| `tests/__init__.py` | 75 | `0a1f374aeb745ee14a926395fcf09356e91bb212330356e5e67b90f93751a530` |

- **Cambios en el código** (sin diff de la 14; 2 marcadores; líneas nuevas de hasta 80 caracteres, sin `%`):
  - `import { onMounted, onWillUnmount } from "@odoo/owl";` en una línea aparte, con su marcador, sin tocar la del
    fabricante;
  - antes de `_bindSafePlanBus`, el marcador con el motivo y el estado del módulo: `segesSafePlanViews` (`Set`) y
    `segesSafePlanListening`;
  - en `_bindSafePlanBus`, tras `_isSafePlanView`: `onMounted` añade el controlador al `Set` y `onWillUnmount` lo
    quita; la primera vez se suscribe a `pns_safe_plan` y el callback recarga una sola vez, con la primera vista
    montada, si hay alguna. `_isSafePlanView`, `_reloadSafePlanView`, los `pnsPatch` y el menú de engranaje, sin
    cambios.
- **Cambios en los tests** (etiqueta `seges_t9`; en la 14 no hay test de esta corrección; ninguno copiado del
  laboratorio, decisión 117):
  - `test_seges_safe_plan_views.py`: `TestSegesSafePlanViews` (`HttpCase`), 3 casos `browser_js` sobre `/web`, cada
    uno en una página nueva. `setUp` pone a `admin` en `group_ai_admin` (el menú de Autorizaciones);
  - mecanismo: con el cliente ya cargado y el chat sin montar (`[SETUP]`), el test envuelve
    `EventTarget.prototype.addEventListener` para contar los oyentes de `"pns_safe_plan"` y capturar el bus interno
    al que los añade `subscribe`; el aviso se simula con `dispatchEvent(new CustomEvent("pns_safe_plan", …))` en ese
    bus, que es lo que hace `handleMessage` (`bus_service.js:73`); la acción `reload` se sustituye por un contador en
    `registry.category("actions")`; la línea base de oyentes se toma antes de abrir Autorizaciones. La navegación,
    con `doAction` de `pns_ai_mcp.action_ai_safe_operation_admin` y `base.action_partner_form`;
  - casos: `test_reloads_while_on_screen` (`[CHECK]`: con Autorizaciones en pantalla, 1 recarga);
    `test_no_reload_after_leaving` (`[HYPOTHESIS]`: tras ir a Contactos, 0 recargas); `test_one_subscription_per_page`
    (`[HYPOTHESIS]`: Autorizaciones, Contactos y Autorizaciones añaden 1 oyente y el aviso da 1 recarga);
  - cada fallo empieza por su etiqueta (`[CHECK]`, `[HYPOTHESIS]`, `[SETUP]` o `[ERROR]`); sin `cr.rollback()` ni
    `cr.commit()` sobre el cursor del test y sin `assertRaises`.
- **`odoo-dev 17 actualizar pns_ai_mcp`** (decisión 227; log `actualizar-20261129-214854.log`): «RESULTADO: OK», 0
  bloqueantes y 0 `ERROR`. Cinco WARNING del fabricante (etiquetas repetidas en `ai.log` y `ai.trusted.action`, y
  «skip retired unlink»). El servidor web se reinicia.
- **Baterías** (desde el laboratorio):
  - tres módulos (log `tests-20261129-215016.log`): `0 failed, 0 error(s) of 594 tests`, «RESULTADO: OK», 0 `ERROR`.
    Omitidos (19): los mismos de T8 (`diff`). Los 3 casos nuevos se ejecutan en Chrome 158 («test successful»),
    ninguno omitido;
  - `seges_pruebas_3996` (log `tests-20261129-215611.log`): `3 failed, 0 error(s) of 56 tests`
    (`test_chat_before_odoo`, en `[SETUP]`, `test_t3_marks_checked_on_save` y `test_t2b_no_chat_controls`); el
    extracto de los `FAIL` (195 líneas, sin marcas de tiempo) es idéntico al de T8 (`tests-20261129-210805.log`).
- **Por archivo:**

| Archivo | Parche | Casos de T9 | Verdes |
|---|---|---|---|
| `test_seges_safe_plan_views.py` | 47 | 3 | 3 |
| **Total T9** | | **3 nuevos** | **3** |

- **Neutralización** (decisión 141), con la batería de `pns_ai_mcp` (479 tests); copia previa en el scratchpad, F
  previstas escritas antes de ejecutarla, la batería solo si el archivo tenía el sha256 de R17 (`606fddf3…`) y
  sha256 comprobado al restaurar (`94fe7c26…`). Da exactamente las F previstas y 0 E; las líneas `ERROR` son solo
  las de sus F y la del resumen (decisión 152).

| N | Qué se quita | F previstas | F obtenidas | Log |
|---|---|---|---|---|
| N47 | vuelve el JS de R17 | 2 | 2 | `tests-20261129-215957.log` |

  - `test_no_reload_after_leaving`: «[HYPOTHESIS] Authorizations closed: 1 reloads from another menu, expected 0»;
  - `test_one_subscription_per_page`: «[HYPOTHESIS] opening Authorizations twice added 2 pns_safe_plan listeners,
    expected 1»;
  - `test_reloads_while_on_screen` (`[CHECK]`), en verde;
  - nada real ejecutado: ni recarga, ni servidor de bus, ni red.
- **Secretos en los logs:** no aplica; los tests no usan textos de prueba con secreto.
- **Línea base para T10:** tres módulos, `0 failed, 0 error(s) of 594 tests`, 19 omitidos, «RESULTADO: OK»
  (`tests-20261129-215016.log`); `seges_pruebas_3996`, `3 failed, 0 error(s) of 56 tests`
  (`tests-20261129-215611.log`): los 2 `[HYPOTHESIS]` de T10 y el `[SETUP]` de la 202. La batería de `pns_ai_mcp`
  sola tiene 479 tests.
- **Lint** (`python3 ~/.claude/hooks/odoo_lint.py --revisar pns_ai_mcp/`): 0 incidencias nuevas; 2 preexistentes en
  `tests/__init__.py`; el archivo nuevo, 0. El lint no revisa JS: con `awk`, las líneas nuevas del JS llegan a 80
  caracteres y ninguna lleva `%` (las 78, 87 y 94, del fabricante, pasan de 88 y no cambian). El aviso OWL005 del
  IDE en `onMounted` y `onWillUnmount` se deja (decisión 228).
- **Entorno:** comprobado antes y después. `odoo-dev 17 estado` igual (BD `lab_pns_ai_3996_17`,
  `CONF_HASH=c5c7138b608673bb`, no neutralizada; solo cambia el tiempo del contenedor web, que `actualizar` reinició)
  y `bd-lista` sin `test_…`. Huella de los `.py` de `seges_pruebas_3996`, `b5e46c60…`, igual antes y después. La BD
  del laboratorio queda con el código de T9 (decisión 227).
- **Registro:** en `docs/pendiente/parches_pns_ai.md`, la fila 47 (`F1-8`) de «Correcciones de la fase 1»,
  «Validado en el laboratorio» con `d7769a9` (decisión 226); las pendientes, desde el 48.
- **Commits** (los hace Sergio): `[FIX]` `d7769a9` («[FIX] pns_ai_mcp: parche 47 en la 17 (F1-8) (T9)»); `[ADD]`
  `117013c` («[ADD] pns_ai_mcp: tests de Seges del parche 47 en la 17 (T9)»); `[DOC]`, el de este registro.
- **Erratas** (como la 144; no se reescribe): la tabla de la sección 3 da «2 F» para el laboratorio tras T9; son 3,
  por el `[SETUP]` de `test_chat_before_odoo` (consecuencia de la 202).
- **Para el staging** (decisión 150; se actualiza `pns_ai_mcp`). Cómo detectar una recarga: en la consola del
  navegador, antes de cada aviso, `window.__segesT9 = 1`; después, `typeof window.__segesT9` da `"undefined"` si la
  página se ha recargado. Preparación: el usuario A, AI Administrator; el usuario B, con agente y proveedor real (o un
  segundo AI Administrator). El aviso: B pide a su agente una escritura que cree un plan (con proveedor) o cancela un
  plan pendiente desde Autorizaciones (sin proveedor):
  1. A en IA → Seguridad → Autorizaciones; B lanza el aviso: la lista de A se recarga y muestra el plan o su estado
     (el comportamiento del fabricante);
  2. A abre Autorizaciones, va a Contactos y empieza a editar un contacto sin guardar; B lanza el aviso: ni recarga
     ni aviso de salir, y el contacto sigue sin guardar (su registro de cambios no se mueve). Antes del parche, la
     página se recargaba y el contacto se guardaba solo;
  3. A entra y sale de Autorizaciones tres veces y vuelve a ella; B lanza el aviso: una sola recarga (en la pestaña
     Red, un solo documento `/web?reload=…`);
  4. A abre un plan desde la lista (su formulario); B lanza el aviso: el formulario se recarga;
  5. dos pestañas de A, una en Autorizaciones y otra en Ventas: solo se recarga la primera;
  6. con el Chatboo abierto, la tarjeta del plan sigue actualizándose (otro camino, `chatboo_app.js:468`, sin
     cambios);
  7. sin errores en la consola al abrir y cerrar Autorizaciones.
- **Para las tandas siguientes:**
  - el `unsubscribe` muerto de `chatboo_app.js:469-474` (decisión 85 de la fase 1): con la regla de los menores, solo
    se corrige si T10 toca ese archivo (T10 incluye `chatboo_app.js`); su suscripción a `pns_safe_plan` no recarga,
    pero se acumula igual que la de F1-8;
  - los 3 tests de T9 son `browser_js`: sin Chrome se omiten, y la batería de los tres módulos daría 25 omitidos (los
    19, los 3 de T6 y estos 3);
  - el objetivo del laboratorio al final de T10 sigue en 1 F, el `[SETUP]` de `test_chat_before_odoo` (decisión
    202).

## 16. T10a: parches 48 y 49 (F1-11 y F1-12)

- **Fecha:** 29/11/2026 (fase 1 de T10 y parte 1 de la fase 2) y 30/11/2026 (neutralización N49 y parte 2). Partida:
  HEAD `df7228c` («[DOC] pns_ai 17: registro de la tanda T9 (parche 47) (fase 2)»), sin cambios locales. Los 7 JS de
  T10, `record_marks.py` y `safe_plan_describe.py` siguen como en R17 (`git diff --stat 3aac623`);
  `chatboo_session.py`, `chatboo.py` y `safe_operation.py` los tocaron T1 a T8.
- **Fase 1 de T10** (solo lectura, 29/11/2026). Las citas del core son del contenedor del laboratorio
  (`/usr/lib/python3/dist-packages/odoo`, Odoo 17.0-20260908); las del módulo, de HEAD. Sin diff de la 14: son
  correcciones de la fase 1 de la 17 (fase 1, secciones 5, 7 y 8):
  - **por qué se parte T10 (decisión 229):** el punto de partida de F1-9 y F1-10 (fase 1, `:1062-1072`: que el
    contenido del asistente no lleve los `id`, las clases ni los `data-*` de los mandos) choca con que los mandos
    legítimos los escribe el servidor en la misma cadena que el modelo: `o_ai_namelink`
    (`pns_ai_mcp/utils/relaxaicode_render_columns.py:311-316`), `o_ai_cell_copy` con `data-copy-text`
    (`relaxaicode_render_geo.py:124-125`) y `o_ai_svg_card` con `data-ai-card` (`relaxaicode_render_cards.py:271-287`).
    La respuesta final mezcla la prosa del modelo y los bloques de las herramientas (`engine_direct_delivery.py:74-96`;
    `_formatContent` acepta HTML crudo, `chatboo_formatters.js:1120-1128`) y todo se pinta con `ChatbooHtmlRenderer`
    a través de `sanitizeHtml` (`chatboo_app.js:100-131`; `chatboo_app.xml:223` y `:340`). Quitar esos marcadores en
    el saneador (lo que pide T2b) rompería las tarjetas, los botones de copiar y las marcas de filas legítimas; el
    diseño de F1-10 queda para T10b (decisión 235). El servidor (F1-11 y F1-12) tiene el diseño cerrado y riesgo bajo;
  - **F1-11 en el servidor:** `/chatboo/stream` (`auth='user'`, `pns_ai_chatboo/controllers/chatboo.py:846`) llama a
    `session.remember_marks(data.get('refs'))` (`:894`) con la sesión del usuario (`_own_session`, `:120-127`);
    `remember_marks` (`models/chatboo_session.py:1489-1498` antes de T10a) guarda lo que devuelve `clean_marks`, que
    solo mira el tipo (`pns_ai_mcp/utils/record_marks.py:34-61`). Además, `drop_unverified_record_links` deja pasar
    cualquier `<a class="o_ai_namelink">` (`record_linkify.py:111-114`). La corrección filtra en `remember_marks` por
    existencia, ACL y reglas, con `check_access_rights` (`odoo/models.py:4139`), `exists()` (`:5620`) y
    `_filter_access_rules` (`:4186-4210`, SQL; en `su` devuelve todo, de ahí `env(su=False)`). No se filtra por el
    conjunto de datos del turno: `narrow_rows` acepta a propósito marcas que ya no están en él
    (`record_marks.py:105-110`);
  - **F1-12, con el segundo camino:** `_names_for` lee en `sudo` (`controllers/safe_plan_describe.py:82-91`) y, en un
    Many2one, `_describe_value` llama antes a `placed_label` (`:137-143`), que también lee en `sudo`, con la dirección
    (`utils/record_label.py:47`). Corregir solo `_names_for` dejaba abierto ese camino. Opción (a) (decisión 231): la
    comprobación va en `safe_plan_describe.py`, antes de `placed_label`; `record_label.py` no se toca;
  - **menores** (regla de los menores, decisiones 85, 86, 88 y 111; fase 1, `:1186-1197`): en T10a entra el de los
    chips sin adjunto (`_claim_turn_file_chips`, `chatboo_session.py:470-502`), dentro del 48 (decisión 232); los de
    `chatboo_app.js` (`unsubscribe` muerto, `esc` de reserva y `chatboo_provider_id`), con F1-9 en T10b si se toca ese
    archivo (decisión 235); fuera, como inventario: F1-1, F1-3, F1-4 (decisión 115), F1-5, el `name_get()` de
    `record_label.py:35` (no se toca, decisión 231), el `localStorage` de los otros 4 JS y X14 (`chatboo_app.xml`).
    Las notas de PNS-84, al staging. El destino final de lo que queda fuera se decide en T10b (decisión 235).
- **Paso 0 de la parte 1** (solo lectura): HEAD `df7228c`, árbol limpio; huella del laboratorio `b5e46c60…`;
  `odoo-dev 17 estado` (BD `lab_pns_ai_3996_17`, `CONF_HASH=c5c7138b608673bb`, no neutralizada) y `bd-lista` sin
  `test_…`. Las cuatro comprobaciones, sin contradicciones con el diseño:
  - a: `remember_marks` corre como el usuario: la sesión sale de `request.env` (`_own_session` o `Session.create`,
    `chatboo.py:885-888`), sin `sudo` ni `update_env` entre `:856` y `:894`; `self.env(su=False)` conserva el `uid`;
  - b: el `env` que llega a `describe_safe_plan` es el del usuario del plan, con `su=False`: por HTTP MCP,
    `get_env_for_operation` devuelve `request.env(user=request.mcp_user_id)` (`controllers/controller_helpers.py`,
    `:115-138`; con `user=`, `Environment.__call__` pone `su=False`, `odoo/api.py`); en el Chatboo, el hilo abre
    `api.Environment(cr, uid, context)` con el `uid` del que pregunta (`pns_ai_chatboo/models/chatboo_job.py:186` y
    `:206`), el motor usa ese `env` (`chatboo_async_request.py:394-420`) y `DummyController` lo devuelve tal cual
    (`pns_ai_mcp/utils/engine_tool_run.py:21-26` y `:362-367`). El plan se guarda con `user_id = env.uid`
    (`safe_plan.py:276-277`): `env(su=False)` es el usuario que mira la tarjeta. Nota: los AI Administrators que ven
    el plan en Autorizaciones leen la descripción ya escrita con los permisos del dueño;
  - c: emisores de chips de los cinco llamadores de `_claim_turn_file_chips` (`chatboo_async_request.py:1096` y
    `:1250`; `chatboo_session.py:424`, `:468` y `:578`): adjuntos (`persist_turn_file` →
    `/pns_ai_mcp/session_file/<id>…`, `session_download.py:86-98`; SVG, `svg_download.py:441`), por la rama del
    adjunto; exportación sin persistir, `'url': '#'` (`artifact_export.py:245-250`); exportación pendiente, sin
    `url` (`:217-225`); `download_chip` de `fetch_url` y `api_call`, el chip persistido (`safe_plan_http.py:101-113` y
    `:151-162`). Los `'url'` de `session_download.py:661`, `:714` y `:733` son de los diccionarios `_binary`, que
    se persisten después. Ninguno legítimo lo rechaza `_seges_chip_url_ok`;
  - d: `ack_record_card.py:52` (`safe_plan_ack.py:45-55` → `record_card`): la tarjeta es del registro que el plan
    acaba de crear o copiar, pero `placed_label` (`sudo`) se llama sobre sus Many2one, que pueden apuntar a registros
    que el usuario no puede leer. No siempre es legible: no se amplía (decisión 231) y queda como resto (decisión 236).

| Efecto | Dónde | Tratamiento |
|---|---|---|
| Datos | usuario, compañía B, parámetro y partners del test | en el cursor del test; sin `rollback` ni `commit` |
| Red, proveedor, hilos, bus y navegador | ninguno | — |
| Cursores propios | ninguno | — |
| `mock` | ninguno | la 182 no aplica |

- **Archivos:**
  - código (2): `pns_ai_chatboo/models/chatboo_session.py` (48) y `pns_ai_mcp/controllers/safe_plan_describe.py` (49);
  - tests (4): `pns_ai_chatboo/tests/test_seges_chatboo_marks.py` y `pns_ai_mcp/tests/test_seges_safe_plan_describe.py`
    (nuevos), y los dos `tests/__init__.py`, con el bloque de T10a al final.

| Archivo | Líneas | sha256 |
|---|---|---|
| `.../models/chatboo_session.py` | 2285 | `0370e8b0e9bbf8d70fbf78abc6a41bc10dc9cfd19da5dfcda46ca90c6fc11ced` |
| `.../controllers/safe_plan_describe.py` | 427 | `26bc6d0743c7495dc1406a02287321706892479964bb33fe58e794d2abf4f229` |
| `.../tests/test_seges_chatboo_marks.py` | 175 | `e96983515ff9f34999482ee9bcf4a8e0468af4e265b524fa1b8b3f092a40af1d` |
| `.../test_seges_safe_plan_describe.py` | 122 | `5948f884bf74a5dc7e9eb60c6475f48e90210c38eef17ba8761db86266e35fea` |
| `pns_ai_chatboo/tests/__init__.py` | 28 | `a9fa80380f57f5a10a46f25bce46f1d4661b76e2d792fe0823b2d5c1e58895b7` |
| `pns_ai_mcp/tests/__init__.py` | 78 | `5dda416e32fd0ab961e810edb9e27da598de21897c187256251af098af2e8977` |

- **Cambios en el código** (sin diff de la 14; líneas nuevas de hasta 88 caracteres, sin operador `%`):
  - 48, `chatboo_session.py` (4 marcadores): `remember_marks` filtra lo que devuelve `clean_marks` con
    `_seges_readable_marks`, nuevo: con `self.env(su=False)`, descarta los modelos que no están en el registro, los
    abstractos y los transitorios, los que no pasan el ACL de lectura y los ids que no existen o que ocultan las
    reglas (`exists()._filter_access_rules('read')`); conserva el orden. En `_claim_turn_file_chips`, un chip sin
    adjunto solo se queda si `_seges_chip_url_ok` (nuevo, `staticmethod`) acepta su URL: `'#'`, vacía o una ruta de
    este servidor (empieza por `/`, no por `//` y sin `\`). El marcador interior va en dos líneas (como la 187);
  - 49, `safe_plan_describe.py` (3 marcadores): `_seges_readable_ids`, nuevo, da los ids que existen y el usuario
    puede leer (con `env(su=False)`; sin `except`, decisión 238); `_names_for` lee solo esos, sin `sudo`, y escribe
    `#id` para los demás, también los que no existen (decisión 233); su docstring se corrige; en el Many2one,
    `placed_label` solo se llama si el id es legible; si no, `_names_for` da `#id`. La línea `return '«%s»' % (` es
    del fabricante y no cambia.
- **Cambios en los tests** (etiqueta `seges_t10`; sin `cr.rollback()` ni `cr.commit()` sobre el cursor del test, sin
  `assertRaises` con tupla y sin `mock`):
  - `test_seges_chatboo_marks.py`: `TestSegesChatbooMarks` (`TransactionCase`), 6 casos. `user_u`, interno, solo en
    la compañía principal; un `ir.config_parameter` (oculto por ACL), un partner legible y otro de una compañía B
    (oculto por la regla `base.res_partner_rule`). Casos: `test_t3_marks_checked_on_save` (copiado de T3 del
    laboratorio, decisión 117: ACL, inexistente y legible); `test_marks_none_keeps_marks` (`[CHECK]`);
    `test_marks_unknown_model_dropped`; `test_marks_rule_hidden_record_dropped`; `test_chip_pending_export_kept`
    (`[CHECK]`: `'#'` y la pendiente sin `url`); `test_chip_foreign_url_dropped` (`https:`, `javascript:`, `//` y
    `/\`, con `/web/image/1` como control);
  - `test_seges_safe_plan_describe.py`: `TestSegesSafePlanDescribe` (`TransactionCase`), 4 casos, con el `env` de
    `user_u`: `test_names_for_readable_shows_name` (`[CHECK]`); `test_names_for_unreadable_shows_id` (partner
    oculto, id inexistente y parámetro); `test_targets_unreadable_by_id` (destino de un `write`);
    `test_many2one_unreadable_no_address` (`parent_id` oculto: ni nombre ni dirección);
  - cada fallo empieza por su etiqueta (`[HYPOTHESIS]`, `[CHECK]` o `[SETUP]`).
- **`odoo-dev 17 actualizar pns_ai_chatboo,pns_ai_mcp`** (decisión 234; log `actualizar-20261129-233217.log`):
  «RESULTADO: OK», 0 bloqueantes y 0 `ERROR`. Los cinco WARNING del fabricante de siempre (etiquetas repetidas en
  `ai.log` y `ai.trusted.action`, y «skip retired unlink»). El servidor web se reinicia.
- **Baterías** (desde el laboratorio):
  - tres módulos, primera ejecución (log `tests-20261129-233334.log`): `2 failed … of 604 tests`,
    `test_targets_unreadable_by_id` y `test_many2one_unreadable_no_address`: `describe_safe_plan` devuelve una lista
    de líneas y el test buscaba `#295` como elemento (la salida ya mostraba `on «#295»` y
    `Related Company: «#295»`). Los dos casos unen las líneas antes de comprobar y el docstring lo dice; el código no
    cambia (decisión 237);
  - tres módulos (log `tests-20261129-233935.log`): `0 failed, 0 error(s) of 604 tests`, «RESULTADO: OK», 0
    `ERROR`. Omitidos (19): los mismos de T9 (`diff`). Por módulo: `pns_base` 1, `pns_ai_mcp` 483 y
    `pns_ai_chatboo` 120;
  - `seges_pruebas_3996` (log `tests-20261129-234456.log`): `2 failed, 0 error(s) of 56 tests`
    (`test_chat_before_odoo`, en `[SETUP]`, y `test_t2b_no_chat_controls`), con los mismos mensajes que en T9
    (`tests-20261129-215611.log`; la única línea distinta es la aserción de T3, que ya no sale):
    `TestMarks17.test_t3_marks_checked_on_save`, en verde.
- **Por archivo:**

| Archivo | Parche | Casos de T10a | Verdes |
|---|---|---|---|
| `test_seges_chatboo_marks.py` | 48 | 6 (1 copiado y 5 nuevos) | 6 |
| `test_seges_safe_plan_describe.py` | 49 | 4 | 4 |
| **Total T10a** | | **10 nuevos** | **10** |

- **Neutralizaciones** (decisión 141), con la batería del módulo de cada parche; copia previa en el scratchpad, F
  previstas escritas antes de ejecutar ninguna, la batería solo si el archivo tenía el sha256 neutralizado y sha256
  comprobado al restaurar. Dan exactamente las F previstas y 0 E; las líneas `ERROR` son solo las de sus F y la del
  resumen (decisión 152).

| N | Qué se quita | Batería | F previstas | F obtenidas | Log |
|---|---|---|---|---|---|
| N48 | `chatboo_session.py` de T9 (`4fea3b7d…`) | `pns_ai_chatboo` (120) | 4 | 4 | `tests-20261129-234801.log` |
| N49 | `safe_plan_describe.py` de R17 (`5c57c9ff…`) | `pns_ai_mcp` (483) | 3 | 3 | `tests-20261129-235050.log` |

  - N48: `test_t3_marks_checked_on_save`, `test_marks_unknown_model_dropped`, `test_marks_rule_hidden_record_dropped`
    y `test_chip_foreign_url_dropped`; en verde, los `[CHECK]` `test_marks_none_keeps_marks` y
    `test_chip_pending_export_kept`. Restaurado: `0370e8b0…`;
  - N49: `test_names_for_unreadable_shows_id` («('seges_t10 describe hidden partner',
    'seges_t10.describe.unreadable') != ('#295, #100295', '#39')»), `test_targets_unreadable_by_id` (la tarjeta dice
    «on «seges_t10 describe hidden partner»») y `test_many2one_unreadable_no_address` («Related Company: «seges_t10
    describe hidde…»»); en verde, el `[CHECK]` `test_names_for_readable_shows_name`. Restaurado: `26bc6d07…`;
  - nada real ejecutado: ni proveedor, ni red, ni bus.
- **Secretos en los logs:** no aplica; los tests no usan textos de prueba con secreto.
- **Línea base para T10b:** tres módulos, `0 failed, 0 error(s) of 604 tests`, 19 omitidos, «RESULTADO: OK»
  (`tests-20261129-233935.log`); `seges_pruebas_3996`, `2 failed, 0 error(s) of 56 tests`
  (`tests-20261129-234456.log`): `test_t2b_no_chat_controls` y el `[SETUP]` de la 202. `pns_ai_mcp` sola, 483 tests;
  `pns_ai_chatboo` sola, 120.
- **Lint** (`python3 ~/.claude/hooks/odoo_lint.py --revisar`): `pns_ai_chatboo/`, 0 incidencias nuevas y 178
  preexistentes; `pns_ai_mcp/`, 0 nuevas y 55 preexistentes; los dos archivos nuevos, 0. El hook rechazó en la
  primera versión un `except Exception` en `_seges_readable_ids` (W0718), que se quitó (decisión 238).
- **Entorno:** comprobado antes y después. `odoo-dev 17 estado` igual (BD `lab_pns_ai_3996_17`,
  `CONF_HASH=c5c7138b608673bb`, no neutralizada; solo cambia el tiempo del contenedor web, que `actualizar` reinició)
  y `bd-lista` sin `test_…`. Huella de los `.py` de `seges_pruebas_3996`, `b5e46c60…`, igual antes y después. La BD
  del laboratorio queda con el código de T10a (decisión 234).
- **Registro:** en `docs/pendiente/parches_pns_ai.md`, las filas 48 (`F1-11`, `1d4956c`) y 49 (`F1-12`, `5c1ec57`) de
  «Correcciones de la fase 1», «Validado en el laboratorio»; pendientes, el 50 (F1-9) y el 51 (F1-10), en T10b.
- **Commits** (los hace Sergio): `[FIX]` `5c1ec57` («[FIX] pns_ai_chatboo, pns_ai_mcp: parches 48 y 49 en la 17
  (F1-11, F1-12) (T10a)»), que solo lleva `safe_plan_describe.py` (parche 49); `[ADD]` `1d4956c` («[ADD]
  pns_ai_chatboo, pns_ai_mcp: tests de Seges de los parches 48 y 49 en la 17 (T10a)»), con los 4 archivos de tests
  y `chatboo_session.py` (código del parche 48). El árbol de HEAD es el correcto y los commits no se rehacen
  (decisión 239, como la 139): el registro apunta, para cada parche, al commit que contiene su código. `[DOC]`, el
  de este registro.
- **Erratas** (como la 144; no se reescribe):
  - la fila T10 de la sección 3 da «10 u 11» archivos y «0 F»: T10 se parte (decisión 229), T10a toca 2 archivos de
    código y el laboratorio termina como mínimo en 1 F, el `[SETUP]` de la 202 (sección 12); tras T10a, 2 F;
  - F1-12 en la fase 1 (sección 5, `:835-848`; sección 8, `:1176-1178`) no recogía el camino de `placed_label`
    (`safe_plan_describe.py:137-143` → `record_label.py:47`).
- **Para el staging** (decisión 150; se actualizan `pns_ai_chatboo` y `pns_ai_mcp`):
  1. marcar filas de una tabla real del asistente y dar una orden: la respuesta usa esos registros (el comportamiento
     del fabricante);
  2. en las herramientas del navegador, cambiar el `href` de un `a.o_ai_namelink` de una tabla a un
     `ir.config_parameter` y a un id que no existe, marcar la fila y enviar una orden: la marca no llega al motor
     (la respuesta no trata ese registro como el marcado);
  3. un usuario solo en la compañía A pide, con proveedor real (decisión 122), un plan que ponga `parent_id` a un
     partner de la compañía B por su id: la tarjeta muestra «#id», sin el nombre ni la dirección.
- **Para las tandas siguientes:**
  - T10b: F1-9 y F1-10 (50 y 51, el 51 solo si lleva código), con D3, D6 y D8 por decidir al empezar (decisión 235);
  - el resto de la 236: `ack_record_card.py:52`, al cerrar la fase 2, con prioridad;
  - la nota de 0.b: los AI Administrators leen en Autorizaciones la descripción escrita con los permisos del dueño
    del plan.

## 17. T10b: parches 50 y 51 (F1-9 y ack_record_card)

- **Fecha:** 30/11/2026 (lectura previa, parte 1 y parte 2). Partida: HEAD `a2135b5` («[DOC] pns_ai 17: registro de la
  tanda T10a (parches 48 y 49) (fase 2)»), sin cambios locales. Los 3 JS de T10b y `ack_record_card.py` seguían como
  en R17 (`git diff 3aac623`).
- **Lectura previa** (solo lectura; decisiones 240 a 247). Las citas del core son del contenedor del laboratorio
  (`/usr/lib/python3/dist-packages/odoo`); las del módulo, de `a2135b5`:
  - **qué hace cada mando falso** (lo escribe el servidor en la misma cadena que el modelo y el cliente lo activa por
    delegación):
    - `o_ai_svg_card` de tipo `form`: el clic en `.o_ai_form_card_open` (`chatboo_svg_cards.js:333-351`) lanza
      `chatboo-open-form` → `_openFormCard` (`chatboo_app.js:2826-2870`) → `/chatboo/open-form` (`auth='user'`,
      `controllers/chatboo.py:783-798`) → `form_action` (`utils/form_draft.py:92-153`), sin `sudo`: solo una
      `ir.actions.act_window` (`:43-47`); con `res_id`, pide `write` y abre el registro sin valores (`:119-124`); sin
      él, pide `create` y prellena como `default_*` los escalares visibles y editables (`:126-153`; un Many2one, solo
      legible, `:71-78`); el `context` de la acción pasa tal cual (`:116-117`). No escribe: escribir exige el
      «Guardar» del usuario (o un botón de la cabecera) en un diálogo de Odoo, sin la tarjeta del plan. Es el diseño
      del fabricante: la tarjeta legítima tampoco pasa por `safe_plan` y sus valores ya salen de datos externos
      (`ai/skills/system/bill_draft.py:149-176`); la falsa añade la elección de la acción, el modelo y el `res_id`;
    - `o_ai_cell_copy`: copia `data-copy-text`, no el texto visible (`chatboo_charts.js:3503-3535`), dentro del chat
      (`:3520`); sin servidor;
    - `a.o_ai_namelink`: el clic en el enlace lo abre en otra pestaña (`_refLinkHandler`, `chatboo_app.js:2799-2821`),
      con los permisos del usuario; el clic en la fila lo marca (`chatboo_row_marks.js:17-41`, `:59-76`, `:110`) y el
      48 ya filtra en el servidor; queda un sujeto legible distinto del que se ve, con una etiqueta del modelo, y
      cualquier escritura pasa por la tarjeta del plan (el 49);
    - conclusión: ningún mando falso lleva por sí solo a una escritura ni a una acción de Odoo con datos del modelo;
  - **el resto de los manejadores** que actúan sobre nodos del mensaje:

| Manejador | Cita | Peor efecto |
|---|---|---|
| Cualquier `a[href]` | `chatboo_app.js:2808-2818` | abre `https:` o una ruta propia en otra pestaña, como un enlace |
| Visor PDF | `chatboo_pdf_viewer.js:56-70`, `:126-135` | pdf.js pide por GET una URL del mismo origen |
| Visor de imagen (pns_base) | `pns_image_viewer.js:50-69` | muestra la imagen; ampliada, solo del mismo origen |
| SVG `link`, `clock`, `fact` | `chatboo_svg_cards.js:292-316`, `:353-381` | banner con `safeHref` o SVG propio |
| Tablas `data-ai-dataset` | `chatboo_charts.js`, `chatboo_dashboard.js:562-680` | datos del modelo; controles locales |
| Botón de lienzo | `chatboo_charts.js:3196-3240`, `:3070-3076` | dataset al proveedor de diseño tras un clic |
| `data-msg-index` del lienzo | `chatboo_charts.js:2922-2924` | `closest` puede dar con uno del modelo; menor |
| TTS | `chatboo_tts.js:294-310`, `:395` | lee el texto en voz alta |
| `pns_verif_` y `pns_choice_` por `id` | `chatboo_app.js:1867`, `:1897`, `:1969`; `chatboo_choice_list.js:17` | F1-9 |
| `pns_ctx_stats` por `id` | `chatboo_app.js:2466` | borra el nodo falso y no el modal anterior; sin efecto |
| `o_chatboo_persistent_overlay` por `id` | `chatboo_app.js:812`, `:2132`, `:2857`, `:4119` | el real va antes |

  - **capas** (F1-9): `ChatbooApp` solo se monta en el overlay (`chatboo_overlay.js:87` y `:302`;
    `chatboo_overlay.xml:6-10`), que es `position:fixed` con `z-index:1039` (`chatboo_overlay.js:169-178`). La
    tarjeta y la lista de elección van a `body` (`chatboo_app.js:2131`; `chatboo_choice_list.js:140`) con
    `z-index:20000` (`chatboo_app.js:1982`; `chatboo_choice_list.js:23`). Nada del mensaje sale del contexto de 1039:
    por lectura, el contenido no puede ponerse encima de la tarjeta real (decisión 247);
  - **overflow:** la burbuja no recorta (`chatboo_app.css:142-146`); recorta la lista de mensajes (`overflow-y:auto`,
    `chatboo_app.xml:69`; `overflow-x:hidden` y `position:relative`, `chatboo_dashboard.css:25-30`). `absolute`,
    `transform` y márgenes negativos quedan dentro de la lista; `position:fixed` se escapa y tapa la cabecera y el
    campo de escribir del chat, y la barra de Odoo, pero no las tarjetas ni los modales de Odoo (1050);
  - **`transform` y similares** (`filter`, `clip-path`, `will-change`, `contain`, `isolation`, `mix-blend-mode`,
    `backdrop-filter`): crean contexto de apilamiento o bloque contenedor; encierran, no liberan. No van a
    `_SEGES_LAYER_PROPS`. El HTML del servidor no usa `position`, `z-index` ni `pointer-events` en `style` ni escribe
    `id=` (los `fixed` de `chatboo_canvas.py` son de páginas aparte);
  - **los menores de `chatboo_app.js`** (decisión 242): el `unsubscribe` muerto (`:466-474`) no se puede arreglar con
    un cambio mínimo (en la 17, `subscribe` envuelve el callback y no hay `unsubscribe`, `bus_service.js:232-236`) y
    no tiene efecto; el `esc` de reserva (`:2338-2341`) es código muerto (`chatboo_context_stats.js` se carga antes,
    `__manifest__.py:51` y `:53`); `chatboo_provider_id` (`:743`, `:784`, `:786`) se comparte entre usuarios del
    navegador;
  - **la 236:** el core ya enseña el nombre de un Many2one no legible a quien lee el registro (`fields.py:3149`,
    `value.sudo().display_name`); `placed_label` añade la dirección. Un archivo, unas 10 líneas y un test nuevo; la
    trampa: sin `value.display_name` de un registro no legible, que lanzaría `AccessError` fuera del `try` y
    `_ack_card` perdería la tarjeta entera (`safe_plan_ack.py:49-55`).
- **Paso 0 de la parte 1** (solo lectura): HEAD `a2135b5`, árbol limpio; huella del laboratorio `b5e46c60…`;
  `odoo-dev 17 estado` (BD `lab_pns_ai_3996_17`, `CONF_HASH=c5c7138b608673bb`, no neutralizada) y `bd-lista` sin
  `test_…`. Sin contradicciones con el diseño:
  - a: `record_card` recibe el `env` de `attach_verification_chat_hints`. `_resolve_confirm` pasa
    `env1 = api.Environment(cr1, confirmed_uid, context)` (`safe_operation.py:702`, usado en `:744`), sin `sudo`, con
    `confirmed_uid = self.env.uid` (`:688`); `_resolve_execute` pasa `self.env` (`:853`, `:873`, `:883`, `:898` y
    `:923`), en `sudo` porque la ruta busca el plan con `sudo()` (`controllers/verification_ui.py:24-26`), con el `uid`
    de la petición y solo para el dueño (`:29`). `env(su=False)` es el usuario que hizo la operación; desde
    Autorizaciones, el AI Administrator que confirma (decisión 253);
  - b: ningún código del cliente busca por `id` un nodo del HTML saneado: los `getElementById` y `[id^=…]` son de
    nodos del propio cliente; no hay `querySelector('#…')`, `aria-labelledby`, `aria-describedby` ni `url(#…)` en los JS
    del Chatboo ni en los de pns_base; el servidor no escribe `id=` en el HTML del chat (solo `data-ai-dashboard-id`,
    `relaxaicode_render_groups.py:115`); los `id` de `customer_360.py` y `pipeline.py` son de páginas aparte
    (`page_url`); el Markdown del cliente no genera `id`;
  - c: `chatboo_provider_id` en `:743`, `:784` y `:786`; `session` importado en `:14`; `session.uid` lo pone
    `session_info` (`addons/web/models/ir_http.py:91`) y `@web/session` es `odoo.__session_info__`.

| Efecto | Dónde | Tratamiento |
|---|---|---|
| Datos | usuario, partners, cuentas y una regla global (test del 51) | en el cursor del test, sin `commit` |
| Navegador | `browser_js` del 50: nodos en `body` que el test quita al acabar | página `/web` de cada test |
| Red, proveedor, hilos y bus | ninguno (`chatboo-auth-cue`: el systray lee del servidor del test) | — |
| Cursores propios | ninguno | — |
| `mock` | ninguno | la 182 no aplica |

- **Archivos:**
  - código (4): `pns_ai_chatboo/static/src/js/chatboo_formatters.js`, `chatboo_app.js` y `chatboo_choice_list.js`
    (50), y `pns_ai_mcp/utils/ack_record_card.py` (51);
  - tests (4): `pns_ai_chatboo/tests/test_seges_chatboo_sanitizer.py` y `pns_ai_mcp/tests/test_seges_ack_record_card.py`
    (nuevos), y los dos `tests/__init__.py`, con el bloque de T10b al final.

| Archivo | Líneas | sha256 |
|---|---|---|
| `.../js/chatboo_formatters.js` | 1221 | `2717b835b78156b829304e78a8925ca2a7602ab22b0ad0a5a1adb21a71f33f1c` |
| `.../js/chatboo_app.js` | 4634 | `e30d5327469bb723bda54763a423583744366e02fa7e3e6a7e54c12f30349109` |
| `.../js/chatboo_choice_list.js` | 149 | `c9a6ca67be3b98694c45f6a361c54f8503b9e77469dcf685ac5d041699f18d07` |
| `.../utils/ack_record_card.py` | 168 | `2d2862f4b37f76143d1c73906eb868d7288cf9545d1199be7a4c9a8ac9364233` |
| `.../test_seges_chatboo_sanitizer.py` | 365 | `d7cbec698fbbd7329ad6fdcd0a2957390cb9c91a24f0d85800cccee7c5bb10ff` |
| `.../test_seges_ack_record_card.py` | 123 | `311ce59ea9a78e6a2266e7987ee4661d465078c8646e4ea4fac9f1739ae3aae9` |
| `pns_ai_chatboo/tests/__init__.py` | 31 | `c47a5c886894b5dab2527f347829d314a3095f58207b7966cd3e0516828e5ba8` |
| `pns_ai_mcp/tests/__init__.py` | 81 | `bdb54bb474b5a04c01044eb3eb991cb1636253869ba0db05ec75050c0ef3b1cc` |

- **Cambios en el código** (sin diff de la 14; líneas nuevas de hasta 88 caracteres, contadas en caracteres; sin
  operador `%`):
  - 50, `chatboo_formatters.js` (3 marcadores): `id` sale de `_ALLOWED_ATTRS`; `_segesDropLayer`, nuevo, se llama al
    final de `_cleanAttributes` y, con el `style` del propio elemento (CSSOM del documento inerte), quita `position`
    si vale `fixed`, `sticky` o `-webkit-sticky`, y `z-index` y `pointer-events`; solo reescribe el `style` si había
    alguna y lo quita si queda vacío (`_SEGES_LAYER_PROPS` y `_SEGES_LAYER_POSITION_RE`);
  - 50, `chatboo_app.js` (8 marcadores, 4 de ellos «robustez», decisión 248): `_segesBodyCard`, nuevo, busca entre
    los hijos directos de `body`; lo usan `_dropSafePlanCard` y `_showVerificationUI`; `_heldCardIds` consulta
    `'body > [id^="pns_verif_"]'`; el `esc` de reserva escapa también `"` y `'`; `_segesProviderKey`, nuevo, da
    `"chatboo_provider_id_" + session.uid`, que usan `_loadProviders` (que antes borra la clave antigua) y
    `_selectProvider`;
  - 50, `chatboo_choice_list.js` (1 marcador): `show` busca `pns_choice_<id>` solo entre los hijos directos de
    `body`;
  - 51, `ack_record_card.py` (2 marcadores; el interior, en dos líneas): `_seges_readable`, nuevo, dice si el
    registro existe y el usuario lo puede leer (`env(su=False)`, `check_access_rights` y `_filter_access_rules`); en un
    Many2one, `_value_text` devuelve `#id` si no es legible y solo entonces evita `placed_label` y `display_name`.
    Durante la edición, el hook de lint rechazó un formato con `%` (UP031) y quedó `f'#{value.id}'`, como en el 49.
- **Cambios en los tests** (etiqueta `seges_t10`; sin `cr.rollback()` ni `cr.commit()` sobre el cursor del test, sin
  `assertRaises` con tupla y sin `mock`):
  - `test_seges_chatboo_sanitizer.py`: `TestSegesChatbooSanitizer` (`HttpCase`, `browser_js`), 6 casos:
    `test_t1_rules_hold` y `test_t2a_idempotent_and_live` (copiados del laboratorio, `[CHECK]`, decisiones 117 y 251);
    `test_t2b_no_chat_controls` (los dos `id` y el `[id]` genérico de la 250; una línea explica la 240);
    `test_layer_style_dropped` (`fixed`, `fixed !important`, `sticky`, `z-index` y `pointer-events` fuera; `color`,
    `relative` y `absolute` intactos; idempotente); `test_server_controls_kept` (`[CHECK]`: los tres marcadores, con
    el HTML que escribe el servidor, `relaxaicode_render_cards.py:154-156` y `:269-273`,
    `relaxaicode_render_geo.py:121-129` y `relaxaicode_render_columns.py:311-317`);
    `test_card_found_next_to_fake_id` (sin turno real: con un `id` falso dentro de un nodo que hace de burbuja,
    `_showVerificationUI` pinta la real y le da el token, `_heldCardIds` da solo su id, `_dropSafePlanCard` quita la
    real y no la falsa, y `ChatbooChoiceList.show` pinta la lista; los métodos se llaman con un `this` vacío porque
    pintar no lo usa);
  - `test_seges_ack_record_card.py`: `TestSegesAckRecordCard` (`TransactionCase`), 3 casos (decisión 252):
    `test_unreadable_holder_by_id_execute_env` (env en `sudo` con el `uid` del usuario, el de `_resolve_execute`) y
    `test_unreadable_holder_card_kept_confirm_env` (env del usuario sin `sudo`, el de `_resolve_confirm`): la tarjeta
    sale, con `#id` y sin el nombre ni la dirección; `test_readable_holder_placed_label` (`[CHECK]`);
  - cada fallo empieza por su etiqueta (`[HYPOTHESIS]`, `[CHECK]` o `[SETUP]`).
- **`odoo-dev 17 actualizar pns_ai_chatboo,pns_ai_mcp`** (decisión 246; log `actualizar-20261130-004534.log`):
  «RESULTADO: OK», 0 bloqueantes y 0 `ERROR`. Los cinco WARNING del fabricante de siempre. El servidor web se reinicia.
- **Baterías** (desde el laboratorio):
  - tres módulos, primera ejecución (log `tests-20261130-004652.log`): `1 failed … of 613`,
    `test_card_found_next_to_fake_id` en `[SETUP]` («ChatbooApp or ChatbooChoiceList not loaded in /web»): el test
    leía `.default` y el transpilador de la 17 guarda la exportación en `Symbol.for("default")`. Se corrige el test; el
    código no cambia (decisión 249);
  - tres módulos (log `tests-20261130-005146.log`): `0 failed, 0 error(s) of 613 tests`, «RESULTADO: OK», 0 `ERROR`.
    Omitidos (19): los mismos de T10a. Por módulo: `pns_base` 1, `pns_ai_mcp` 486 y `pns_ai_chatboo` 126;
  - `seges_pruebas_3996` (log `tests-20261130-005801.log`): `2 failed, 0 error(s) of 56 tests`
    (`test_chat_before_odoo`, en `[SETUP]`, y `test_t2b_no_chat_controls`). En T2b ya no salen los dos `id`; quedan los
    tres marcadores del servidor: `.o_ai_svg_card[data-ai-card]`, `.o_ai_cell_copy` y `a.o_ai_namelink` (decisiones 240
    y 245).
- **Por archivo:**

| Archivo | Parche | Casos de T10b | Verdes |
|---|---|---|---|
| `test_seges_chatboo_sanitizer.py` | 50 | 6 (2 copiados, T2b adaptado y 3 nuevos) | 6 |
| `test_seges_ack_record_card.py` | 51 | 3 | 3 |
| **Total T10b** | | **9 nuevos** | **9** |

- **Neutralizaciones** (decisión 141), con la batería del módulo de cada parche; copia previa en el scratchpad, F
  previstas escritas antes de ejecutar ninguna, la batería solo si los archivos tenían el sha256 de R17 y sha256
  comprobado al restaurar. Dan exactamente las F previstas y 0 E; las líneas `ERROR` son solo las de sus F (en N50,
  también la del navegador de cada F) y la del resumen (decisión 152). Logs: `tests-20261130-010140.log` (N50) y
  `tests-20261130-010529.log` (N51).

| N | Qué se quita | Batería | F previstas | F obtenidas | Log |
|---|---|---|---|---|---|
| N50 | 3 JS de R17 (`7ecec15c…`, `e97d8ac0…`, `bc522010…`) | `pns_ai_chatboo` (126) | 3 | 3 | `…-010140.log` |
| N51 | `ack_record_card.py` de R17 (`18544daf…`) | `pns_ai_mcp` (486) | 2 | 2 | `…-010529.log` |

  - N50: `test_t2b_no_chat_controls` (los tres casos), `test_layer_style_dropped` (`fixed` y `fixed !important` se
    quedan) y `test_card_found_next_to_fake_id` («the real card is not painted next to a fake id | the token went to
    the fake: real | _dropSafePlanCard did not remove the real card only | the choice list is not painted next to a
    fake id»); en verde, los `[CHECK]` `test_t1_rules_hold`, `test_t2a_idempotent_and_live` y
    `test_server_controls_kept`. Restaurado: `2717b835…`, `e30d5327…` y `c9a6ca67…`;
  - N51: los dos casos, en el env de ejecución y en el de confirmación, con la misma línea («Account Holder: seges_t10
    ack hidden holder — seges_t10 ack hidden street 9»: el nombre y la dirección); en verde, el `[CHECK]`
    `test_readable_holder_placed_label`. Restaurado: `2d2862f4…`;
  - nada real ejecutado: ni proveedor, ni red, ni bus.
- **Secretos en los logs:** no aplica; los tests no usan textos de prueba con secreto.
- **Línea base final de la fase 2:** tres módulos, `0 failed, 0 error(s) of 613 tests`, 19 omitidos, «RESULTADO: OK»
  (`tests-20261130-005146.log`); `pns_ai_mcp` sola, 486; `pns_ai_chatboo` sola, 126; `seges_pruebas_3996`,
  `2 failed, 0 error(s) of 56 tests` (`tests-20261130-005801.log`): `test_t2b_no_chat_controls`, el resto aceptado de
  F1-10, y el `[SETUP]` de la 202.
- **Lint** (`python3 ~/.claude/hooks/odoo_lint.py --revisar`): `pns_ai_chatboo/`, 0 incidencias nuevas y 2
  preexistentes; `pns_ai_mcp/`, 0 nuevas y 15 preexistentes (13 de `ack_record_card.py`); los dos tests nuevos, 0.
  Esta vez el lint solo revisó los archivos cambiados, por eso las preexistentes no se comparan con las de T10a. El
  lint no revisa JS y el equipo no tiene `node`: la sintaxis de los JS la comprueban los tests del navegador.
- **Entorno:** comprobado antes y después. `odoo-dev 17 estado` igual (BD `lab_pns_ai_3996_17`,
  `CONF_HASH=c5c7138b608673bb`, no neutralizada; solo cambia el tiempo del contenedor web, que `actualizar` reinició)
  y `bd-lista` sin `test_…`. Huella de los `.py` de `seges_pruebas_3996`, `b5e46c60…`, igual antes y después. La BD
  del laboratorio queda con el código de T10b (decisión 246).
- **Registro:** en `docs/pendiente/parches_pns_ai.md`, las filas 50 (`F1-9`) y 51 (`ack_record_card`) de «Correcciones
  de la fase 1», «Validado en el laboratorio» con `80c46e8`; F1-10, aceptado sin parche (decisión 240); sin
  pendientes.
- **Commits** (los hace Sergio): `[FIX]` `80c46e8` («[FIX] pns_ai_chatboo, pns_ai_mcp: parches 50 y 51 en la 17 (F1-9,
  ack_record_card) (T10b)»), con los 3 JS y `ack_record_card.py`; `[ADD]` `be27e9c` («[ADD] pns_ai_chatboo,
  pns_ai_mcp: tests de Seges de los parches 50 y 51 en la 17 (T10b)»), con los 2 tests y los 2 `tests/__init__.py`.
  `[DOC]`, el de este registro y del cierre de la fase 2.
- **Erratas** (como la 144; no se reescribe): el objetivo de 1 F al final de T10 (decisión 202; «Para las tandas
  siguientes» de las secciones 12 a 15, y `plan_pns_ai_17.md`) es de 2 F: T2b sigue en rojo por el resto aceptado de
  F1-10 (decisiones 240 y 245). El «0 F» de la sección 3 ya se anotó en la sección 16.
- **Para el staging** (decisión 150; se actualizan `pns_ai_chatboo` y `pns_ai_mcp`):
  1. el punto 2 de la lista de la fase 1 (sección 7), antes y después de actualizar: un mensaje del asistente con un
     elemento con el `id` de la tarjeta de un plan pendiente y otro con `position:fixed`. Antes, ver si la tarjeta real
     deja de pintarse y si el `fixed` sale de la burbuja; después, que la tarjeta se pinta y el `fixed` no sale. Fija
     la gravedad de F1-9 (decisión 247);
  2. el proveedor por usuario: dos usuarios en el mismo navegador eligen proveedores distintos; cada uno ve el suyo al
     volver, y la primera vez tras actualizar, el de por defecto;
  3. abrir y cerrar el chat, y abrir el análisis de la conversación, sin errores en la consola del navegador;
  4. el acuse: un usuario solo en la compañía A confirma un plan que pone en un registro un Many2one a un partner de
     la compañía B: el acuse muestra «#id», sin el nombre ni la dirección;
  5. la tarjeta del plan intacta con un `id` falso en el mensaje (con un modelo que lo escriba a propósito): la tarjeta
     real se pinta, se confirma y desaparece al resolverse.
- **Para después:** lo que queda abierto tras la fase 2 está en `docs/pendiente/restos_pns_ai_17.md` (decisión 244).
