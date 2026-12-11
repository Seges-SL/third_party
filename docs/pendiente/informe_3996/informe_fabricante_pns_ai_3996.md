# CONFIDENCIAL — Informe técnico de seguridad sobre la serie 17.0 de pns_ai (Odoo 17.0)

- **Destinatario:** PATANEGRA Soft.
- **Fecha:** 2026-12-11.
- **Módulos:** `pns_base` 17.0.1.2.92 · `pns_ai_mcp` 17.0.3.1.996 ("AI Engine") · `pns_ai_chatboo` 17.0.2.1.597
  ("Chatboo"), descargados de la rama `17.0` de sus repositorios el 2026-11-23 (commits `9272e5d`, `1f63e0a` y
  `48a1e92`). En este informe, «3.1.996».
- **Plataforma:** Odoo 17.0.
- **Informes anteriores (serie 14.0):** informe técnico de seguridad del 2026-10-08 (PNS-01 a PNS-80), seguimiento
  del 2026-10-15 (PNS-81 a PNS-92) y continuación del 2026-10-16 (PNS-93 a PNS-96); y la 2.ª entrega sobre
  `pns_ai_mcp` 3.1.973 (PNS-97 a PNS-114), que les llega junto con este informe o antes. En adelante, «el informe de
  3.1.973». Este informe no repite su detalle: da el estado en 3.1.996 de PNS-01 a PNS-114 y remite a él para todo lo
  que no cambia.
- **Entorno de análisis:** Odoo 17.0 (core 17.0-20260908 de la imagen) con Python 3.10.12:
  - laboratorio con bases de datos de prueba;
  - réplica local de una copia de una base de datos de un cliente, neutralizada (correo saliente y tareas
    programadas), con un proveedor de IA real (Google Gemini por el protocolo compatible con OpenAI, dos modelos);
  - implantación en una preproducción.
- **Método:** revisión del código de 3.1.996 (lo que tocan nuestras correcciones, el código que solo se activa en
  Odoo 15 o superior y los hallazgos aceptados y abiertos de la serie 14); batería de 613 tests automáticos sobre los
  módulos con nuestras correcciones; comprobaciones a mano en la réplica con el proveedor real; instalación limpia en
  la preproducción. Detalle y límites en §5.
- **Referencias de código:** las líneas citadas son las del código publicado de 3.1.996, sin ninguna corrección local.
  Rutas relativas a la raíz de los módulos; las que empiezan por `odoo/` o `addons/` son del core de Odoo 17 de la
  imagen. Este informe no incluye código ni diffs de nuestras correcciones: las describimos con palabras.

---

## Índice

0. Cabecera y método (arriba)
1. Resumen
2. Prioridades
3. Estado en 3.1.996 de PNS-01 a PNS-114
4. Hallazgos nuevos de la serie 17.0 con ficha: PNS-115 a PNS-132
5. Qué hemos probado y qué no
6. Observaciones menores

---

## 1. Resumen

1. **Qué es esta entrega.** Es la primera sobre la serie 17.0. 3.1.996 es la versión que hemos instalado sobre
   Odoo 17. Recoge:
   - el estado en 3.1.996 de los hallazgos de la serie 14 (PNS-01 a PNS-114);
   - los hallazgos nuevos (PNS-115 a PNS-132), encontrados al revisar el código que solo se activa en Odoo 15 o
     superior (no lo revisamos en la serie 14), al trasladar nuestras correcciones a la 17 y al probar con un
     proveedor real. 13 de los 18 también están en el código de 3.1.973 (lo indicamos en cada ficha).
2. **Nuestra instalación.** Como en la serie 14, mantenemos una copia de los módulos con nuestras correcciones. Un
   hallazgo «corregido por Seges» está corregido en esa copia, no en su código: la petición sigue en pie. Las
   describimos con palabras, sin código ni diffs.
3. **Estado de PNS-01 a PNS-114** frente a 3.1.996:

   | Gravedad | Corregido | Abierto; lo corrige Seges | Abierto; Seges asume | Abierto | Reabierto | No aplica | Total |
   |---|---|---|---|---|---|---|---|
   | Crítica | 6 | 5 | 0 | 0 | 0 | 0 | 11 |
   | Alta | 23 | 7 | 2 | 1 | 0 | 2 | 35 |
   | Media | 24 | 3 | 3 | 2 | 0 | 1 | 33 |
   | Baja | 19 | 3 | 4 | 5 | 1 | 3 | 35 |
   | **Total** | **72** | **18** | **9** | **8** | **1** | **6** | **114** |

   - **Ningún hallazgo abierto en 3.1.973 cambia en 3.1.996.** Lo hemos comprobado en el código de 3.1.996 para todos
     los abiertos: los críticos PNS-01, PNS-02, PNS-07, PNS-54 y PNS-102 siguen igual, y también los altos PNS-17,
     PNS-18, PNS-19, PNS-20, PNS-23, PNS-26, PNS-70, PNS-82, PNS-100 y PNS-108.
   - **Corregidos:** de los 72, hemos comprobado 8 en 3.1.996; los otros 64 conservan el estado de 3.1.973 sin
     haberlos vuelto a revisar (salvedad en §5.1).
   - **Reabierto:** PNS-71, regresión en la serie 17 (`/chatboo/providers` vuelve a listar todos los proveedores
     activos; §3.3).
   - **No aplican en Odoo 17 (6):** PNS-81, PNS-104 y PNS-105, por la plataforma; PNS-109, PNS-113 y PNS-114, que solo
     afectan al actualizar desde la serie 14 (§3.4).
   - **Observaciones y petición de la entrega del 16/10:** sin cambios respecto a 3.1.973 (sin revisar en 3.1.996):
     siguen abiertas las observaciones 6, 7 y 13 y la petición de registrar el prompt que recibe el modelo.
4. **Hallazgos nuevos (PNS-115 a PNS-132).** 18 números, todos abiertos en el código de 3.1.996:

   | Gravedad | Abierto; corregido por Seges | Abierto; Seges asume el riesgo | Abierto | Total |
   |---|---|---|---|---|
   | Media | 3 (PNS-119, PNS-121, PNS-122) | 0 | 1 (PNS-127) | 4 |
   | Baja | 6 (PNS-116 a PNS-118, PNS-123 a PNS-125) | 1 (PNS-120) | 7 (PNS-115, PNS-126, PNS-128 a PNS-132) | 14 |
   | **Total** | **9** | **1** | **8** | **18** |

   PNS-121 y PNS-125 están corregidos solo en parte en nuestra instalación (§4).
5. **Lo más urgente** (detalle en §2):
   - **La caja A (código generado por el modelo, de solo lectura) sigue dejando salir datos,** igual que en 3.1.973:
     lecturas como superusuario a través de `user` (PNS-102), salida a la red sin escribir en la base de datos
     (PNS-100) y lectura de columnas secretas que el propio código del módulo deja en la caché (PNS-108). Odoo 17
     cierra una parte de PNS-108, pero no las vías del módulo (§3.5).
   - **La confirmación de operaciones sigue sin ligarse al usuario** (PNS-54), y siguen los restos de PNS-01, PNS-02
     y PNS-07.
   - **De lo nuevo,** el HTML que escribe el modelo puede impedir que se pinte la tarjeta de confirmación (PNS-119)
     y elegir el registro sobre el que actúa la siguiente orden del usuario (PNS-121); la tarjeta del plan permite
     enumerar nombres de registros que el usuario no puede leer (PNS-122); y la clave MCP que genera el asistente
     queda en claro en la base de datos (PNS-127).
6. **Lo que funciona bien.** Queremos dejar constancia de que el paso a Odoo 17 es sólido: sus tests pasan sin
   fallos sobre 3.1.996 sin ninguna corrección nuestra (249 tests, 0 fallos y 0 errores, en el laboratorio, el
   23/11/2026); la instalación de los módulos con nuestras correcciones en una preproducción de Odoo 17 terminó sin
   errores; y lo que estaba corregido en 3.1.973 y hemos vuelto a comprobar sigue corregido. Además, la arquitectura
   de Odoo 17 deja sin efecto dos hallazgos de la serie 14 (PNS-104 y PNS-105).

---

## 2. Prioridades

### 2.1 Orden propuesto

Los puestos 1 a 10 son los críticos y altos que siguen abiertos, todos sin cambio en 3.1.996; PNS-70 va el último
de ellos porque en Odoo 17 su efecto está por confirmar. El detalle de cada uno
está en el informe de 3.1.973 (sección indicada); aquí solo decimos lo propio de la serie 17.

1. **PNS-102 (Crítica).** Cualquier usuario del chat, por inyección de prompt, lee como superusuario a través de
   `user` y de sus relaciones. En Odoo 17, `env.user` sigue saliendo con `su`, y `controllers/context_builder.py` es
   idéntico al de 3.1.973. Informe de 3.1.973, §4.
2. **PNS-100 (Alta).** La caja A puede abrir conexiones y ejecutar acciones sin escribir en la base de datos. La lista
   de 3.1.996 (`pns_ai_mcp/controllers/validators_base.py`) es la de 3.1.973. En Odoo 17 desaparece
   `install_from_urls` y `execute_callback` pasa a privado, pero aparecen métodos públicos nuevos que salen a la red
   sin escribir, como los cinco de `partner_autocomplete` (`autocomplete_by_name`, `autocomplete_by_vat`,
   `enrich_by_duns`, `enrich_by_gst` y `enrich_by_domain`), que llegan además a `iap.account.get` (PNS-107).
   Informe de 3.1.973, §4.
3. **PNS-108 (Alta), con el resto de PNS-19 y el campo `Reference`.** En Odoo 17 la caja A nace con su propia caché,
   y eso cierra el caso de los valores que dejaba quien llama. Pero siguen las dos vías del propio módulo que leen un
   secreto con `sudo()` dentro de la caja A, y los secretos calculados del core se siguen leyendo sin comprobación
   (§3.5).
4. **PNS-54 (Crítica).** La confirmación no exige al usuario. `pns_ai_mcp/models/safe_operation.py`, idéntico.
   Informe de 3.1.973, §3.2.
5. **Resto de PNS-07 (Crítica).** Los mismos métodos públicos que en 3.1.973 (`validators_base.py`, idéntico).
   Informe de 3.1.973, §3.2.
6. **Resto de PNS-01 y PNS-02 (Crítica).** Dar o quitar grupos con un plan sigue sin exigir Ajustes (archivos
   idénticos a 3.1.973). Informe de 3.1.973, §3.2.
7. **PNS-82 (Alta).** Al borrar una sesión de Chatboo se borran en `sudo` todos sus adjuntos, también los ajenos que
   haya reclamado. Informe de 3.1.973, §3.2.
8. **Resto de PNS-17, PNS-20 y PNS-26 (Alta).** Cabeceras en las redirecciones; la importación de configuración que
   sobrescribe y el «Review» que escribe; y el `SAVEPOINT` del motor con el `commit` de la operación. Informe de
   3.1.973, §3.2 y §3.4.
9. **PNS-18 y PNS-23 (Alta; Seges asume el riesgo).** Repetimos la petición: código idéntico a 3.1.973
   (`pns_ai_mcp/models/ai_execution_engine.py:256-287`; `wizard/skill_capture_wizard.py:840` y
   `models/ai_skill_zip.py:239`). Informe de 3.1.973, §3.3.
10. **PNS-70 (Alta).** El Chatboo sigue publicando su Chart.js en `window.Chart`
    (`pns_ai_chatboo/static/src/js/chatboo_heavy_libs.js:27`), pero en Odoo 17 las dos versiones son de la serie 4:
    la del core es la 4.3.0 (`web.chartjs_lib`, `addons/web/__manifest__.py:458-461`;
    `addons/web/static/lib/Chart/Chart.js`) y la del Chatboo, la 4.4.8
    (`pns_ai_chatboo/static/src/js/chart.umd.min.js`). La colisión de API de la serie 14 (Chart.js 2 frente a 4) no
    se da; el efecto en Odoo 17, si lo hay, está por confirmar: solo lo hemos probado con nuestra corrección.
    Mantenemos la gravedad comunicada. Informe de 3.1.973, §3.2.
11. **PNS-121 (Media, nuevo).** El modelo puede elegir el sujeto de una escritura real a través de las filas
    marcadas; requiere que el usuario marque la fila y dé la orden (§4).
12. **PNS-119 (Media, nuevo).** El HTML del modelo impide que se pinte la tarjeta de confirmación; la operación sigue
    pendiente en Autorizaciones (§4).
13. **PNS-127 (Media, nuevo).** La clave MCP generada queda en claro en la base de datos y en sus copias (§4).
14. **PNS-122 (Media, nuevo).** Un AI Writer puede proponer un plan sobre registros que no puede leer y ver sus
    nombres antes de confirmar; cancelando después, los enumera (§4).

**Para los puestos 1 a 4 les pedimos una fecha prevista de corrección.** Los puestos 5 a 10 siguen en este orden, y
el resto (los demás abiertos de §3, las fichas de §4 y las observaciones de §6) es de menor urgencia.

### 2.2 Causas comunes

- **Puestos 1 a 3:** la causa y la corrección propuesta son las de §2.2 del informe de 3.1.973 (identidad sin `su`,
  una marca en el cursor de la caja A en lugar de listas de nombres, comprobar también los valores en caché y
  calculados, y un test negativo por vía). En Odoo 17, el tercer punto se reduce a las lecturas que el propio código
  hace dentro de la caja A.
- **PNS-119, PNS-120 y PNS-121 (nuevos):** el saneador del chat deja pasar `id`, `class`, `style` y `data-*`, y el
  cliente no distingue el HTML que escribe el servidor (tablas, tarjetas, enlaces de fila) del que escribe el modelo.
  En PNS-121, además, el servidor acepta sin comprobarlo lo que el cliente lee de ese HTML. Proponemos marcar el HTML
  del servidor de una forma que el modelo no pueda imitar (por ejemplo, un valor por página que el saneador exija) y
  comprobar en el servidor todo lo que el cliente saque de él.

---

## 3. Estado en 3.1.996 de PNS-01 a PNS-114

### 3.1 Tabla de estado

Estados frente al código publicado de 3.1.996, con los mismos criterios que el informe de 3.1.973 (los parciales
figuran como abiertos):
- **CORREGIDO:** el cambio cubre el hallazgo.
- **ABIERTO · corregido por Seges:** sigue en su código y lo hemos corregido en nuestra instalación.
- **ABIERTO · Seges asume el riesgo:** sigue en su código y lo gestionamos con configuración y procedimiento.
- **ABIERTO:** sigue, sin corrección ni aceptación por nuestra parte.
- **REABIERTO:** corregido en la serie 14 y vuelto a abrir en la 17.
- **NO APLICA:** no aplica en Odoo 17.

Verificación: **3.1.996**, revisado en el código de 3.1.996 (o con un test de no regresión sobre él); **3.1.973 (sin
revisar en 3.1.996)**, el estado del informe de 3.1.973, que no hemos vuelto a mirar (§5.1).

| Estado en 3.1.996 | Verificación | N.º | Hallazgos | Detalle |
|---|---|---|---|---|
| CORREGIDO | 3.1.996 | 8 | PNS-30, 36, 75, 83, 85, 90, 91 y 101 | §3.2 |
| CORREGIDO | 3.1.973 (sin revisar en 3.1.996) | 64 | lista A, abajo | §5.1 |
| ABIERTO · corregido por Seges | 3.1.996 | 18 | lista B, abajo | informe de 3.1.973; PNS-108, §3.5 |
| ABIERTO · Seges asume el riesgo | 3.1.996 | 9 | PNS-18, 23, 33, 50, 51, 61, 77, 84 y 88 | §3.2 e informe de 3.1.973 |
| ABIERTO | 3.1.996 | 8 | PNS-26, 28, 98, 99, 106, 110, 111 y 112 | informe de 3.1.973, §3.4, §4 y §5.1 |
| REABIERTO · corregido por Seges | 3.1.996 | 1 | PNS-71 | §3.3 |
| NO APLICA | 3.1.996 | 6 | PNS-81, 104, 105, 109, 113 y 114 | §3.4 |

- **Lista A (64):** PNS-03 a PNS-06, PNS-08 a PNS-16, PNS-21, PNS-22, PNS-24, PNS-25, PNS-27, PNS-31, PNS-32, PNS-34,
  PNS-35, PNS-38 a PNS-49, PNS-52, PNS-53, PNS-55 a PNS-60, PNS-62 a PNS-69, PNS-72 a PNS-74, PNS-76, PNS-78 a PNS-80,
  PNS-86, PNS-87, PNS-89 y PNS-92 a PNS-95.
- **Lista B (18):** PNS-01, PNS-02, PNS-07, PNS-17, PNS-19, PNS-20, PNS-29, PNS-37, PNS-54, PNS-70, PNS-82, PNS-96,
  PNS-97, PNS-100, PNS-102, PNS-103, PNS-107 y PNS-108.
- **ABIERTO:** los ocho se han comprobado en el código de 3.1.996; el anexo de PNS-26 (el 40001 de
  `/verification/execute`), no.

**Observaciones, petición y defectos sin número del informe de 3.1.973:**

- **CORREGIDO (3.1.996):** los cinco de §5.3 del informe de 3.1.973 que cerraban métodos públicos: el plan con la
  identidad de otro usuario, el borrado de los contextos de fábrica, `paint_canvas`, los `log_*` y `chat_completion`
  del motor (§3.2).
- **CORREGIDO (3.1.973, sin revisar en 3.1.996):** las observaciones 1 a 5 y 8 a 12 del 16/10; y de §5.3 del informe
  de 3.1.973, la clave MCP de un administrador de Ajustes, el asistente de exportación de `pns_base`, el orden por una
  columna secreta y `iap.account.account_token`.
- **ABIERTO · corregido por Seges (3.1.996):** los tres defectos de §5.2 del informe de 3.1.973 (las imágenes de la
  página como superusuario; las páginas compartidas; el lienzo que ejecuta lo que traen las filas, con los valores de
  portal y el diseño de la sesión por RPC) y el campo `Reference` de PNS-108 (§3.5).
- **ABIERTO · Seges asume el riesgo (3.1.996):** los `unit_tests/` citados que no vienen en el paquete (con PNS-50).
- **ABIERTO (3.1.973, sin revisar en 3.1.996):** las observaciones 6, 7 y 13 y la petición de §5 del 16/10; el anexo
  de PNS-26.
- **NO APLICA (3.1.996):** la compatibilidad sin número de la entrega del 08/10 (como PNS-81).

### 3.2 Corregidos y otros comprobados en 3.1.996

**Corregidos.** Siguen corregidos en 3.1.996. Donde teníamos una corrección propia que su versión ya cubre, la
retiramos y conservamos el test como prueba de no regresión: los de esta lista están en verde sobre 3.1.996.

- **PNS-101 (Crítica) y PNS-36 (Media) — entornos reales y nombre de la base de datos desde la caja A:**
  `GuardedSandboxEnv` (`pns_ai_mcp/controllers/context_builder.py`, idéntico a 3.1.973). Nuestros tests negativos,
  en verde.
- **PNS-83 (Alta) — Entrega de claves MCP por PIN sin grupo y sin límite efectivo de intentos:** `_collect_pin`
  (`pns_ai_mcp/models/key_pin_desk.py:185`) y `_redeem_key_pin` (`models/mcp_user.py:785`) son privados. En 3.1.996
  nada llama a `_redeem_key_pin` (PNS-128).
- **PNS-90 (Alta), PNS-91 (Media) y PNS-85 (Media) — caché de `fetch_url`, `ensure_domain_whitelisted` y caché de
  parámetros de skills:** tests de no regresión en verde.
- **PNS-30 (Media), `ai.log` a nombre de otro, y los `log_*` públicos del motor:** los `log_*` son privados
  (`pns_ai_mcp/models/ai_execution_engine.py:425-781`); test de no regresión en verde.
- **`chat_completion` del motor (Baja):** `_chat_completion`, privado (`models/ai_execution_engine.py:872`).
- **Plan con la identidad de otro usuario (Crítica):** `create` y `write` solo en `su`
  (`pns_ai_mcp/models/safe_operation.py:546-556`) y `_cleanup_stuck_state` privado (`:1031`).
- **Borrado de los contextos de fábrica (Alta):** `_unlink_retired_from_module`, privado
  (`pns_ai_mcp/models/ai_context_disk.py:751`).
- **`paint_canvas` (Media):** `_paint_canvas`, privado (`pns_ai_chatboo/models/chatboo_session.py:1070`). En nuestra
  instalación mantenemos además la comprobación de que la sesión es del usuario.
- **PNS-75 (Baja) — copia de tablas sin neutralizar fórmulas:** sigue corregido (lo estaba desde 3.1.782). El botón
  «Copiar» de la respuesta (`copyToClipboard`, `pns_ai_chatboo/static/src/js/chatboo_export.js:669-739`) arma el TSV
  con `clipDataToTsv` (`:2816-2826`), que pasa cada celda por `clipCellText` (`:2804-2814`): antepone `'` a lo que
  empieza por `=`, `+`, `-` o `@`, salvo los números. Lo que no neutraliza es el «copiar celda», que copia un texto
  que puede elegir el modelo (PNS-120), y la copia en texto plano cuando el mensaje no tiene tabla (§6.2).

**Sin cambio en 3.1.996, con algo que añadir.**

- **PNS-50 y PNS-77 (Baja; Seges asume el riesgo) — tests:** los mismos que en 3.1.973. `unit_tests/` sigue sin
  venir (`pns_ai_mcp/tests/test_relaxaicode_sandbox_escapes_e2e.py:6-13`; `pns_base/README.md:69`), y el Chatboo trae
  los dos tests de 3.1.973.
- **PNS-84 (Media; Seges asume el riesgo) — PIN y clave en tránsito:** `pns_ai_mcp/models/key_pin_desk.py` es
  idéntico a 3.1.973. En la réplica lo hemos visto:
  - la mesa del PIN guarda en el `sessionStorage` de la pestaña, en claro, las claves, los PIN y un token
    (`pns.key.pin.vault`, `pns_ai_mcp/static/src/js/key_pin_desk.js:47-55`). Cerrar sesión solo avisa al servidor:
    otro AI Administrator que entra en la misma pestaña encuentra la lista y la mesa se abre sola;
  - el aviso `pns_key_pin` lleva el PIN, el correo y el login (`models/key_pin_desk.py:147-154`) y queda en `bus_bus`
    hasta la siguiente ejecución del autovacuum (una vez al día). Solo se lee con `sudo` o con acceso a la base de
    datos.
  - **Petición:** la de la entrega anterior, y vaciar la lista al cerrar sesión. Véase también PNS-128: en 3.1.996 la
    parte del PIN no tiene quien la canjee.
**Lienzo y páginas compartidas (§5.2 del informe de 3.1.973): abiertos, corregidos por Seges.**
`pns_ai_chatboo/models/chatboo_canvas.py`, `models/chatboo_canvas_page.py` y `security/security.xml` son idénticos a
3.1.973, y `_page_url` y `_page_edit` siguen alcanzables desde el turno por las ayudas del lienzo. Lo descrito allí
sigue. Nuestras correcciones, validadas en la réplica.

### 3.3 PNS-71 reabierto: `/chatboo/providers` vuelve a listar todos los proveedores activos (Baja)

- **Antes:** PNS-71 (`check_health` expone infraestructura) se corrigió en 3.1.782. En 3.1.973, `/chatboo/providers`
  solo devolvía los failovers del agente y, si no tenía cadena, una lista vacía.
- **En 3.1.996:** `list_providers` (`pns_ai_chatboo/controllers/chatboo.py:751-784`) llama a
  `get_providers_for_agent(agent_code, need='conversation')`, que, si el agente no tiene cadena, devuelve todos los
  proveedores activos leídos con `sudo` (`pns_ai_mcp/models/ai_execution_engine.py:236-239`). Por proveedor
  (`_serialize_provider`, `chatboo.py:1063`): id, nombre, protocolo, modelo, alias y etiqueta, y el host si no hay
  alias ni nombre (`_provider_host`, `:1048`). Sin claves ni endpoint.
- **Quién:** cualquier usuario con acceso al Chatboo. **Qué permite:** ver la infraestructura de IA configurada, lo que
  PNS-71 pedía no exponer.
- **Petición:** que la lista del selector no salga de la red de «todos los proveedores activos», o que en ese caso
  solo dé el nombre visible.
- **En nuestra instalación:** corregido como lo hacía 3.1.973: sin cadena en el agente, la ruta no lista
  proveedores, y el turno se resuelve igual que antes (validado en la réplica, con y sin cadena).

### 3.4 No aplican en Odoo 17

- **PNS-81 (Alta) y la compatibilidad sin número del 08/10:** incompatibilidades con Odoo 14 y Python 3.7. No aplican
  a la serie 17.
- **PNS-104 (Baja) y PNS-105 (Alta):** en Odoo 14 todos los entornos del hilo compartían lo pendiente de escribir;
  en Odoo 17 cada cursor tiene su propia transacción y su caché, y el `rollback` de la caja A o el `commit` de un
  cursor propio no tocan lo pendiente de quien llama. Por lectura del core de Odoo 17. 3.1.996 añade
  además un volcado de lo pendiente de quien llama antes de confirmar el registro de `ai.log`
  (`pns_ai_mcp/models/ai_log.py:720-730`).
- **PNS-109 (Baja), PNS-113 (Media) y PNS-114 (Baja):** solo afectan al actualizar una base de datos que venga de la
  serie 14; en una instalación de la 17 no aplican. PNS-113: Odoo 17 no tiene `ir.translation` y
  `pns_base/models/ir_translation.py` ya no existe. PNS-114: el código sigue
  (`pns_ai_mcp/utils/schema_fossils.py:290-342`), pero solo actúa sobre columnas `fit_*` de una base de datos
  anterior. Los tendremos en cuenta en una migración de 14 a 17.

### 3.5 PNS-108 en Odoo 17 (Alta): abierto, corregido por Seges

- **Lo que cierra Odoo 17:** la caja A nace con caché y transacción propias. Un valor que estaba en la caché de quien
  llama ya no se lee desde ella (comprobado por test: la caché de la caja A está vacía al abrirse).
- **Lo que sigue:** lo que el propio código del módulo lee con `sudo()` dentro de la caja A queda en su caché, y el
  código del usuario lo lee después sin comprobación (nuestro test negativo falla sobre 3.1.996 sin correcciones):
  - V1: el cálculo de `ai.api.server.auth_call_preview` (`pns_ai_mcp/models/external_server.py:211`, calculado en
    `:383-393`) lee `self.sudo().auth_token` (`:393`);
  - V2: `ai.mcp.user.user_has_mcp_api_key` (`models/mcp_user.py:314-322`) busca con `sudo()` (`:318`) y lee
    `mcp_api_key_hash` (`:319`);
  - a esos registros se llega con un campo `Reference`, que salta la puerta de los modelos de credenciales
    (`RELAXAICODE_CREDENTIAL_MODELS`, `controllers/validators_base.py:189`, comprobada en `:426`);
  - además, los secretos calculados del core (`res.users.totp_secret` y `res.partner.signup_token`) se leen sin
    comprobación aunque no haya nada en la caché. Por test (nuestro test negativo falla sobre 3.1.996 sin
    correcciones) y por lectura: los dos se calculan leyendo la columna por SQL, sin pasar por la lectura que
    protege la caja A (`addons/auth_totp/models/res_users.py:24` y `:177-183`;
    `addons/auth_signup/models/res_partner.py:27` y `:55-58`).
- **Corrección sugerida:** la de 3.1.973 (comprobar también los valores que están en la caché o que se calculan,
  dentro de la caja A y en `su`; cerrar los modelos de credenciales por el modelo del registro, no por la forma de
  llegar a él).
- **En nuestra instalación:** como en la serie 14, adaptado a Odoo 17: dentro de la caja A cada lectura se comprueba
  con el criterio de columnas secretas y con el permiso de lectura del modelo, también si el valor está en caché o se
  calcula; y el PIN y las claves de la mesa del PIN y del asistente de claves cuentan como columnas secretas.
  Validado en la réplica con el proveedor real, sin que ningún secreto llegara a la respuesta.

---

## 4. Hallazgos nuevos de la serie 17.0 con ficha: PNS-115 a PNS-132

Mismo criterio de gravedad que en las entregas anteriores. Los encontramos entre el 24/11 y el 11/12/2026: los que van
de PNS-116 a PNS-125, al revisar el código que solo se activa en Odoo 15 o superior y al trasladar nuestras
correcciones; los demás, en la réplica con el proveedor real. Todos siguen en el código de 3.1.996. «En 3.1.973»
indica si el mismo código está en la serie 14.

| PNS | Gravedad | Título | En 3.1.973 | En nuestra instalación |
|---|---|---|---|---|
| PNS-115 | Baja | Ids del plan que no se cruzan con los de la búsqueda | Sí | Sin corregir |
| PNS-116 | Baja | `name_get` sin efecto en Odoo 17 | No | Corregido |
| PNS-117 | Baja | `Access-Control-Allow-Origin` repetida en `/mcp*` | No | Corregido |
| PNS-118 | Baja | El aviso de planes recarga la página fuera de Autorizaciones | No | Corregido |
| PNS-119 | Media | El HTML del asistente impide pintar la tarjeta de confirmación | Sí | Corregido |
| PNS-120 | Baja | El HTML del asistente imita los mandos del chat | Sí | Seges asume el riesgo |
| PNS-121 | Media | Filas marcadas: el modelo elige el sujeto de la orden | Sí | Corregido en parte |
| PNS-122 | Media | La tarjeta del plan muestra nombres que el usuario no puede leer | Sí | Corregido |
| PNS-123 | Baja | El SSE de `/mcp*` mete el código del agente sin escapar | Sí | Corregido |
| PNS-124 | Baja | `session_file` deja pasar siempre al creador | Sí | Corregido |
| PNS-125 | Baja | Las rutas del Chatboo devuelven el texto de la excepción | Sí | Corregido en parte |
| PNS-126 | Baja | El menú «Chatboo» falla sin Ajustes | No | Sin corregir |
| PNS-127 | Media | La clave MCP generada, en claro en el asistente | Sí | Sin corregir (mitigado) |
| PNS-128 | Baja | Ninguna ruta canjea el PIN de la mesa de claves | Sí | Sin corregir |
| PNS-129 | Baja | La tarjeta del plan sale en inglés en el Chatboo | No comprobado | Sin corregir |
| PNS-130 | Baja | El evento `endpoint` de `/mcp/sse` va en JSON | Sí | Sin corregir |
| PNS-131 | Baja | Turno con imagen sin el rol `vision`: error engañoso | Sí | Sin corregir |
| PNS-132 | Baja | Proveedor fuera de la cadena por su tope, sin aviso | Sí (motor) | Sin corregir |

### PNS-115 — El servidor no comprueba que los ids del plan sean los que encontró la búsqueda

- **Gravedad:** Baja · **Verificación:** réplica con el proveedor real (observado, con nuestras correcciones
  instaladas); lectura de código en 3.1.996 · **Módulo:** pns_ai_mcp (misma familia que PNS-121) · **En 3.1.973:**
  también (archivos idénticos).
- **Ubicación:** `pns_ai_mcp/controllers/safe_plan_validate.py:271-275` (un `write` solo exige `ids` o `domain`) y
  `:278-279` (lo mismo para un `unlink`); `controllers/safe_plan.py:222-300` (`request_safe_plan`) y `:371-391`
  (`tool_safe_plan_request`; el título lo pasa el modelo, `:375`); `controllers/safe_plan_describe.py:190-199`
  (`_step_targets`, el resumen de los destinos que escribe el servidor).
- **Comportamiento:**
  - el modelo pasa a `safe_plan_request` los ids que quiera, y el servidor no los cruza con los que devolvieron las
    lecturas del turno;
  - en la réplica, una búsqueda devolvió un registro y el plan propuso un `unlink` sobre otro id, que no existía. El
    título de la tarjeta, que escribe el modelo, nombraba el registro buscado; el resumen del servidor mostraba solo
    el id (en nuestra instalación, «#<id>»; en 3.1.996 sin correcciones, por lectura, la lista de ids, porque
    `_names_for` descarta los que no existen y `_step_targets` cae a `str(ids)`, `:195`). Al ejecutar, el servidor
    lo rechazó sin tocar nada;
  - si el id hubiera existido y el usuario hubiera podido borrarlo, se habría borrado ese registro, con una tarjeta
    cuyo título decía otro.
- **Impacto:** un error o una inyección del modelo dirige la escritura o el borrado a un registro distinto del que el
  usuario ha visto. Exige la confirmación del usuario y va con sus permisos: sin escalada. Lo único que lo delata es
  el resumen del servidor, que el título de la tarjeta puede contradecir.
- **Cómo comprobarlo:** pedir en el chat un cambio o un borrado de un registro buscado por nombre. Si el modelo
  propone otro id, el plan se acepta, el título sigue nombrando el registro buscado y solo el resumen de los destinos
  muestra el otro.
- **Corrección sugerida:**
  - anotar en el turno los ids que han devuelto las lecturas y, si el plan escribe o borra en otros, avisarlo en la
    tarjeta de forma destacada (o resolver el destino en el servidor a partir de la búsqueda);
  - que el título de la tarjeta no pueda contradecir los pasos del plan: generarlo en el servidor a partir de
    `plan_steps`, o marcarlo cuando no coincide con los destinos.
- **En nuestra instalación:** sin corregir. El resumen de los destinos muestra el id de lo que el usuario no puede
  leer o no existe (nuestra corrección de PNS-122).

### PNS-116 — `name_get` sin efecto en Odoo 17: el modelo del proveedor se ve por su identificador

- **Gravedad:** Baja (cosmética) · **Verificación:** test en el laboratorio sobre 3.1.996 · **Módulo:** pns_ai_mcp ·
  **En 3.1.973:** no (en Odoo 14 `name_get` sí se usa).
- **Ubicación:** `pns_ai_mcp/models/ai_provider.py:80-87` (`name_get` de `ai.provider.model`).
- **Comportamiento:** en Odoo 17, `display_name` no llama a `name_get`. El Many2one del modelo en el formulario del
  proveedor y la etiqueta de ubicación muestran el identificador del modelo en lugar de «título (identificador)». El
  `name_get` de `ai.mcp.user` también está muerto, pero da la misma etiqueta.
- **Impacto:** solo la etiqueta. No se ve con los proveedores cuyo catálogo no trae título (fue nuestro caso con
  Gemini).
- **Cómo comprobarlo:** un `ai.provider.model` con `title` distinto de `name`: su `display_name` es el `name`.
- **Corrección sugerida:** `_compute_display_name` con las mismas reglas, dependiente de `title` y `name`.
- **En nuestra instalación:** corregido: la etiqueta es la de la serie 14.

### PNS-117 — Cabecera `Access-Control-Allow-Origin` repetida en las respuestas de `/mcp*`

- **Gravedad:** Baja (sin efecto de seguridad) · **Verificación:** test en el laboratorio; réplica con una página de
  un origen permitido y con un cliente de escritorio · **Módulo:** pns_ai_mcp (relacionado con PNS-28) ·
  **En 3.1.973:** no (lo causa cómo Odoo 17 trata `cors`).
- **Ubicación:** `pns_ai_mcp/controllers/main.py:327-331` (`_mcp_cors_origin`), `:333-340`
  (`_mcp_json_http_response`) y las demás respuestas de las rutas `/mcp*`, declaradas con `cors='*'` (`:242-298`).
  Core: `odoo/http.py:2055-2061` añade la cabecera de `cors` con `headers.extend` (`:1804-1806`), que no sustituye.
- **Comportamiento:** el módulo pone la cabecera con el `Origin` de quien llama (o `*` si no hay), y el core añade la
  suya: la respuesta lleva dos valores (`['https://<origen>', '*']`). El navegador los rechaza y no deja leer la
  respuesta, aunque la petición ya se ha ejecutado. Además, el preflight lo contesta el core con un
  `Access-Control-Allow-Headers` fijo, sin `X-MCP-API-Key` ni `Mcp-Session-Id`, y los `OPTIONS` del módulo no se
  ejecutan.
- **Impacto:** un cliente MCP de navegador desde un origen permitido no funciona. Los clientes de escritorio no envían
  `Origin` ni miran CORS.
- **Cómo comprobarlo:** una petición a `/mcp` con un `Origin` permitido: la respuesta trae dos
  `Access-Control-Allow-Origin`.
- **Corrección sugerida:** no declarar `cors='*'` en las rutas que ya ponen la cabecera, o sustituirla en lugar de
  añadirla; y contestar el preflight en el módulo con las cabeceras que usa el MCP.
- **En nuestra instalación:** corregido: una sola cabecera, con el origen de quien llama. El preflight, sin corregir.

### PNS-118 — El aviso de planes recarga la página aunque ya no se esté en Autorizaciones

- **Gravedad:** Baja (lo que se está editando; sin efecto de seguridad) · **Verificación:** lectura de código y test
  en el laboratorio; no probado en la réplica · **Módulo:** pns_ai_mcp · **En 3.1.973:** no (el archivo es nuevo; el
  de la serie 14 usaba el bus antiguo).
- **Ubicación:** `pns_ai_mcp/static/src/js/safe_operation_action_buttons.js:35-43` (`_bindSafePlanBus`), `:17-22`
  (`_isSafePlanView`) y `:24-33` (`_reloadSafePlanView`).
- **Comportamiento:** cada vez que se monta una lista o un formulario de `ai.safe.operation`, el cliente se suscribe a
  `pns_safe_plan`, y no se da de baja: el `bus_service` de Odoo 17 no tiene `unsubscribe`. El controlador antiguo
  sigue cumpliendo `_isSafePlanView`, así que cada aviso hace una recarga completa del cliente web, esté el usuario
  donde esté, una vez por suscripción.
- **Quién:** el aviso va al dueño del plan y a todos los AI Administrators, y lo dispara cualquier plan nuevo (o el
  cron de caducidad); la recarga, a quien haya abierto Autorizaciones en esa pestaña.
- **Impacto:** un formulario a medias se guarda solo o el navegador pregunta si se quiere salir.
- **Cómo comprobarlo:** abrir Autorizaciones, ir a otro menú y empezar a editar un formulario; que otro usuario cree
  un plan.
- **Corrección sugerida:** que la retrollamada no haga nada si su controlador ya no está montado, o una sola
  suscripción por página.
- **En nuestra instalación:** corregido: solo recarga si la vista de Autorizaciones sigue abierta.

### PNS-119 — El HTML del asistente puede impedir que se pinte la tarjeta de confirmación

- **Gravedad:** Media · **Verificación:** test en el laboratorio sobre 3.1.996; lectura de código · **Módulo:**
  pns_ai_chatboo (relacionado con PNS-54, PNS-120 y PNS-121) · **En 3.1.973:** también
  (`chatboo_component_v2.js:2190-2200` y `:2311` de 3.1.973).
- **Ubicación:** `pns_ai_chatboo/static/src/js/chatboo_formatters.js:132-142` (`_ALLOWED_ATTRS`, con `id`, `class` y
  `style`); `static/src/js/chatboo_app.js:1965-1975` (`_showVerificationUI` busca la tarjeta por `id` en todo el
  documento y, si encuentra un elemento, no crea la real), llamado en vivo (`:1642`) y al restaurar las tarjetas
  pendientes (`:1843-1851`, `:1887` y `:1948`); `:1864-1873` (`_heldCardIds`); `static/src/js/chatboo_choice_list.js:17`
  (`pns_choice_`); `pns_ai_mcp/controllers/safe_plan.py:502-517` (el modelo recibe el `verification_id`).
- **Comportamiento:**
  - si el mensaje del asistente trae un elemento con el `id` `pns_verif_<id del plan>`, `_showVerificationUI`
    lo encuentra con `document.getElementById`, escribe en él el token y termina sin crear la tarjeta real
    (`chatboo_app.js:1969-1975`). Pasa igual al recibir el evento en vivo y cada vez que se restauran las tarjetas
    pendientes, mientras el mensaje siga en la pantalla. Igual con `pns_choice_`;
  - `_heldCardIds` manda al servidor como ya pintado el elemento que recibió el token, y el servidor no genera token
    para él;
  - el modelo conoce el `verification_id` (`safe_plan_request` se lo devuelve), y es secuencial por tipo;
  - no hay superposición: los mensajes se pintan dentro del panel del chat
    (`static/src/xml/chatboo_overlay.xml:6-10`), que es `position:fixed` con `z-index:1039`
    (`static/src/js/chatboo_overlay.js:170-179`), y la tarjeta real se añade a `<body>` (`chatboo_app.js:2131`) con
    `z-index:20000` (`:1982`). Lo que sustituye a la tarjeta es una imitación dentro del chat, cuyos botones no hacen
    nada (PNS-120);
  - las demás retiradas de la tarjeta real (`chatboo_app.js:1893-1901` y los `card.remove()` de `:2063-2116`) son
    respuestas a una resolución del plan o al clic del usuario, no algo que pueda provocar el mensaje.
- **Quién:** quien consiga meter texto en lo que lee el modelo (un registro, una página de `fetch_url`); lo ve el
  usuario de esa sesión.
- **Impacto:** el usuario no ve la tarjeta real de una operación que él pidió y, en su lugar, puede ver una imitación
  dentro del chat. La operación sigue pendiente y se puede confirmar o cancelar en Autorizaciones; la imitación no
  confirma nada. No ejecuta código ni da secretos.
- **Cómo comprobarlo:** pasar por el saneador un HTML con `<div id="pns_verif_X">` y `<div id="pns_choice_X">`: los
  `id` quedan. Con el `id` de un plan pendiente en un mensaje, la tarjeta real no se pinta, en vivo ni al recargar.
- **Corrección sugerida:** quitar los `id` del HTML del modelo (o al menos los prefijos reservados) y buscar las
  tarjetas solo entre las que pinta el cliente; y, como defensa dentro del panel, limitar `style` a una lista de
  propiedades sin posición fija ni capa.
- **En nuestra instalación:** corregido: el saneador quita los `id` y las propiedades de posición fija y de capa, y el
  cliente busca las tarjetas solo entre los hijos directos de `<body>`.

### PNS-120 — El HTML del asistente puede imitar los mandos del chat

- **Gravedad:** Baja · **Verificación:** test en el laboratorio; réplica con el proveedor real (el título de la
  tarjeta lo escribe el modelo) · **Módulo:** pns_ai_chatboo (misma causa que PNS-119) · **En 3.1.973:** también.
- **Ubicación:** `pns_ai_chatboo/static/src/js/chatboo_svg_cards.js:320-350` (una `.o_ai_svg_card` con
  `data-ai-card` de tipo `form` abre un formulario), `pns_ai_chatboo/utils/form_draft.py`;
  `static/src/js/chatboo_charts.js:3504-3561` (`bindCellCopyOnce`: copia `data-copy-text`, `:3525` y `:3553-3554`).
- **Comportamiento:** el saneador deja `class` y `data-*`, y el cliente no distingue el HTML del servidor del del
  modelo. Con un clic:
  - una tarjeta `form` falsa abre el formulario de la acción, el modelo y el registro que elija el modelo, con sus
    valores como predeterminados. El servidor usa los permisos del usuario y nada se guarda sin su «Guardar»;
  - un `.o_ai_cell_copy` falso copia su `data-copy-text`, no el texto visible, y sin neutralizar fórmulas;
  - un `a.o_ai_namelink` enseña un nombre y enlaza otro registro (con las filas marcadas, PNS-121).
- **Impacto:** ingeniería social (un formulario propuesto, otro texto en el portapapeles). Sin escalada, sin secretos
  y sin escritura sin el «Guardar» del usuario.
- **Corrección sugerida:** la de §2.2 (una marca del servidor que el modelo no pueda imitar), o una confirmación
  propia antes de abrir el formulario; copiar el texto visible y neutralizar las fórmulas, como el botón «Copiar».
- **En nuestra instalación:** Seges asume el riesgo. El enlace de las filas queda limitado por nuestra corrección de
  PNS-121.

### PNS-121 — Las filas marcadas dejan al modelo elegir el sujeto de la siguiente orden

- **Gravedad:** Media · **Verificación:** test en el laboratorio sobre 3.1.996; réplica con el proveedor real, de
  punta a punta (observado con nuestras correcciones instaladas) · **Módulos:** pns_ai_chatboo, pns_ai_mcp (misma
  familia que PNS-115; con PNS-119, la tarjeta puede no pintarse) · **En 3.1.973:** también (`record_marks.py` y
  `chatboo_row_marks.js`, idénticos).
- **Ubicación:** `pns_ai_chatboo/static/src/js/chatboo_row_marks.js:25-41` (toma el modelo, el id y la etiqueta del
  enlace `a.o_ai_namelink`) y `static/src/js/chatboo_turn.js:59-62`; `controllers/chatboo.py:836` →
  `remember_marks` (`models/chatboo_session.py:1450-1459`); `pns_ai_mcp/utils/record_marks.py:35-62` (`clean_marks`,
  solo comprueba el tipo) y `:19-23` (`MARKS_SENTENCE`); `pns_ai_chatboo/models/chatboo_async_request.py:284-291`.
- **Comportamiento:** al marcar una fila, el cliente manda el modelo, el id y la etiqueta (80 caracteres) del enlace
  con la siguiente orden. El servidor los guarda sin comprobar que el registro existe, que el usuario lo puede leer ni
  que es el de la fila visible, y añade al mensaje una frase que pide usar esos ids como sujeto, sin volver a buscar
  el nombre. La etiqueta entra como texto del usuario.
- **Lo que lo limita:** las lecturas van con los permisos del usuario; ninguna escritura en Odoo se confirma sola; y la
  tarjeta muestra el modelo y el nombre real de los destinos (en 3.1.996, leídos con `sudo`: PNS-122). El título de
  la tarjeta lo escribe el modelo.
- **Impacto:** el modelo elige el registro sobre el que actúa la orden del usuario. En la réplica, con nuestras
  correcciones instaladas y el enlace de una fila cambiado, el modelo propuso el plan sobre el registro de la marca
  sin buscarlo, y el título de la tarjeta llevaba la etiqueta falsa.
- **Cómo comprobarlo:** `remember_marks` conserva la marca de un registro que no existe y la de un
  `ir.config_parameter` que el usuario no puede leer.
- **Corrección sugerida:** guardar solo las marcas de registros que existen, que el usuario puede leer y que el turno
  anterior mostró; y no usar la etiqueta del cliente (tomar el `display_name` real).
- **En nuestra instalación:** corregido en parte: el servidor descarta las marcas de registros que no existen o que el
  usuario no puede leer (validado en la réplica). Queda un sujeto legible distinto del que se ve (PNS-120).

### PNS-122 — La tarjeta del plan muestra nombres de registros que el usuario no puede leer

- **Gravedad:** Media · **Verificación:** lectura de código en 3.1.996; test en el laboratorio · **Módulo:**
  pns_ai_mcp · **En 3.1.973:** también (`safe_plan_describe.py` idéntico).
- **Ubicación:** `pns_ai_mcp/controllers/safe_plan_describe.py:82-91` (`_names_for`, con `sudo`), usado para los
  destinos de un paso (`_step_targets`, `:190-199`, hasta 5 ids: `:187`) y los Many2one y x2many de los valores
  (`_describe_value`, `:112-154`). La descripción se genera al proponer el plan, antes de confirmar
  (`controllers/safe_plan.py:263`), y vuelve a quien llama en el resultado de `safe_plan_request` (`:501-507`). Con
  la misma causa, la tarjeta de acuse tras crear o copiar (`pns_ai_mcp/utils/ack_record_card.py:52`).
- **Comportamiento:**
  - los nombres de los registros del plan se leen como superusuario, más allá del ACL, de las reglas y de las
    compañías del usuario (en la tarjeta de acuse, también la dirección);
  - antes de describir el plan, el servidor no comprueba el acceso a los registros: el validador solo cierra
    `ir.ui.view` e `ir.model.fields` (`controllers/safe_plan_validate.py:92-105` y `:238-243`) y los grupos de
    máximo privilegio (`utils/privilege_cusp.py:101-128`, llamado en `safe_plan_validate.py:244-248`), y el permiso
    solo exige AI Writer para los pasos CRUD (`controllers/controller_helpers.py:56-80`, llamado en
    `safe_plan.py:245-254`). Un `unlink` solo necesita `model` e `ids` (`safe_plan_validate.py:278-279`);
  - así, un plan sobre un modelo y unos ids cualesquiera (de otra compañía o de un modelo que el usuario no puede
    leer) devuelve sus nombres en la respuesta y en la tarjeta. La ejecución fallaría después con sus permisos, pero
    el plan se puede cancelar sin ejecutarlo.
- **Quién:** los usuarios con AI Writer, directamente por `/mcp` (`tools/call` de `safe_plan_request`) o a través del
  modelo en el chat.
- **Impacto:** permite enumerar nombres de registros que el usuario no puede leer, de cinco en cinco, cancelando
  después cada plan. Solo el nombre (y la dirección en el acuse), no otros campos.
- **Cómo comprobarlo:** como AI Writer sin acceso a un modelo (o a los registros de otra compañía), pedir por `/mcp`
  un plan `unlink` sobre ese modelo con unos ids: la respuesta trae sus nombres. Después, cancelar el plan.
- **Corrección sugerida:** leer los nombres con los permisos de quien ve la tarjeta y mostrar el id de lo que no puede
  leer; y, mejor aún, rechazar al proponer un plan sobre registros que el usuario no puede leer.
- **En nuestra instalación:** corregido, en la tarjeta del plan y en la de acuse: los nombres se leen con los permisos
  del usuario y lo que no puede leer sale con su id. La prueba con dos compañías solo la hicimos en el laboratorio.

### PNS-123 — El SSE de `/mcp*` mete el código del agente de la URL en el JSON sin escapar

- **Gravedad:** Baja · **Verificación:** test en el laboratorio; réplica · **Módulo:** pns_ai_mcp · **En 3.1.973:**
  también.
- **Ubicación:** `pns_ai_mcp/controllers/main.py:532-536` (el mensaje de `_bind_mcp_agent` va dentro de una cadena
  JSON escrita a mano).
- **Comportamiento:** si el código de agente de la URL no es válido, el error lo repite sin escapar: un código con
  comillas rompe el JSON o le añade campos.
- **Impacto:** la respuesta solo la recibe quien hace la petición. Robustez.
- **Corrección sugerida:** serializar el cuerpo con `json.dumps`.
- **En nuestra instalación:** corregido.

### PNS-124 — `session_file` deja pasar siempre al creador del adjunto

- **Gravedad:** Baja · **Verificación:** test en el laboratorio; réplica (por HTTP y en la interfaz) · **Módulo:**
  pns_ai_mcp (relacionado con PNS-21 y PNS-82) · **En 3.1.973:** también.
- **Ubicación:** `pns_ai_mcp/controllers/session_file.py:21-36` (`_may_read`).
- **Comportamiento:** el creador del adjunto lo descarga siempre, aunque ya no pueda leer el registro del que cuelga.
  El core solo se fía del creador si el adjunto no está ligado a un registro (`ir.attachment.check`).
- **Impacto:** un usuario que pierde el acceso a una sesión o a un registro sigue descargando sus adjuntos.
- **Corrección sugerida:** el criterio del core: el creador solo si el adjunto no tiene `res_model` ni `res_id`.
- **En nuestra instalación:** corregido.

### PNS-125 — Las rutas del Chatboo devuelven el texto de la excepción

- **Gravedad:** Baja · **Verificación:** test en el laboratorio; réplica · **Módulo:** pns_ai_chatboo (PNS-71 solo
  cubría `check_health`; relacionado con PNS-40) · **En 3.1.973:** también.
- **Ubicación:** `pns_ai_chatboo/controllers/chatboo.py:228-744`: 23 `str(e)` en 19 rutas, 5 de ellos de `UserError`
  (`:669`, `:685`, `:703`, `:727` y `:744`).
- **Comportamiento:** los errores internos llegan al navegador con su texto. Por la misma vía: el turno asíncrono
  guarda `str(exc)` en `chatboo.async.request.error`, que se ve en la burbuja («🛑 MCP engine error») y viaja en el
  evento `done`, y `fx.error` de `check_health` lleva el nombre o la URL de la fuente y el error de la descarga.
- **Impacto:** detalles internos (consultas, rutas, nombres) a la vista del usuario.
- **Corrección sugerida:** un mensaje genérico con el detalle en el log, salvo en `UserError`.
- **En nuestra instalación:** corregido en las rutas de `chatboo.py`; el error del turno asíncrono y `fx.error`,
  sin corregir.

### PNS-126 — El menú «Chatboo» falla sin Ajustes, y la URL de la acción falla a cualquiera

- **Gravedad:** Baja (sin efecto de seguridad) · **Verificación:** réplica (navegador) y lectura de código ·
  **Módulo:** pns_ai_chatboo · **En 3.1.973:** no (`chatboo_overlay.js` es propio de la serie 17).
- **Ubicación:** `pns_ai_chatboo/views/chatboo_menus.xml:5-16` (acción cliente `chatboo.action` y menú);
  `static/src/js/chatboo_overlay.js:34-38` (`CHATBOO_TAGS`), `:190-205` (`loadChatbooActionIds`) y `:279-292`
  (sustitución de `doAction`).
- **Comportamiento:** la etiqueta `chatboo.action` no está en el registro de acciones del cliente; el panel se abre
  porque el overlay intercepta `doAction`. Para reconocer el clic del menú por su id, el overlay lee
  `ir.actions.client`, que en Odoo 17 solo lee Ajustes: un usuario sin Ajustes recibe un `AccessError`, que se
  descarta en silencio, y el clic acaba en «Error del cliente de Odoo» (`KeyNotFoundError: Cannot find chatboo.action
  in this registry`). Al recargar una URL con esa acción, Odoo llama a su `doAction` interno, no al del overlay, y el
  error sale a cualquier usuario, también con Ajustes.
- **Impacto:** los usuarios sin Ajustes no pueden abrir el Chatboo desde el menú (sí desde el icono de la barra
  superior); un error en pantalla al recargar.
- **Corrección sugerida:** registrar las tres etiquetas en el registro de acciones del cliente, con una acción que
  abra el panel, y reconocer la acción por su etiqueta, sin leer `ir.actions.client` desde el navegador.
- **En nuestra instalación:** sin corregir.

### PNS-127 — La clave MCP generada queda en claro en el asistente de claves

- **Gravedad:** Media · **Verificación:** réplica (consultas de solo lectura) y lectura de código · **Módulo:**
  pns_ai_mcp (relacionado con PNS-33, PNS-84 y PNS-108) · **En 3.1.973:** también (archivo idéntico).
- **Ubicación:** `pns_ai_mcp/models/mcp_api_key_wizard.py:113-116` (`generate` escribe la clave en `generated_key` del
  registro del asistente) y `:33-38` (el campo; su ayuda dice «it is not stored in plain text»);
  `security/ir.model.access.csv:41` (AI Administrator).
- **Comportamiento:** la clave se muestra una vez, pero queda guardada en claro en la tabla `ai_api_key_wizard` hasta
  que el autovacuum borra los registros transitorios. Si el autovacuum no se ejecuta (por ejemplo, sin hilos de
  cron), no se borra nunca. En la réplica, todas las filas del asistente tenían la clave en claro.
- **La clave importada:** `manual_key` (`:61-64`) es un `fields.Char` sin `store=False` de un modelo transitorio
  (`:16`), así que se guarda en la fila del asistente. El botón «Import existing Key» es de tipo `object`
  (`views/mcp_api_key_wizard_views.xml:92-95`), así que el cliente guarda el registro antes de llamar al método, y la
  importación (`mcp_api_key_wizard.py:98-108`) no vacía el campo. Además, el formulario lo muestra en claro
  (`password="False"`, `views/mcp_api_key_wizard_views.xml:77-80`). Por lectura; en la réplica no lo comprobamos.
- **Impacto:** la clave MCP, que abre el MCP y el Chatboo como ese usuario, queda en la base de datos y en sus copias
  de seguridad. Se lee también desde la caja A en 3.1.996, por la vía del campo `Reference` de PNS-108 (§3.5).
- **Cómo comprobarlo:** generar una clave y consultar `generated_key` en `ai_api_key_wizard`.
- **Corrección sugerida:** no guardar la clave en un campo almacenado: mostrarla sin guardarla, o vaciar el campo y
  borrar el registro al cerrar el asistente; lo mismo con `manual_key`.
- **En nuestra instalación:** sin corregir. Mitigación: en la preproducción solo generamos las claves imprescindibles
  y borramos después las filas del asistente.

### PNS-128 — Ninguna ruta canjea el PIN de la mesa de claves

- **Gravedad:** Baja (funcional) · **Verificación:** lectura de código en 3.1.996; réplica · **Módulo:** pns_ai_mcp
  (relacionado con PNS-83 y PNS-84) · **En 3.1.973:** también.
- **Ubicación:** `pns_ai_mcp/models/mcp_user.py:784-812` (`_redeem_key_pin`); en el código publicado nada lo llama
  (ni rutas, ni botones, ni sus tests).
- **Comportamiento:** la mesa de claves genera PIN y la configuración los ofrece, pero ninguna parte del flujo los
  canjea: una aplicación no puede entrar con un PIN. La mesa sigue guardando claves en el navegador (PNS-84) para un
  flujo que no se puede completar.
- **Impacto:** funcional; amplía sin uso la exposición de PNS-84. PNS-83 sigue corregido: el método es privado.
- **Corrección sugerida:** publicar la ruta que canjea el PIN, con los límites de PNS-83, o retirar la mesa y las
  opciones del PIN.
- **En nuestra instalación:** sin corregir.

### PNS-129 — La tarjeta del plan sale en inglés en el Chatboo

- **Gravedad:** Baja · **Verificación:** réplica (observado); lectura de código · **Módulos:** pns_ai_mcp,
  pns_ai_chatboo · **En 3.1.973:** no comprobado en 3.1.973 (allí la traducción va por otro camino).
- **Ubicación:** `pns_ai_mcp/controllers/safe_plan_describe.py:224`, `:354` y `:357` (`_()` en
  `describe_safe_plan` y sus ayudantes, que reciben `env`); `pns_ai_chatboo/models/chatboo_job.py:223` (el turno
  corre en un hilo propio, sin petición HTTP).
- **Comportamiento:** «Modify 1 record in «…»» y «on «…»» salen en inglés, aunque tienen traducción en
  `pns_ai_mcp/i18n/es.po`. `_()` busca el idioma en el contexto de quien llama o en la petición, y en el hilo del
  turno no lo encuentra. La etiqueta de un campo («Job Position») también sale en inglés, probablemente por lo mismo
  (sin verificar). `_ack_tr` (`:380`) ya lo resuelve con `env._` para el acuse.
- **Corrección sugerida:** `env._()` en `describe_safe_plan` y sus ayudantes.
- **En nuestra instalación:** sin corregir.

### PNS-130 — El evento `endpoint` de `/mcp/sse` va en JSON: los clientes SSE estándar no conectan

- **Gravedad:** Baja (compatibilidad) · **Verificación:** réplica con dos clientes MCP · **Módulo:** pns_ai_mcp ·
  **En 3.1.973:** también (archivo idéntico).
- **Ubicación:** `pns_ai_mcp/controllers/main.py:559-561` (`data: {"url": …}`; el comentario de `:526` dice que es
  para Antigravity); `utils/session_store.py:128-133` (la URL).
- **Comportamiento:** el transporte SSE de MCP espera la URL en texto en el evento `endpoint`. Un cliente estándar
  tomó el JSON como una URL relativa y llamó a `POST /mcp/%7B%22url%22:…/message`, con 404. Un cliente que acepta las
  dos formas sí conecta.
- **Corrección sugerida:** enviar la URL en texto, y el JSON solo a los clientes que lo necesiten.
- **En nuestra instalación:** sin corregir.

### PNS-131 — Turno con imagen sin proveedor con el rol `vision`: un error engañoso

- **Gravedad:** Baja · **Verificación:** réplica (observado); lectura de código · **Módulos:** pns_ai_mcp,
  pns_ai_chatboo (relacionado con PNS-110) · **En 3.1.973:** también (`provider_fit.py` y el motor, idénticos).
- **Ubicación:** `pns_ai_mcp/utils/agent_engine.py:1034` y `models/ai_execution_engine.py:896-897` (un turno con
  imagen pide `vision`); `utils/provider_fit.py:17-26` (solo vale un proveedor con ese rol);
  `data/ai_provider_role_data.xml:21-29` (el rol `vision`, sin alternativa); `ai_execution_engine.py:256-286` (la
  cadena queda vacía) y `:296-300` (sin error si no había ningún proveedor con el rol); `utils/agent_engine.py:1055`,
  `:1074` y `:1147-1153` (el mensaje); `pns_ai_chatboo/utils/document_reading.py:56-69`.
- **Comportamiento:** si ningún proveedor tiene el rol `vision`, `get_providers_for_agent` devuelve una cadena vacía
  sin error, el bucle de proveedores del turno no se ejecuta y el turno termina con el mensaje de `:1147`, sin la
  lista de errores por proveedor, que está vacía (`:1148-1153`). En español, «Fallaron todos los proveedores del
  agente «pns_ai_chatboo».» (`pns_ai_mcp/i18n/es.po:4266-4267`), en 0 s y con 0 tokens: parece que los proveedores
  han fallado, cuando no se llamó a ninguno. En el log, la transcripción de la imagen deja además un WARNING con traza
  (`document_reading.py:67-69`).
- **Corrección sugerida:** un mensaje que diga que ningún proveedor tiene el rol y dónde se configura.
- **En nuestra instalación:** sin corregir.

### PNS-132 — Proveedor fuera de la cadena por su tope mensual, sin aviso

- **Gravedad:** Baja · **Verificación:** réplica (observado); lectura de código · **Módulos:** pns_ai_mcp,
  pns_ai_chatboo (relacionado con PNS-29) · **En 3.1.973:** el motor, también (idéntico); la cabecera del chat, no
  comprobado en 3.1.973.
- **Ubicación:** `pns_ai_mcp/models/ai_execution_engine.py:260` y `:341-344` (`_without_capped`);
  `models/ai_provider.py:1128-1135` (`spend_cap_reached`); la cabecera del chat:
  `pns_ai_chatboo/controllers/chatboo.py:1108-1121` (`_resolve_active_provider`, de `check_health`) y
  `static/src/js/chatboo_app.js:721-725` (`_syncSelectedProviderHeader`).
- **Comportamiento:** el tope funciona: al llegar a su tope del mes, el proveedor sale de la cadena. Pero sin aviso:
  los turnos pasan al siguiente sin failover registrado y la cabecera del chat sigue mostrando el proveedor con el
  tope. Si el otro falla, el error dice «Fallaron todos los proveedores» con un solo nombre. La cabecera tampoco sigue
  al proveedor que responde cuando hay failover.
- **Corrección sugerida:** avisar en la respuesta y en el historial cuando un proveedor se salta por su tope, y
  mostrar en la cabecera el proveedor que respondió.
- **En nuestra instalación:** sin corregir.

---

## 5. Qué hemos probado y qué no

### 5.1 Salvedad: lo que no hemos vuelto a revisar en 3.1.996

La serie 17 la hemos trabajado corrección a corrección: no hemos comparado 3.1.973 con 3.1.996 en el código que
nuestras correcciones no tocan. Por eso:
- **64 de los 72 corregidos** (lista A de §3.1) conservan el estado del informe de 3.1.973 sin haberlos vuelto a
  revisar en 3.1.996. Los damos por corregidos con esta salvedad. Los otros 8 sí los hemos comprobado (§3.2).
- Tampoco hemos vuelto a revisar las observaciones 1 a 13 y la petición de la entrega del 16/10, los cuatro corregidos
  sin número de §5.3 del informe de 3.1.973 que no cierran métodos públicos, el anexo de PNS-26 y las observaciones
  menores heredadas (§6.3), salvo donde se indica.
- **Todos los abiertos y aceptados** de PNS-01 a PNS-114 sí los hemos comprobado en el código de 3.1.996: ninguno está
  corregido.

### 5.2 Qué hemos probado

- **Revisión del código de 3.1.996:**
  - lo que tocan nuestras correcciones, una por una, frente a 3.1.973;
  - el código que solo se activa en Odoo 15 o superior y que en la serie 14 no se ejecuta: la inyección de vistas,
    los assets, las rutas JSON y el cliente del Chatboo. El JavaScript, por riesgo y no entero: primero un inventario
    de los puntos peligrosos (lo que mete HTML, lo que ejecuta código, `postMessage` y marcos, el almacenamiento del
    navegador, las URL absolutas y las llamadas al servidor) y después la revisión a mano de lo que salió;
  - los abiertos y aceptados de la serie 14, comparados con 3.1.973 archivo a archivo.
- **Laboratorio** (Odoo 17.0-20260908, Python 3.10.12, bases de datos de prueba):
  - **sus tests sobre 3.1.996 sin ninguna corrección:** 249 tests, 0 fallos, 0 errores y 3 saltados por el entorno;
  - **nuestra batería sobre 3.1.996 con nuestras correcciones** (sus tests más los nuestros, con negativos por vía
    para la caja A): 613 tests, 0 fallos, 0 errores y 19 saltados;
  - **tests de la revisión del código nuevo de la serie 17:** 56 tests que afirman el comportamiento seguro. Sobre
    3.1.996 sin nuestras correcciones, 17 en rojo; con ellas, 2 en rojo: el de PNS-120, que aceptamos, y uno de
    preparación.
- **Réplica local de una copia de una base de datos de un cliente** (neutralizada; core 17.0-20260908):
  - instalación de 3.1.996 sin correcciones, uso con datos (sesiones, páginas del lienzo, claves) y actualización a
    nuestra versión con correcciones;
  - 49 comprobaciones a mano entre el 30/11 y el 11/12/2026 (9 antes de actualizar y 40 después), con usuarios
    internos con y sin Ajustes y AI Administrator, y un usuario de portal; Chrome con su consola; dos clientes MCP (uno
    de escritorio y uno propio) por HTTP y por SSE;
  - **proveedor de IA real:** Google Gemini por el protocolo compatible con OpenAI, con dos modelos, con failover y
    con topes de tokens;
  - resultado: todas en OK, observadas o no aplicables, salvo las de §5.3.
- **Implantación en una preproducción** (Odoo 17, 11/12/2026): instalación limpia de los tres módulos con nuestras
  correcciones, sin errores ni trazas; las tareas programadas de los módulos, desactivadas hasta revisarlas; prueba
  de humo (inicio de sesión, el Chatboo y un turno con el proveedor real).

### 5.3 Lo que no hemos probado o no fue concluyente

- **PNS-119 en la réplica:** no conseguimos que el modelo escribiera el HTML de la prueba; que la tarjeta real no se
  pinte está probado en el laboratorio. Que el mensaje no se pinta encima de ella, por lectura del código.
- **PNS-118, recarga fuera de Autorizaciones:** sin probar en la réplica; por lectura de código y con test en el
  laboratorio.
- **PNS-122 y la tarjeta de acuse con dos compañías:** no aplicable en la réplica (una sola compañía); probado en el
  laboratorio.
- **PNS-116 en la interfaz:** no se ve con Gemini (su catálogo no trae título); probado en el laboratorio.
- **PNS-83 y PNS-84, la parte del PIN:** no aplicable: en 3.1.996 nada canjea el PIN (PNS-128).
- **PNS-121, la marca a un id que no existe:** en la réplica el turno se cortó porque el servidor de la réplica se
  recargó por `limit_time_real` (120 s por defecto; ver §6.1, 16); cubierto por test en el laboratorio. La marca a un
  registro que el usuario no puede leer sí se probó en la réplica.
- **PNS-104 y PNS-105:** «no aplica» por lectura del core de Odoo 17, sin una prueba específica.
- **PNS-131:** el mensaje lo vimos en la réplica; el camino que lo produce, por lectura del código.
- **PNS-112:** comprobado que el código es el mismo; sin probar con el core de Odoo 17.
- **PNS-70:** en Odoo 17 los dos Chart.js son de la serie 4 (4.3.0 el del core y 4.4.8 el del Chatboo), así que la
  colisión de API de la serie 14 no se da; el efecto sin nuestra corrección está por confirmar. Con ella, los dos
  conviven: las vistas de gráfico de Odoo y los gráficos del chat se pintan sin errores.
- **PNS-129 y la cabecera de PNS-132:** no comprobado en 3.1.973.
- **Otros protocolos** (Anthropic, OpenAI nativo, el de decisión) y la voz: no probados con un proveedor real.
- **Actualización desde la serie 14:** fuera de este informe (§3.4).
- **Otras versiones de Odoo:** solo Odoo 17 con el core 17.0-20260908.

Les comunicaremos cualquier resultado posterior que cambie lo dicho en este informe.

---

## 6. Observaciones menores

Sin número. Ninguna es urgente; las recogemos para una próxima versión. Salvo donde se indica, no tienen efecto de
seguridad.

### 6.1 Vistas en la serie 17

**Réplica con el proveedor real:**

1. **Fechas en UTC.** La página del lienzo y el `.xlsx` muestran las fechas y horas sin convertir a la zona del
   usuario.
2. **Título de la página.** Lo elige el modelo, aunque la petición dé otro. Al volver a maquetar, la cabecera visible
   y el `<title>` de la descarga los escribe Design y pueden no coincidir con el título de la sesión; una edición con
   «no cambies los datos» conserva los datos (el servidor los vuelve a escribir), pero no la presentación.
3. **`changes_info` con escapes.** Se guarda con `json.dumps(…, default=str)` sin `ensure_ascii=False`
   (`pns_ai_mcp/models/safe_operation.py:503-504`), y la ficha del plan muestra los cambios propuestos con `\uXXXX`.
4. **Confirmación por un tercero.** Si un AI Administrator confirma desde Autorizaciones, el aviso del bus solo retira
   la tarjeta del usuario (`_dropSafePlanCard`, `pns_ai_chatboo/static/src/js/chatboo_app.js:1893`); el acuse
   (`_finishVerificationOutcome`, `:1797`) solo sale al confirmar desde la tarjeta. El usuario no ve ningún aviso en
   el chat.
5. **Campos Html en la tarjeta.** En Odoo 17, `description` de `calendar.event` es Html: el modelo propuso un valor con
   `<p>` y la tarjeta lo pinta como texto.
6. **La palabra «HTML» crea un chip vacío.** La expresión de formatos pedidos
   (`pns_ai_mcp/utils/artifact_export_request.py:45-48`) toma «html» como formato y, con filas en el turno, sale un
   chip de exportación de 0 bytes, sin adjunto.
7. **Herramientas aunque el usuario diga que no.** Una respuesta de solo texto en la primera ronda se bloquea y se pide
   otra (`_tool_loop_blocked_no_tool`, `pns_ai_mcp/utils/engine_turn_close.py:233`; `NO_TOOL_FINAL_NUDGE`,
   `utils/agent_stream_text.py:112`), también cuando el usuario ha pedido no consultar nada: cada turno de solo texto
   cuesta dos peticiones, y una vez la burbuja mostró la segunda respuesta en lugar de la primera, que era la
   correcta. Ejecutar código pese a «Sin consultar Odoo» es de la misma familia (§6.3, 25).
8. **Un 429 de cuota** se muestra como «No se pudo contactar con el proveedor de IA».
9. **Un «>» de más** delante del código en línea de la burbuja. No está en la respuesta del modelo ni en el mensaje
   guardado: lo añade el pintado.
10. **`skip_sync_fallback` no hace nada.** Solo se copia en la configuración
    (`pns_ai_mcp/utils/engine_turn_messages.py:174`) y nadie lo lee; su ayuda (`models/ai_agent.py:1636-1640`) promete
    un reintento sin streaming que no existe.
11. **Elegir proveedor no quita el failover.** El turno pone el elegido primero y el resto de la cadena detrás
    (`pns_ai_mcp/utils/agent_engine.py:1060-1065`): si el elegido falla, se gasta la cuota del otro sin que el usuario
    lo sepa. Lo vimos en la réplica: con el proveedor elegido, un 429 y un 503 pasaron al otro de la cadena.
12. **El enrutado por palabras clave no tiene en cuenta la negación.** «No abras el lienzo ni crees ninguna página»
    activa `page_tab`: el índice busca palabras completas (`pns_ai_mcp/utils/domain_index.py:147`) y «lienzo» y
    «página» son disparadores. Una sesión con una página abierta mantiene `page_tab` en todos sus turnos. Misma
    familia que el idioma de `page_tab` (§6.3, 14).
13. **«Close» del panel de compartir, en inglés.** `_share_head` usa `_('Close')`
    (`pns_ai_chatboo/models/chatboo_canvas.py:383`), y la entrada de `es.po` solo lleva la marca de JavaScript, así que
    no se carga como traducción de Python; «Copy link», del mismo panel, sí sale traducido.
14. **Design inventa cifras.** Con filas de nombres y fechas, la página salió con una tarjeta de total y un gráfico de
    barras sobre los nombres. Las reglas de Design no le impiden poner cifras donde las columnas no son numéricas.
15. **Fallo de serialización capturado en `ai_log`.** Con peticiones MCP simultáneas, el volcado previo al registro
    (`pns_ai_mcp/models/ai_log.py:726`) dio un fallo de serialización, que se registra como WARNING con traza (`:730`);
    la petición respondió bien y la fila se creó.
16. **Turnos largos y `limit_time_real`.** El stream del Chatboo espera hasta 600 s
    (`pns_ai_chatboo/controllers/chatboo.py:921`), y el `limit_time_real` por defecto de Odoo es de 120 s
    (`odoo/tools/config.py:355-357`). Con hilos (`workers = 0`), una petición que pasa el límite hace que el servidor
    entero se recargue y corta a todos los usuarios (`odoo/service/server.py:494-498` y `:683-697`); en la réplica
    ocurrió 5 veces. Con workers, se mata el worker de esa petición (`:958-967`). **Sugerimos** documentar en la
    instalación un `limit_time_real` de 600 s o más, o que cada petición del chat quede por debajo del límite.
17. **Otros detalles:**
    - `/delete-skill` con un guion bajo en el nombre no casa con el patrón del cliente y va al motor como un mensaje,
      sin aviso al usuario;
    - cada carga de las librerías del Chatboo pide sus `.map` (`chart.umd.js.map` y `jspdf.umd.min.js.map`), que no
      vienen en el paquete: 404 con las herramientas del navegador abiertas;
    - con un solo proveedor y sin cadena, un `ReadTimeout` de 45 s acaba el turno con «Fallaron todos los proveedores»;
      con dos y sin cadena, el turno pasa al otro sin aviso;
    - el Chatboo crea una sesión vacía al abrirse sin sesiones o con dos «Nuevo» seguidos;
    - «Probar conexión» deja guardado en el proveedor el modelo del formulario;
    - la hora de la burbuja del usuario es la del final del turno, no la del envío.

**Revisión del código de la serie 17:**

18. **`'list'` en una acción.** `pns_ai_mcp/models/res_config_settings.py:159` devuelve `'list'` con
    `ODOO_VERSION >= 17`, frente al umbral 18 de `pns_base/utils/version_gates.py:16`. Sin efecto: la acción abre
    igual.
19. **`@web/core/user` sin uso** (`pns_ai_mcp/static/src/js/pns_web_paths.js:44-62`), con un comentario que no
    corresponde a Odoo 17.0. Sin efecto conocido.
20. **`mcp_context_list.css` repetido** en los assets de `pns_ai_mcp/__manifest__.py`.
21. **El convertidor de `attrs` trabaja sobre el texto del arch** (`_auto_convert_attrs`,
    `pns_base/models/ir_ui_view_patch.py:409-413`), no sobre sus atributos XML: reescribe `attrs="{…}"` también dentro
    de un texto, no reconoce `attrs=" {…}"` y deja un atributo repetido si ya hay uno fijo con la misma clave. Hoy no
    afecta a ninguna vista de los módulos; lo alcanzaría una vista futura o un administrador que escribe vistas.
22. **`name_get()` directo** en `where_it_is` (`pns_ai_mcp/utils/record_label.py:35`): funciona, pero da un
    `DeprecationWarning` en el log.
23. **Suscripciones del bus que no se quitan** en `pns_ai_chatboo/static/src/js/chatboo_app.js:469-474` (Odoo 17 no
    tiene `unsubscribe`). Sin efecto: el componente se monta una sola vez.
24. **Enlaces de los chips sin filtro de esquema** (`t-att-href`, `pns_ai_chatboo/static/src/xml/chatboo_app.xml:126`,
    `:174` y `:186`). Hoy solo les llegan URL del servidor.
25. **`localStorage` sin separar por usuario:** el proveedor elegido, los no leídos, la voz y el diseño de los paneles
    pasan al siguiente usuario del mismo navegador. Sin datos de negocio.
26. **`esc` de reserva sin comillas** (`pns_ai_chatboo/static/src/js/chatboo_app.js:2338-2341`): solo actúa si falta
    `ChatbooContextStats`, cuyo `esc` sí escapa las comillas.
27. **Búsquedas por `id` o atributo que el HTML del modelo puede imitar:** las estadísticas del contexto
    (`pns_ctx_stats`) y el `data-msg-index` del lienzo (el botón puede pedir el lienzo con otra pregunta de la sesión
    propia). Misma causa que PNS-119.
28. **Autorizaciones [seguridad, aceptado]:** la descripción del plan se escribe una vez, con los permisos de su dueño:
    el AI Administrator que la ve en Autorizaciones puede leer nombres que él no podría leer. Y si confirma desde
    Autorizaciones, la tarjeta de acuse muestra lo que puede leer él, no el dueño.
29. **La caja A con uid 1 [seguridad, aceptado]:** si quien llama ya corre como superusuario, la caja A corre en `su` y
    no aplica ninguna protección. Solo llega a ella el código que ya corre como uid 1. Igual en la serie 14.
30. **Otros detalles del servidor:**
    - la inyección de las pantallas de revisión no pasa por `_postprocess_access_rights`: hoy sin efecto, porque no
      tienen grupos;
    - la vista previa de una importación no vacía los `postcommit` pendientes (como mucho, un aviso del bus);
    - `_persist_cache_isolated` (`pns_ai_mcp/models/ai_agent.py`) confirma en un cursor propio;
    - el testigo del lienzo queda sin `reset` si algo falla entre la apertura y el `try` del trabajo (sin efecto: el
      hilo muere con el trabajo);
    - el botón del lienzo de una tabla escrita por el modelo cuesta una llamada al proveedor de diseño;
    - avisos al cargar los modelos: dos campos con la misma etiqueta en `ai.log` («Client») y en `ai.trusted.action`
      («Model»).

### 6.2 PNS-75: la copia en texto plano

Cuando el mensaje no tiene `clip_data`, el botón «Copiar» copia el texto plano de la respuesta
(`htmlToPlainExportText`, `pns_ai_chatboo/static/src/js/chatboo_export.js:2196-2207`), sin tabuladores y sin
neutralizar fórmulas. No es la copia TSV de PNS-75, que está corregida, pero un texto que empiece por `=` y se pegue en
una hoja de cálculo se interpretará como fórmula. **Sugerimos** aplicar también ahí la neutralización de
`clipCellText`.

### 6.3 Heredadas de la serie 14

Siguen las observaciones 1 a 22 y 24 a 28 de §8 del informe de 3.1.973, con su numeración. No las hemos vuelto a
revisar en 3.1.996, salvo:
- **13 (el aviso del botón Canvas):** el texto «No page was built. The reason is in the AI History.» sigue
  (`pns_ai_chatboo/models/chatboo_canvas_job.py:133` y `:156`) y remite a un menú que no existe;
- **27 (comentario de `security.xml`):** sigue igual (`pns_ai_mcp/security/security.xml:12-18`).
