# Inventario de hallazgos sobre 17.0.3.1.996: base del informe al fabricante de la 17

- **Fecha:** 11/12/2026.
- **Objeto:** estado de cada hallazgo de la evaluación de los `pns_*` frente a lo que hay en la rama `17.0`: los módulos
  del fabricante `pns_base` 17.0.1.2.92, `pns_ai_mcp` 17.0.3.1.996 y `pns_ai_chatboo` 17.0.2.1.597 (R17) y los
  parches de Seges (merge `7ecb9e0`). Es la base del informe al fabricante, de la nota interna y del manual de la 17.0.
  No es la redacción del informe.
- **Equivale a:** `14.0:docs/pendiente/informe_3973/estado_hallazgos_3973.md` (eh), con la misma estructura y una
  columna más para la versión 3.1.996 y otra para la validación.
- **Rama al hacerlo:** `17.0`, HEAD `a14e964`.
- **Método:** solo lectura de documentos y del código de R17 (`/home/soporte/pns_fabricante/17.0_17.0.3.1.996`, frente a
  `/home/soporte/pns_fabricante/3.1.973`). No se ha ejecutado nada. Cada fila combina:
  - **eh N:** la fila de la 14, en el número de línea N de `estado_hallazgos_3973.md` de `origin/14.0`;
  - **clas N:** `clasificacion_parches_pns_ai_17_3996.md` (parches vivos, §4; retirados, §5; no aplica, §6);
  - **reg N:** `parches_pns_ai.md` (registro de parches de la 17);
  - **f1 N** y **f2 N:** `fase1_pns_ai_17_3996.md` y `fase2_pns_ai_17_3996.md`;
  - **rest N:** `restos_pns_ai_17.md`;
  - **stg N:** `staging_pns_ai_17.md` (resultados de las S en la sección 6; observaciones en la 7.1);
  - **§8.1** y **§8.2** de este documento: lo comprobado en el código de R17 al redactarlo.
- **Salvedad: lo heredado de 3.1.973** (como la §7.1 del informe 3973, «Qué hemos probado y qué no»). La 17 se ha
  trabajado parche a parche: no hay una comparación de 3.1.973 con 3.1.996 del código que los parches no tocan. Las
  filas con **HER** en la columna «3.1.996» toman el estado de 3.1.973 sin volver a mirarlo en 3.1.996. En el informe,
  las corregidas van como corregidas con esta salvedad. Los PNS aceptados y abiertos sí se han comprobado en R17
  (§8.1); las observaciones abiertas de la 14 (1.ª entrega: 6, 7 y 13 y la petición de §5) y las filas sin número
  abiertas del §3 son HER.
- **Sin datos de clientes:** las pruebas citadas son de la réplica local del staging y del laboratorio.

**Columnas:**

- **G. (gravedad):** C, Crítica · A, Alta · M, Media · B, Baja · obs, observación · —, sin gravedad. La de la 14 (eh),
  salvo en el §4.
- **3.1.973:** el estado en eh. COR, corregido · PAR, parcial · SC, sin cambio · AB, abierto · NA, no aplica · CF879,
  corregido y verificado en 3.1.879, no revisado en 3.1.973 · CF782, corregido en 3.1.782, no revisado después. En el
  §4, si el defecto también está en el código de 3.1.973.
- **3.1.996:** el estado en R17.
  - **COR·R17:** corregido por el fabricante y comprobado en R17 (código o test de no regresión T0).
  - **PAR·R17:** corrección parcial del fabricante, comprobada en R17.
  - **SC·R17:** el código del fabricante sigue igual en R17 (comprobado); el defecto sigue.
  - **AB:** abierto en el código del fabricante.
  - **REG:** corregido en 3.1.973 y vuelto a abrir en la 17.
  - **NA17:** no aplica en la 17.
  - **HER:** heredado de 3.1.973, no revisado en 3.1.996 (véase la salvedad).
- **Seges:** parche de la rama que lo corrige (pN), retirado porque lo cubre el fabricante (ret. pN), que no aplica en
  la 17 (NA pN) o «—» (sin parche).
- **Validación:** «lab» (validado en el laboratorio, `parches_pns_ai.md`) y la comprobación del staging (S-nn, con su
  resultado en stg, sección 6). T0: test de no regresión de un parche retirado. Las excepciones se dicen en la celda:
  «hueco», «bloq.» (bloqueada), «NA» (no aplica) u «obs.» (observado).
- **Inf. (sección del informe al fabricante de la 17, propuesta):** el §3 es una tabla del estado en 3.1.996 de los
  hallazgos de la 14 y remite al informe de la 14 para el detalle (§7, punto 15). Comunicados: PNS-01 a PNS-96 y las
  observaciones 1 a 13 (1.ª entrega). PNS-97 a PNS-114 y las filas sin número del §3 no están comunicados (informe
  3973: redactado, pendiente de envío).
  - **§3C:** hallazgo de la 14 corregido por el fabricante. Va en la tabla, sin comentario.
  - **§3S:** sigue en 3.1.996 y Seges lo corrige en su instalación. Se describe la corrección sin código.
  - **§3AA:** sigue; Seges acepta el riesgo.
  - **§3A:** sigue, sin parche ni aceptación.
  - **§3R:** corregido en 3.1.973 y vuelto a abrir en la 17.
  - **§3NA:** no aplica en la 17 (se dice en una línea).
  - **§4:** hallazgo nuevo de la 17, con ficha.
  - **§5:** observación sin número.
  - **—:** fuera del informe (§6 de este documento).

## 1. Resumen

Filas: 111 en el §2, 101 en el §3 y 18 en el §4 (230 en total). PNS con número: 132 (PNS-01 a PNS-132).

**PNS-01 a PNS-114, por estado en 3.1.996 y gravedad:**

| Estado en 3.1.996 | Total | C | A | M | B | obs | — |
|---|---|---|---|---|---|---|---|
| COR·R17 (corregido por el fabricante, comprobado en R17) | 8 | 1 | 2 | 4 | 1 | 0 | 0 |
| HER (heredado de 3.1.973, no revisado en 3.1.996) | 64 | 5 | 21 | 20 | 18 | 0 | 0 |
| PAR·R17 (parcial del fabricante, comprobado en R17) | 3 | 0 | 0 | 1 | 2 | 0 | 0 |
| SC·R17 (sin cambio, comprobado en R17) | 31 | 5 | 9 | 7 | 10 | 0 | 0 |
| AB (abierto) | 1 | 0 | 1 | 0 | 0 | 0 | 0 |
| REG (reabierto en la 17) | 1 | 0 | 0 | 0 | 1 | 0 | 0 |
| NA17 (no aplica en la 17) | 6 | 0 | 2 | 1 | 3 | 0 | 0 |
| **Total** | **114** | 11 | 35 | 33 | 35 | 0 | 0 |

**PNS-115 a PNS-132 (propios de la 17):** todos AB en el código del fabricante: 9 con parche de Seges,
1 aceptado sin parche (PNS-120) y 8 sin parche (resto R del staging). Gravedad: 4 Media (PNS-119, PNS-121,
PNS-122 y PNS-127) y 14 Baja.

**Todas las filas, por sección del informe y gravedad:**

| Informe | Total | C | A | M | B | obs | — |
|---|---|---|---|---|---|---|---|
| §3C (corregido por el fabricante) | 91 | 7 | 26 | 26 | 21 | 0 | 11 |
| §3S (abierto · corregido por Seges) | 25 | 5 | 7 | 5 | 4 | 1 | 3 |
| §3AA (abierto · aceptado por Seges) | 10 | 0 | 2 | 3 | 4 | 0 | 1 |
| §3A (abierto) | 13 | 0 | 1 | 2 | 6 | 0 | 4 |
| §3R (reabierto) | 1 | 0 | 0 | 0 | 1 | 0 | 0 |
| §3NA (no aplica en la 17) | 7 | 0 | 2 | 1 | 3 | 0 | 1 |
| §4 (nuevo de la 17, con ficha) | 18 | 0 | 0 | 4 | 14 | 0 | 0 |
| §5 (observación) | 28 | 0 | 0 | 0 | 4 | 8 | 16 |
| — (fuera del informe) | 37 | 0 | 0 | 0 | 0 | 2 | 35 |
| **Total** | **230** | 12 | 38 | 41 | 57 | 11 | 71 |

## 2. Comunicados en la 1.ª entrega (PNS-01 a PNS-96, observaciones 1 a 13 y sin número)

| Id | G. | Título | 3.1.973 | 3.1.996 | Seges | Validación | Inf. | Fuente |
|---|---|---|---|---|---|---|---|---|
| PNS-01 | C | Escalada de grupos por plan | PAR | SC·R17 | p12 | lab+S-04 | §3S | eh 65; clas 107 |
| PNS-02 | C | `apply_*` y quitar grupos | PAR | SC·R17 | p12 | lab+S-04 | §3S | eh 66; clas 107 |
| PNS-03 | C | Dueño cambia `status`/`user_id` de su operación | COR | HER | — | — | §3C | eh 67 |
| PNS-04 | C | `confirmed_uid` elegido por quien llama | COR | HER | — | — | §3C | eh 68 |
| PNS-05 | C | `get_safe_operation_status` sin filtro | COR | HER | — | — | §3C | eh 69 |
| PNS-06 | C | `code_body` ejecutado al guardar | COR | HER | — | — | §3C | eh 70 |
| PNS-07 | C | Métodos públicos con cursor propio… | PAR | SC·R17 | p15, p41 | lab+S-11, S-13 | §3S | eh 71; clas 108 |
| PNS-08 | A | Credenciales de `ai.api.server` legibles | COR | HER | — | — | §3C | eh 72 |
| PNS-09 | A | MCP `stdio` | COR | HER | — | — | §3C | eh 73 |
| PNS-10 | A | `skip_hardcoded_restrictions` por contexto | COR | HER | — | — | §3C | eh 74 |
| PNS-11 | A | Métodos públicos de `ai.skill`/`ai.context` en `sudo` | COR | HER | — | — | §3C | eh 75 |
| PNS-12 | A | Contextos privados expuestos | COR | HER | — | — | §3C | eh 76 |
| PNS-13 | A | `/mcp/message` sin revalidar | COR | HER | — | — | §3C | eh 77 |
| PNS-14 | A | Cachés legibles por todos | COR | HER | — | — | §3C | eh 78 |
| PNS-15 | A | HTML sin sanear | COR | HER | — | — | §3C | eh 79 |
| PNS-16 | A | Prompt injection y autoconfirmación | COR | HER | — | — | §3C | eh 80 |
| PNS-17 | A | Cabeceras en redirecciones (SSRF) | SC | SC·R17 | p19 | lab+S-10 | §3S | eh 81; clas 112 |
| PNS-18 | A | «Sin failover externo» no corta en todos los caminos | SC | SC·R17 | — | — | §3AA | eh 82; §8.1 |
| PNS-19 | A | Credenciales alcanzables por… | PAR | SC·R17 | p18 | lab+S-11, S-12, S-15 | §3S | eh 83; clas 111 |
| PNS-20 | A | Importación que sobrescribe; «Review» escribe | SC | SC·R17 | p21 | lab+S-01 | §3S | eh 84; clas 114 |
| PNS-21 | A | Exportaciones sin sesión | COR | HER | — | — | §3C | eh 85 |
| PNS-22 | M | `is_write` no centralizado | CF879 | HER | — | — | §3C | eh 86 |
| PNS-23 | A | Skills activas sin revisión | SC | SC·R17 | — | — | §3AA | eh 87; §8.1 |
| PNS-24 | A | `module.update` | COR | HER | — | — | §3C | eh 88 |
| PNS-25 | A | Doble ejecución tras failover | COR | HER | — | — | §3C | eh 89 |
| PNS-26 | A | `SAVEPOINT` del motor y `commit` de la… | SC | SC·R17 | — | T0 (2 skip) | §3A | eh 90; f1 435; reg 86 |
| PNS-27 | A | jsPDF/SheetJS con CVE | COR | HER | — | — | §3C | eh 91 |
| PNS-28 | M | CORS y `Origin` | SC | SC·R17 | — | — | §3A | eh 92; §8.1 |
| PNS-29 | M | Tope de gasto y `month_usage` | SC | SC·R17 | p33 | lab+S-08 | §3S | eh 93; clas 123 |
| PNS-30 | M | `ai.log` modificable a nombre de otro | COR | COR·R17 | ret. p30 | T0 | §3C | eh 94; clas 221 |
| PNS-31 | M | Parches globales | CF879 | HER | — | — | §3C | eh 95 |
| PNS-32 | M | Sincronización de fábrica | CF879 | HER | — | — | §3C | eh 96 |
| PNS-33 | M | Claves MCP | SC | SC·R17 | — | — | §3AA | eh 97; §8.1 |
| PNS-34 | M | Test con commit de una clave | CF782 | HER | — | — | §3C | eh 98 |
| PNS-35 | M | Fórmulas en XLSX | CF879 | HER | — | — | §3C | eh 99 |
| PNS-36 | M | Nombre de la BD por `.format` | COR | COR·R17 | ret. p23 | T0 | §3C | eh 100; clas 220; f2 439 |
| PNS-37 | M | Papelera del diario y borrado por plan | SC | SC·R17 | p17 | lab+S-06 | §3S | eh 101; clas 110 |
| PNS-38 | M | Conocimiento de fábrica | CF879 | HER | — | — | §3C | eh 102 |
| PNS-39 | M | Desviaciones MCP | CF879 | HER | — | — | §3C | eh 103 |
| PNS-40 | M | Parámetros LLM y endpoint en el error | CF879 | HER | — | — | §3C | eh 104 |
| PNS-41 | M | `website` de todos los módulos | CF879 | HER | — | — | §3C | eh 105 |
| PNS-42 | M | Validación global de formularios | CF879 | HER | — | — | §3C | eh 106 |
| PNS-43 | B | Traducciones duplicadas | CF879 | HER | — | — | §3C | eh 107 |
| PNS-44 | B | Escrituras en `ir.module.module` | CF782 | HER | — | — | §3C | eh 108 |
| PNS-45 | B | `ImportError` silenciado | CF782 | HER | — | — | §3C | eh 109 |
| PNS-46 | B | Glosario `es_ES` | CF879 | HER | — | — | §3C | eh 110 |
| PNS-47 | B | Esperas de las fuentes FX | CF782 | HER | — | — | §3C | eh 111 |
| PNS-48 | B | Menú Settings | CF782 | HER | — | — | §3C | eh 112 |
| PNS-49 | B | Código muerto | CF879 | HER | — | — | §3C | eh 113 |
| PNS-50 | B | Tests no cargados | PAR | PAR·R17 | — | — | §3AA | eh 114; §8.1 |
| PNS-51 | B | `platform` en el sandbox | SC | SC·R17 | — | — | §3AA | eh 115; §8.1 |
| PNS-52 | B | `settings_io` | CF782 | HER | — | — | §3C | eh 116 |
| PNS-53 | C | XSS almacenado entre usuarios | COR | HER | — | — | §3C | eh 117 |
| PNS-54 | C | Confirmación sin el usuario | SC | SC·R17 | p16 | lab+S-03 | §3S | eh 118; clas 109 |
| PNS-55 | A | Aislamiento de Chatboo | COR | HER | — | — | §3C | eh 119 |
| PNS-56 | A | Inyección en el turno de otro | COR | HER | — | — | §3C | eh 120 |
| PNS-57 | A | Turnos por RPC sin clave | COR | HER | — | — | §3C | eh 121 |
| PNS-58 | A | `/chatboo/stream` sin CSRF | COR | HER | — | — | §3C | eh 122 |
| PNS-59 | A | Imágenes externas | COR | HER | — | — | §3C | eh 123 |
| PNS-60 | A | HTML del asistente sin sanear | COR | HER | — | — | §3C | eh 124 |
| PNS-61 | M | Historial escrito por el navegador | SC | SC·R17 | — | — | §3AA | eh 125; §8.1 |
| PNS-62 | M | Adjuntos sin límites | CF879 | HER | — | — | §3C | eh 126 |
| PNS-63 | M | Retención de sesiones | CF782 | HER | — | — | §3C | eh 127 |
| PNS-64 | M | Voces remotas | CF879 | HER | — | — | §3C | eh 128 |
| PNS-65 | M | Exportaciones del navegador | CF879 | HER | — | — | §3C | eh 129 |
| PNS-66 | M | Skills sin grupo | CF879 | HER | — | — | §3C | eh 130 |
| PNS-67 | M | Errores en skills financieras | COR | HER | — | — | §3C | eh 131 |
| PNS-68 | M | Migraciones que borran skills | CF879 | HER | — | — | §3C | eh 132 |
| PNS-69 | B | `SELF_*_FIELDS` como `property` | CF782 | HER | — | — | §3C | eh 133 |
| PNS-70 | A | Chart.js 4 en `window.Chart` | SC | SC·R17 | p20 | lab+S-40 | §3S | eh 134; clas 113 |
| PNS-71 | B | `check_health` expone infraestructura | CF782 | REG | p45 | lab+S-27 | §3R | eh 135; f1 733; reg 110 |
| PNS-72 | B | Librerías JS en todo el backend | CF879 | HER | — | — | §3C | eh 136 |
| PNS-73 | B | Sintaxis y `z-index` | CF879 | HER | — | — | §3C | eh 137 |
| PNS-74 | B | Código muerto del cliente | CF879 | HER | — | — | §3C | eh 138 |
| PNS-75 | B | TSV sin neutralizar fórmulas | CF782 | COR·R17 | — | — | §3C | eh 139; §8.2 |
| PNS-76 | B | Receta del agente | CF879 | HER | — | — | §3C | eh 140 |
| PNS-77 | B | Chatboo sin tests | PAR | PAR·R17 | — | — | §3AA | eh 141; §8.1 |
| PNS-78 | B | Etiquetas duplicadas en `ai.agent` | CF782 | HER | — | — | §3C | eh 142 |
| PNS-79 | B | `/mcp/message` con `SUPERUSER_ID` | CF782 | HER | — | — | §3C | eh 143 |
| PNS-80 | A | `read_progress` | CF782 | HER | — | — | §3C | eh 144 |
| PNS-81 | A | Incompatibilidades con Odoo 14 | COR | NA17 | ret. p1-p4 | — | §3NA | eh 145; §7 (4) |
| PNS-82 | A | Reclamación y borrado de adjuntos ajenos | SC | SC·R17 | p11 | lab+S-31 | §3S | eh 146; clas 106 |
| PNS-83 | A | Canje de PIN sin límite | COR | COR·R17 | ret. p10 | T0 | §3C | eh 147; clas 217 |
| PNS-84 | M | PIN y clave en tránsito | PAR | PAR·R17 | — | S-17 obs. | §3AA | eh 148; rest 118; §8.2 |
| PNS-85 | M | Caché de parámetros de skills | CF879 | COR·R17 | ret. p9 | T0 | §3C | eh 149; reg 42 |
| PNS-86 | M | Generador OpenAPI | CF879 | HER | — | — | §3C | eh 150 |
| PNS-87 | B | Pérdida de datos de consumo al actualizar | CF879 | HER | — | — | §3C | eh 151 |
| PNS-88 | B | Renombrados de 3.1.518 que faltan | SC | SC·R17 | — | — | §3AA | eh 152; §8.1 |
| PNS-89 | B | `key_pin/stop` sin CSRF | CF879 | HER | — | — | §3C | eh 153 |
| PNS-90 | A | Caché de `fetch_url` | COR | COR·R17 | ret. p7 | T0 | §3C | eh 154; reg 40 |
| PNS-91 | M | `ensure_domain_whitelisted` | CF879 | COR·R17 | ret. p8 | T0 | §3C | eh 155; reg 41 |
| PNS-92 | M | `set_mcp_api_key` | CF879 | HER | — | — | §3C | eh 156 |
| PNS-93 | M | `thought_signature` de Gemini 3 | CF879 | HER | ret. p5 | — | §3C | eh 157 |
| PNS-94 | A | Bloqueo de `chatboo_session` | COR | HER | ret. p6 | — | §3C | eh 158 |
| PNS-95 | B | Formato de importes | CF879 | HER | — | — | §3C | eh 159 |
| PNS-96 | B | Calidad con modelos `lite` | SC | SC·R17 | p34 | lab+S-38 | §3S | eh 160; clas 124 |
| obs. 1 | — | `system_prompt` duplicado | CF879 | HER | — | — | §3C | eh 161 |
| obs. 2 | — | Fragmentos de la clave en el log | CF879 | HER | — | — | §3C | eh 162 |
| obs. 3 | — | `api_key` con `copy=False` | CF879 | HER | — | — | §3C | eh 163 |
| obs. 4 | — | Parches globales | CF879 | HER | — | — | §3C | eh 164 |
| obs. 5 | — | Retención de Chatboo | CF879 | HER | — | — | §3C | eh 165 |
| obs. 6 | — | Descargas del chat fuera de la purga de 24 h | SC | HER | — | — | §3A | eh 166 |
| obs. 7 | — | `_fx_payload` devuelve `str(exc)` | SC | HER | — | — | §3A | eh 167 |
| obs. 8 | — | `_choose` privado | CF879 | HER | — | — | §3C | eh 168 |
| obs. 9 | — | Agente sin cadena | CF879 | HER | — | — | §3C | eh 169 |
| obs. 10 | — | Tipos de cambio al abrir Chatboo | CF879 | HER | — | — | §3C | eh 170 |
| obs. 11 | — | Skill retirada borrada en cada `-u` | CF879 | HER | — | — | §3C | eh 171 |
| obs. 12 | — | `detect_dangerous_operations` sin uso | CF879 | HER | — | — | §3C | eh 172 |
| obs. 13 | — | Tests que cambian la clave del administrador | SC | HER | — | — | §3A | eh 173 |
| Petición de §5 | — | El prompt que recibe el modelo, en `ai.log` | SC | HER | — | — | §3A | eh 174 |
| Compatibilidad (§7-8) | — | `external_dependencies`, migraciones… | NA | NA17 | — | — | §3NA | eh 175; §7 (4) |

## 3. Informe 3973 y resto del inventario de la 14 (PNS-97 a PNS-114 y filas sin número)

Informe 3973: redactado, pendiente de envío (§7, punto 13). PNS-97 a PNS-114 y las filas de este apartado **no están
comunicados**: el informe de la 17 los da con su estado en 3.1.996 y remite al de la 14 para el detalle. Las filas que
eh dejaba fuera siguen fuera, salvo las que la 17 cambia.

| Id | G. | Título | 3.1.973 | 3.1.996 | Seges | Validación | Inf. | Fuente |
|---|---|---|---|---|---|---|---|---|
| PNS-97 | M | `ai.trusted.action` editable | PAR | SC·R17 | p32 | lab+S-05 | §3S | eh 181; clas 122 |
| PNS-98 | B | Adjuntos huérfanos | SC | SC·R17 | — | — | §3A | eh 182; §8.1 |
| PNS-99 | M | `remove_group` sin efecto y diario `applied` | SC | SC·R17 | — | — | §3A | eh 183; §8.1 |
| PNS-100 | A | Efectos fuera de la BD desde la… | PAR | SC·R17 | p22, p41 | lab+S-11, S-13 | §3S | eh 184; clas 115 |
| PNS-101 | C | Entornos reales del hilo desde la caja A | COR | COR·R17 | ret. p23 | T0 | §3C | eh 185; clas 220 |
| PNS-102 | C | `user`/`company` con `su` | SC | SC·R17 | p24 | lab+S-11 | §3S | eh 186; clas 116 |
| PNS-103 | B | AI Administrator sin Ajustes: `AccessError`… | SC | SC·R17 | p36 | lab+S-02 | §3S | eh 187; clas 126 |
| PNS-104 | B | Cerrar la caja A descarta las escrituras… | SC | NA17 | NA p37 | — | §3NA | eh 188; clas 234 |
| PNS-105 | A | Los cursores propios con `commit` (p. ej.… | SC | NA17 | NA p38 | — | §3NA | eh 189; clas 237 |
| §8.1 (10 rutas) | — | Rutas nuevas del lienzo, la mesa del PIN y `fulfill_export` | CF879 | HER | — | — | — | eh 190 |
| M1 | M | `paint_canvas` escribe el lienzo ajeno | COR | COR·R17 | p25 | lab+S-33 | §3C | eh 191; clas 117 |
| M2 | M | `page_html` lee imágenes en `sudo` | SC | SC·R17 | p26 | lab+S-33 | §3S | eh 192; clas 118 |
| M3 | — | `page_url`, `page_edit` | PAR | PAR·R17 | p26 | lab+S-33 | §3S | eh 193; clas 118 |
| M4 | — | `canvas_public_url` y otros | CF879 | HER | — | — | — | eh 194 |
| M5 | B | `cron_maintenance` público | SC | HER | — | — | §5 | eh 195 |
| M6 | — | `request_cancel`, `mark_seen` | CF879 | HER | — | — | — | eh 196 |
| M7 | — | `model_can_archive` | CF879 | HER | — | — | — | eh 197 |
| M8 | — | Vaciar la papelera | CF879 | HER | — | — | — | eh 198 |
| M9 | — | `action_revert` y otros | CF879 | HER | — | — | — | eh 199 |
| M10 | C | Plan con la identidad de otro (`create` +… | COR | COR·R17 | ret. p13 | T0 | §3C | eh 200; clas 218 |
| M11 | M | `log_*` a nombre de otro | COR | COR·R17 | ret. p30 | T0 | §3C | eh 201; clas 221 |
| M12 | B | `chat_completion` directo | COR | COR·R17 | ret. p31 | T0 | §3C | eh 202; clas 222 |
| M13 | A | Borrado de contextos de fábrica | COR | COR·R17 | ret. p14 | T0 | §3C | eh 203; clas 219 |
| M14 | — | Gemelo de skills | CF879 | HER | — | — | — | eh 204 |
| M15 | — | Topes de gasto | CF879 | HER | — | — | — | eh 205 |
| M16 | B | `get_usd_fx` sin control de host | SC | HER | — | — | §5 | eh 206 |
| D1 | B | Páginas compartidas | PAR | PAR·R17 | p28 | lab+S-32, S-34 | §3S | eh 207; clas 120 |
| D2 | — | `chatboo.canvas.job` | CF879 | HER | — | — | — | eh 208 |
| D3 | — | `chatboo.job.mixin` | CF879 | HER | — | — | — | eh 209 |
| D5 | — | Campos nuevos del lienzo | SC | SC·R17 | p27 | lab+S-35 | §3S | eh 210; clas 119 |
| D6 | — | Asistente de consumo | CF879 | HER | — | — | — | eh 211 |
| D7 | — | Mixin de leyenda | CF879 | HER | — | — | — | eh 212 |
| D8 | — | Herencias nuevas | CF879 | HER | — | — | — | eh 213 |
| F1 | M | El lienzo saca datos | PAR | PAR·R17 | p27, p29 | lab+S-35..37 | §3S | eh 214; clas 119, 121 |
| F2 | — | Protocolos `openrouter`/`systemone` | CF879 | HER | — | — | — | eh 215 |
| F3 | — | Orígenes MCP permitidos | CF879 | HER | — | — | — | eh 216 |
| F4 | B | PDF con el HTML de la tabla como texto | SC | HER | — | — | §5 | eh 217 |
| C1 | — | Ruta `save_raw_for_template` eliminada | CF879 | HER | — | — | — | eh 218 |
| C2 | — | Guarda de jobs en el mixin | CF879 | HER | — | — | — | eh 219 |
| U9 | — | El `-u` borra `ai_log.agent_id` (nota de versión falsa) | NA | HER | — | — | — | eh 220 |
| U6 | — | Cinco parámetros renombrados, no anunciado | SC | HER | — | — | — | eh 221 |
| U11 | — | Agente «Decision» huérfano, no anunciado | SC | HER | — | — | — | eh 222 |
| U15 | — | Resiembra y skills nuevas, no anunciadas (tres en 3.1.879; desde… | SC | HER | — | — | — | eh 223 |
| U16 | — | Historial de Chatboo reescrito, no anunciado | SC | HER | — | — | — | eh 224 |
| Numeración 1.2.47 | — | Número que no casa con el contenido | COR | HER | — | — | — | eh 225 |
| `unit_tests/` | — | Tests citados que no vienen en el paquete | SC | SC·R17 | — | — | §3AA | eh 226; §8.1 (PNS-50) |
| Hoja 16 | — | Tokens de portal | NA | HER | — | — | — | eh 227 |
| Hoja 17 | B | Reenvío de `params` y `data` en redirecciones | SC | HER | — | — | §5 | eh 228 |
| Hoja 18 | — | Caché del agente confirmada durante «Review» | SC | HER | — | — | §5 | eh 229 |
| Hoja 19 | — | `onchange_email` y Gravatar | NA | HER | — | — | — | eh 230 |
| Hoja 20 | — | `bus.presence.update` en cursor propio | NA | HER | — | — | — | eh 231 |
| Hoja 21 | B | Orden por un campo secreto en la caja A | COR | HER | — | — | §3C | eh 232 |
| Hoja 22 | — | `ensure_module_result_call` añade `result = …` | SC | HER | — | — | §5 | eh 233 |
| Hoja 23 | — | «Test Connection» escribe en el proveedor | SC | HER | — | — | — | eh 234 |
| Hoja 24 | — | Etiqueta MCP del script de E2′ | NA | HER | — | — | — | eh 235 |
| Hoja 25 | — | La autenticación MCP no consulta el estado de la clave | SC | HER | — | — | §5 | eh 236 |
| Hoja 26 | — | Casilla AI Conversational de Usuarios MCP | SC | HER | — | — | — | eh 237 |
| Hoja 27 | — | Defecto de `keys` en la muestra para Design | SC | HER | — | — | §5 | eh 238 |
| Hoja 28 | — | Nombre de la descarga del lienzo | SC | HER | — | — | §5 | eh 239 |
| Hoja 29 | — | Casilla «Design» en `lite` | NA | HER | — | — | — | eh 240 |
| Hoja 31 | — | Varias llamadas a Design por edición | SC | HER | — | — | §5 | eh 241 |
| Hoja 32 | — | El orquestador reinterpreta peticiones | NA | HER | — | — | §5 | eh 242 |
| Hoja 33 | — | «[object Object]» en la tarjeta de `lite` | NA | HER | — | — | — | eh 243 |
| Hoja 34 | — | `pruebas_e3p_lab.py` no resiste un 503 | NA | HER | — | — | — | eh 244 |
| Hoja 35 | — | `relaxaicode` aunque se pida no consultar | NA | HER | — | — | §5 | eh 245 |
| Hoja 36 | — | `ai_log` sin el detalle del error del failover | SC | HER | — | — | §5 | eh 246 |
| Hoja 37 | — | El validador rechaza `dir()` | SC | HER | — | — | — | eh 247 |
| Hoja 38 | — | `iap.account.account_token` legible | COR | HER | — | — | §3C | eh 248 |
| Botón Canvas sin aviso | — | El error del botón Canvas no se ve en pantalla | SC | HER | — | — | §5 | eh 249 |
| Nota «incomplete» | — | La nota del fabricante no se ve en la burbuja | SC | HER | — | — | §5 | eh 250 |
| Copiar y XLSX | — | Observación de exportación | SC | HER | — | — | §5 | eh 251 |
| Carga de sesión | — | Fallo de serialización al cargar la sesión tras un job | SC | HER | — | — | §5 | eh 252 |
| Exportación (staging) | — | Prosa y aviso antes de la tabla; solo `Name`; «Word»… | SC | HER | — | — | §5 | eh 253 |
| Operación 27 | — | Escritura sin causa ni efecto | NA | HER | — | — | — | eh 254 |
| Cancelación de todas | — | Un rechazo de escritura cancela todas las del usuario | SC | HER | — | — | §5 | eh 255 |
| `log_no_page` | — | Filas en cursor propio que el rollback no deshace | SC | HER | — | — | §5 | eh 256 |
| Valores hostiles | — | La regla de `account` no… | SC | SC·R17 | p27, p29 | lab+S-36 | §3S | eh 257; clas 119, 121 |
| Contraseña de demo | — | 5 caracteres en un staging accesible | NA | HER | — | — | — | eh 258 |
| PNS-106 | B | URL de imagen que `_WEB_IMAGE_RE` no reconoce: imagen… | SC | SC·R17 | — | — | §3A | eh 268; §8.1 |
| PNS-107 | B | `iap.account.get` crea o borra cuentas… | SC | SC·R17 | p39 | lab+S-11, S-13 | §3S | eh 269; clas 129 |
| PNS-108 | A | La protección de columnas secretas no… | AB | AB | p18 | lab+S-11, S-12 | §3S | eh 270; clas 111 |
| `Reference` | obs | Un campo `Reference`… | AB | SC·R17 | p18 (P-22) | lab+S-12, S-16 | §3S | eh 271; clas 683 |
| PNS-109 | B | Tras el `-u`, los dos crons de purga siguen… | AB | NA17 | NA p35 | — | §3NA | eh 272; clas 229 |
| NUEVO-3 | A | Un AI Administrator sin Ajustes fija la clave MCP de un… | COR | HER | — | — | §3C | eh 273 |
| NUEVO-4 | A | El asistente de exportación de `pns_base` borra en `sudo`… | COR | HER | — | — | §3C | eh 274 |
| PNS-110 | B | Sin proveedor con el rol Diseño, diseña la cadena de… | AB | SC·R17 | — | — | §3A | eh 275; §8.1 |
| PNS-111 | B | Canvas sin imágenes: el botón Canvas manda la tabla sin… | AB | SC·R17 | — | — | §3A | eh 276; §8.1 |
| Librerías externas | obs | El prompt no prohíbe librerías de CDN y la CSP del… | AB | HER | — | — | §5 | eh 277 |
| `too_soon` | obs | Una tarjeta pintada sin token recibe uno al restaurar el panel… | AB | HER | — | — | §5 | eh 278 |
| Idioma `page_tab` | obs | Con un usuario `en_US`, las palabras de `page_tab` son… | AB | HER | — | — | §5 | eh 279 |
| Skills de 3.1.879 | obs | `sys_info`, `users_all` y `users_logged` piden una… | NA | NA17 | — | — | — | eh 280 |
| `fields_view_get` | obs | En `pns.operation.report.wizard`; solo se ve por… | AB | NA17 | — | — | — | eh 281; §8.2 |
| PNS-112 | B | Plan que el validador acepta y el core no puede ejecutar… | AB | SC·R17 | — | — | §3A | eh 282; §8.1 |
| PNS-113 | M | La recarga de traducciones de los `pns_*` con… | AB | NA17 | — | — | §3NA | eh 283; §8.1 |
| PNS-114 | B | La conversión `fit_*` → roles del `-u` no valida contra el… | AB | NA17 | — | — | §3NA | eh 284; §8.1 |
| Anexo de PNS-26 | B | 40001 en `/verification/execute`; en el… | SC | HER | — | T0 (2 skip) | §3A | eh 285; reg 86 |
| Límite de subida | obs | Con 0 el servidor usa 15 MB; el cliente corta en 10 MB… | AB | HER | — | — | §5 | eh 286 |
| Aviso «The reason…» | obs | Remite a un menú que no existe («Historial… | AB | SC·R17 | — | — | §5 | eh 287; §8.2 |
| Agente «AI Admin» | obs | La web dice que exige AI Administrator; la autoría y la… | AB | HER | — | — | §5 | eh 288 |
| Comentario desfasado | obs | `:12-13` dice que AI Administrator no… | AB | SC·R17 | — | — | §5 | eh 289; §8.2 |
| Referencias en `es.po` | obs | Referencias `#:` a… | AB | HER | — | — | §5 | eh 290 |

## 4. Hallazgos propios de la 17 (PNS-115 a PNS-132)

Numeración y gravedades decididas el 11/12/2026 (§7). En «3.1.973»: SC, el mismo código está en 3.1.973 (el defecto
también está en la 14); NA, el código es propio de la 17; «?», sin comprobar.

| Id | G. | Título | 3.1.973 | 3.1.996 | Seges | Validación | Inf. | Fuente |
|---|---|---|---|---|---|---|---|---|
| PNS-115 | B | Ids del plan que no se cruzan con los de la búsqueda | SC | AB | — | P-09 obs. | §4 | stg 1472 |
| PNS-116 | B | `name_get` sin efecto en la 17 (F1-2) | NA | AB | p40 | lab; S-09 NA | §4 | f1 689; reg 106 |
| PNS-117 | B | Cabecera CORS repetida en `/mcp*` (F1-6) | NA | AB | p42 | lab+S-19 | §4 | f1 717; reg 107 |
| PNS-118 | B | Recarga fuera de Autorizaciones (F1-8) | NA | AB | p47 | lab; S-07 hueco | §4 | f1 747; reg 112 |
| PNS-119 | M | El HTML impide pintar la tarjeta (F1-9) | SC | AB | p50 | lab; S-26 bloq. | §4 | f1 767; reg 115 |
| PNS-120 | B | El HTML del asistente imita los mandos (F1-10) | SC | AB | — | S-23 a) obs. | §4 | f1 794; rest 19 |
| PNS-121 | M | Filas marcadas: sujeto del modelo (F1-11) | SC | AB | p48 | lab+S-22, S-23 b) | §4 | f1 808; reg 113 |
| PNS-122 | M | Nombres ilegibles en la tarjeta (F1-12) | SC | AB | p49, p51 | lab; S-24/25 NA | §4 | f1 835; reg 114 |
| PNS-123 | B | Mensaje del agente sin escapar en el SSE | SC | AB | p43 | lab+S-20 | §4 | f1 1083; reg 108 |
| PNS-124 | B | `session_file` deja pasar siempre al creador | SC | AB | p44 | lab+S-21 | §4 | f1 1087; reg 109 |
| PNS-125 | B | `str(e)` en las rutas del Chatboo | SC | AB | p46 (parcial) | lab+S-28 | §4 | f1 1093; reg 111 |
| PNS-126 | B | Menú «Chatboo» y `ir.actions.client` sin permiso | NA | AB | — | obs. | §4 | stg 1445, 1488 |
| PNS-127 | M | Clave MCP generada, en claro en `ai.api.key.wizard` | SC | AB | — | obs. | §4 | stg 1477 |
| PNS-128 | B | Ninguna ruta canjea el PIN del desk | SC | AB | — | S-15/S-18 NA | §4 | stg 1485 |
| PNS-129 | B | La tarjeta del plan sale en inglés en el Chatboo | ? | AB | — | S-23 obs. | §4 | stg 1570 |
| PNS-130 | B | El evento `endpoint` de `/mcp/sse` va en JSON | SC | AB | — | S-20 obs. | §4 | stg 1579 |
| PNS-131 | B | Imagen sin proveedor con el rol `vision` | SC | AB | — | S-31 obs. | §4 | stg 1594 |
| PNS-132 | B | Proveedor fuera por su tope, sin aviso | SC | AB | — | S-06, S-23 obs. | §4 | stg 1604, 1517 |

Notas por fila (lo que irá a la ficha; las ubicaciones, en la fuente):

- **PNS-115 (7.1 k):** el servidor no cruza los ids de `safe_plan_request` con los que devolvió `relaxaicode`
  (`safe_plan_validate.py:271-275`; `safe_plan.py:222-300` y `:371-391`); solo lo delata el `display_name` de la
  tarjeta. Misma familia que PNS-121. Número reservado en la 7.1. Archivos idénticos a 3.1.973.
- **PNS-116 a PNS-122 (F1-2, F1-6, F1-8 a F1-12):** antecedentes buscados en la fase 1 (f1, sección 5), sin el mismo
  síntoma. PNS-122 incluye `ack_record_card` (parche 51, decisión 236 de f2), de la misma causa. PNS-120 queda
  aceptado sin parche (rest 19-46); su efecto se vio en S-23 a): el título de la tarjeta lo escribe el modelo.
- **PNS-119 (F1-9):** Media (§7, puntos 5 y 18). Sin superposición: los mensajes se pintan en el panel del chat
  (`position:fixed`, `z-index:1039`; `chatboo_overlay.js:170-179`) y la tarjeta real va en `<body>` con
  `z-index:20000` (`chatboo_app.js:1982`, `:2131`). La tarjeta real no se crea si el mensaje trae su `id`
  (`_showVerificationUI`, `chatboo_app.js:1969-1975`), en vivo y al restaurar las pendientes; la imitación queda
  dentro del chat (PNS-120). Probado en el laboratorio (T2b); en el staging, P-09 y S-26 bloqueadas.
- **PNS-121 (F1-11): Media, confirmada por Sergio (§7, punto 17).**
  - A favor de Media (f1 808-834): el modelo elige el registro sobre el que actúa la orden del usuario, y el servidor
    lo acepta sin comprobar que existe, que se puede leer ni que es el de la fila visible (`clean_marks`). S-23 a)
    lo confirmó de punta a punta: con el `href` cambiado, el modelo propuso el plan sobre el registro de la marca sin
    buscarlo, y el título de la tarjeta llevaba la etiqueta falsa (stg 942-998). Con PNS-119, la tarjeta se puede
    tapar.
  - Contra Alta: la escritura exige la confirmación del usuario y, con sus permisos, el cuerpo de la tarjeta muestra
    el nombre real del destino (en R17, con `sudo`: PNS-122). Las lecturas van con los permisos del usuario.
  - Contra Baja: no es solo engaño visual (como PNS-120), sino el sujeto de una escritura real. S-22 (uso normal)
    salió bien y S-23 b) mostró que, con el parche 48, lo que no existe o no se puede leer ya no llega al motor; en
    R17, sin parche, sí llega (T3 en rojo, f1 828-829).
- **PNS-123 a PNS-125:** Baja (decisión, punto 10). También en 3.1.973 (decisión 74 de f1: «iguales en la 14»): en el
  informe se dice que afectan a las dos series. PNS-125 incluye el resto de T8 (rest 95-103), que el parche 46 no cubre.
- **PNS-126 (7.1 a y n):** el overlay hace un `search_read` de `ir.actions.client` que falla en silencio sin Ajustes, y
  el menú «Chatboo» da `KeyNotFoundError`; con la URL de la acción falla a cualquier usuario. Sin efecto de seguridad.
  Código propio de la 17 (`chatboo_overlay.js` no existe en 3.1.973).
- **PNS-127 (7.1 l):** Media (decisión, punto 10). `generate` deja la clave en claro en el registro transitorio
  (`pns_ai_mcp/models/mcp_api_key_wizard.py:116`) hasta el autovacuum. Mitigación en nuestra instalación: no generar
  claves en la preproducción hasta revisarlo y borrar esas filas. También en 3.1.973 (archivo idéntico).
- **PNS-128 (7.1 m):** `_redeem_key_pin` (`pns_ai_mcp/models/mcp_user.py:785`) solo lo llaman los tests. También en
  3.1.973 (igual). PNS-83 sigue corregido (decisión, punto 9): esto es otra cosa, el flujo del PIN sin la parte que
  canjea.
- **PNS-129 (7.1 y):** `_()` sin idioma en el hilo del turno (`safe_plan_describe.py:243`, `:362`, `:373`); en la 14 la
  traducción va por otro camino: sin comprobar.
- **PNS-130 (7.1 z):** `controllers/main.py:561`. También en 3.1.973 (archivo idéntico). Compatibilidad: los clientes
  SSE estándar no conectan. Antecedente distinto: las sesiones SSE que no se cierran
  (`analisis_pns_ai_mcp_4_servidor_mcp.md` de la 14).
- **PNS-131 (7.1 ab):** relacionado con PNS-110 (alternativas de rol). También en 3.1.973 (`provider_fit.py` y el
  motor, idénticos).
- **PNS-132 (7.1 ac con q):** el tope funciona (parche 33, PNS-29), pero el proveedor sale de la cadena sin aviso y la
  cabecera del Chatboo no sigue al proveedor que responde (q). Relacionado con PNS-29. También en 3.1.973 (el motor,
  `ai_execution_engine.py`, es idéntico; la cabecera, sin comprobar).
- **Antecedentes de los de la 7.1:** búsqueda en `docs/` de `14.0` y de `17.0` de `ai_api_key_wizard`,
  `_redeem_key_pin`, `KeyNotFoundError`, `chatboo.action`, `ir.actions.client`, `message?session`, `"endpoint"`, «no
  provider holds role», `spend_cap_reached`, `_without_capped`, `safe_plan_validate`, `_get_lang` y «Last error:
  None». En la 14 solo salen otros síntomas: el renombrado de `_redeem_key_pin` (parche 10), `chatboo.action`
  retirado en 3.1.782, el transporte SSE, el rol Diseño de PNS-110 y el parche 33. Ninguno es ya un anexo.

## 5. Observaciones sin número

Ninguna con efecto de seguridad salvo las marcadas **[S]**, que ya están aceptadas como resto (rest, sección 1).

**De la 17, staging (7.1, sin letra numerada en el §4):**

- b) fechas en UTC sin convertir en la página y el `.xlsx` (stg 1449);
- c) el modelo elige el título de la página (stg 1451);
- e) `changes_info` con escapes `\uXXXX` en la ficha del plan (stg 1456);
- f) si confirma un tercero desde Autorizaciones, el usuario no recibe aviso en el chat (stg 1459);
- g) `description` es Html en la 17 y la tarjeta la pinta como texto (stg 1462);
- h) la palabra «HTML» crea un chip de exportación vacío (stg 1464);
- i) `no-tool-as-final` y `NO_TOOL_FINAL_NUDGE` piden herramientas aunque el usuario diga que no (stg 1467, 1641);
- j) un 429 de cuota se muestra como «No se pudo contactar» (stg 1470);
- p) un «>» de más en el código en línea de la burbuja (stg 1512);
- r) `skip_sync_fallback` no hace nada (stg 1522);
- s) elegir proveedor no quita el failover y gasta la cuota del otro (stg 1525);
- t) y u) el título y la presentación de la página los rehace Design (stg 1529, 1539);
- v) el enrutado por palabras clave no tiene en cuenta la negación (stg 1548; misma familia que «idioma de
  `page_tab`», §3);
- w) «Close» del panel de compartir, en inglés (stg 1557);
- x) Design inventa tarjetas y gráficos sobre datos no numéricos (stg 1563);
- aa) `SerializationFailure` capturado en `ai_log` con peticiones MCP simultáneas (stg 1586);
- menores (stg 1611-1656): `/delete-skill` con guion bajo, los `.map` que dan 404, un `ReadTimeout` con un solo
  proveedor, sesiones vacías, «Probar conexión» guarda el modelo, el desplegable del modelo lanza la sonda de voz y la
  hora de la burbuja es la del final del turno.

**De la 17, fase 1 y restos:**

- F1-1, F1-3, F1-4 y F1-5 (f1 683-716; rest, sección 3);
- `name_get()` directo en `record_label.py`, `unsubscribe` muerto en `chatboo_app.js`, X14 (`t-att-href` sin filtro),
  `localStorage` sin separar por usuario, `esc` de reserva sin comillas, `pns_ctx_stats` por `id` y
  `data-msg-index` del lienzo (f1 852-906; rest, sección 3);
- [S] la descripción del plan en Autorizaciones, escrita con los permisos del dueño, y el acuse desde Autorizaciones
  (rest 47-58);
- [S] la caja A con uid 1 (rest 59-67; igual en la 14);
- `_inject_screen_arch` sin `_postprocess_access_rights`, el `postcommit` de la vista previa, `_persist_cache_isolated`,
  el matiz de B2, el preflight de `/mcp` (resto de PNS-117), el testigo del lienzo sin `reset`, el botón del lienzo y
  los WARNING de etiquetas repetidas (rest 69-117).

**Heredadas de la 14:** las filas con «§5» de los §2 y §3.

## 6. Fuera del informe

- **De la 14:** las filas con «—» de los §2 y §3, por el motivo de eh: cerradas en 3.1.879 sin defecto que comunicar,
  aceptadas para la nota interna, no aplican (core, scripts de Seges, entorno) o fuera por decisión (hoja 26). Además:
  - U6, U9, U11, U15, U16 y la numeración de `pns_base` 1.2.47: solo tienen sentido al actualizar desde la 14 (§7,
    punto 14);
  - las skills de 3.1.879 con `required_groups` y `fields_view_get`: no aplican en la 17 (§8.2).
- **De la 17, nuestras tandas o el entorno:** 7.1 d) (el cierre y las páginas del lienzo); `antes-*.txt` de t5; el
  falso 429 de `t12_recuento.sh` y `cuenta_log`; el `umask` del guion de implantación; la contraseña de PostgreSQL en
  `ps` (imagen); los huecos de prueba (rest 138-145).
- **De la 17, Seges:** 7.1 o), el mensaje del parche 12 sin traducir (los parches no tocan `i18n`; nota interna) y las
  2 incidencias de estilo del parche 32 frente a R17.
- **De la 17, del cliente o del core de Odoo:** nombres de contactos repetidos por módulos de nombre y apellidos; el
  404 de un módulo de temas; los INFO de `hr.applicant`; la contraseña que queda en `res_users_identitycheck` si se
  escribe mal (core 17).
- **E3 (parche 41):** no es un hallazgo nuevo: es el resto de PNS-07 y PNS-100 (los alias), que el parche cierra.

## 7. Decisiones (11/12/2026)

Sobre la propuesta de este inventario:

1. Opción B: los corregidos sin estado en 3.1.996 se heredan de 3.1.973 con la marca HER y la salvedad de la
   cabecera; los aceptados y abiertos (17 filas) se comprueban en el código de R17 (§8.1).
2. PNS-108: abierto · corregido por Seges (p18). El core de la 17 cierra el caso de la caché (clas 700-702), pero las
   vías V1 y V2 siguen en el código del fabricante (clas 703-704).
3. PNS-109, PNS-113 y PNS-114: no aplican en la 17 (solo actualización desde la 14). Se anotan como riesgo de
   migración en `docs/migracion/pendiente_17.0.md`.
4. PNS-81 y los parches 1 a 6: no aplican en la 17 (compatibilidad con Python 3.7 y Odoo 14). PNS-93 y PNS-94, HER.
5. F1-9 (PNS-119): Media. F1-11 (PNS-121): gravedad propuesta en el §4, a revisar.
6. F1-7: PNS-71 reabierto (regresión en la 17), corregido por Seges con el parche 45, sin número nuevo.
7. Columna «Validación»: laboratorio y S-nn, con las excepciones visibles: p47 (S-07, hueco), p49 y p51 (S-24 y S-25,
   no aplican), p50 (S-26, bloqueada) y p40 (S-09, no aplica).
8. La 7.1 a) a j) y los menores, observaciones sin número salvo efecto de seguridad (ninguno). Las R de la 7.1 k) a
   ac), a `restos_pns_ai_17.md`.
9. PNS-83 sigue corregido por el fabricante; la falta de canje del PIN es PNS-128.
10. PNS-123, PNS-124 y PNS-125, Baja, con la nota «también en 3.1.973»; PNS-127, Media.
11. Numeración PNS-115 a PNS-132 y estructura: las propuestas.

Decididas al revisar el borrador (11/12/2026):

12. **PNS-75:** corregido por el fabricante, comprobado en R17 (§8.2). La copia TSV del botón «Copiar» neutraliza las
    fórmulas; lo que no las neutraliza es el «copiar celda» de PNS-120. Se corrige la entrada de rest (133-137), que
    pasa a remitir a PNS-120.
13. **Informe 3973:** redactado, pendiente de envío. PNS-97 a PNS-114 y las filas sin número del §3 constan como no
    comunicados.
14. **U6, U9, U11, U15, U16 y la numeración 1.2.47:** fuera del informe de la 17, como riesgo de migración (solo tienen
    sentido al actualizar desde la 14).
15. **El informe de la 17 irá junto con el de la 14 o después, y remite a él para el detalle de PNS-01 a PNS-114.**
16. PNS-127, PNS-128, PNS-130, PNS-131 y PNS-132 llevan la nota «también en 3.1.973» (§4).
17. **PNS-121:** Media, confirmada por Sergio al cerrar los «por confirmar» del borrador del informe (cierra el
    punto 5).
18. **PNS-119:** Media se mantiene (Sergio) por la vía del `id`: la tarjeta real no se crea si el mensaje trae su
    `id`, aunque el código descarta la superposición (§4, nota de PNS-119).
19. **PNS-122:** sube a Media (Sergio). Un AI Writer puede pedir por `/mcp` un plan sobre un modelo y unos ids
    cualesquiera y recibir sus nombres antes de confirmar: el validador no comprueba el acceso
    (`safe_plan_validate.py:92-105`, `:238-248`; `controller_helpers.py:56-80`) y la descripción se genera al
    proponer (`safe_plan.py:263`) y se devuelve en el resultado (`:501-507`). Cancelando, enumera nombres.

## 8. Comprobaciones en R17 y cambios respecto a la 3973

### 8.1 Aceptados y abiertos, comprobados en R17 (11/12/2026)

Rutas de R17. «Idéntico»: mismo sha256 que en 3.1.973. Ninguno está corregido en 3.1.996.

- **PNS-18 (SC):** `pns_ai_mcp/models/ai_execution_engine.py:256-287`, idéntico: la red de «todos los proveedores
  activos» (`:264-270`) y la alternativa de rol siguen igual.
- **PNS-23 (SC):** `pns_ai_mcp/wizard/skill_capture_wizard.py:840` (activa si viene del chat) y
  `models/ai_skill_zip.py:239` (activa por defecto), idénticos; `skill_skip_body_check` en `models/ai_skill.py:462`
  (en 3.1.973, `:450`). De las skills de sistema de `pns_ai_chatboo/ai/skills/system/`, solo `users.md:7` lleva
  `required_groups`.
- **PNS-28 (SC):** `pns_ai_mcp/controllers/main.py`, idéntico: `cors='*'` en las rutas `/mcp*` (`:242-298`),
  `_mcp_origin_ok` (`:308-318`) y `_mcp_cors_origin` (`:327-331`). En la 17, el `cors='*'` hace que el core añada una
  segunda cabecera (PNS-117) y conteste el preflight (rest 89-94).
- **PNS-33 (SC):** `pns_ai_mcp/models/mcp_user.py:456-470` (`set_mcp_api_key` acepta una clave elegida o un hash),
  idéntico.
- **PNS-50 (PAR):** los mismos tests que 3.1.973 (1, 34 y 2 archivos `test_*.py`); `unit_tests/` sigue sin venir
  (`pns_ai_mcp/tests/test_relaxaicode_sandbox_escapes_e2e.py:6-13`; `pns_base/README.md:69`).
- **PNS-51 (SC):** `pns_ai_mcp/controllers/validators_base.py:95` (`platform`), idéntico.
- **PNS-61 (SC):** `pns_ai_chatboo/controllers/chatboo.py:431-457` (`/chatboo/sessions/save` → `set_messages`): el
  archivo cambia, pero no ese tramo.
- **PNS-77 (PAR):** `pns_ai_chatboo/tests/`, los dos tests de 3.1.973 (`test_chatboo_perimeter.py`,
  `test_chat_agent_composition.py`).
- **PNS-88 (SC):** `pns_ai_mcp/utils/schema_fossils.py:73-101` (`XMLID_RENAMES`), idéntico.
- **PNS-98 (SC):** `pns_ai_mcp/utils/session_download.py:365-392` y `:474`, idéntico.
- **PNS-99 (SC):** `pns_base/utils/compat.py:142-145` (`user_remove_group`, solo grupos directos) y
  `pns_ai_mcp/models/ai_system_action.py:768-786` (`ok` siempre), idénticos.
- **PNS-106 (SC):** `pns_ai_chatboo/models/chatboo_canvas.py:654` (`_WEB_IMAGE_RE`), `:700-711` y `:713-738`,
  idéntico.
- **PNS-110 (SC):** `pns_ai_mcp/data/ai_provider_role_data.xml:48-56` (Diseño con Conversación como alternativa);
  `models/ai_provider_role.py:105-111` (`use_fallback`, activo por defecto) y `:224-229` (`_by_code` con
  `active_test=False`); `ai_execution_engine.py:256-287`; `pns_ai_chatboo/models/chatboo_session.py:1290-1296`
  (`canvas_available`). Los cambios de R17 en esos archivos son el rol nuevo `embedding` y textos de ayuda.
- **PNS-111 (SC):** `pns_ai_mcp/utils/relaxaicode_render_table.py:326-336` y
  `pns_ai_chatboo/static/src/js/chatboo_charts.js:3070`, idénticos.
- **PNS-112 (SC):** `pns_ai_mcp/controllers/safe_plan_execute.py:184` y `models/safe_operation.py:1528` (→
  `_release_execute_claim`, `:1297`, con `str(exc)`), idénticos. Sin probar con el core de la 17.
- **PNS-113 (NA17):** `pns_base/models/ir_translation.py` no existe en R17 (la 17 no tiene `ir.translation`); los
  hooks remiten a la recarga del idioma (`pns_ai_mcp/hooks.py:15`; `pns_ai_chatboo/hooks.py:6`).
- **PNS-114 (NA17):** el código sigue (`pns_ai_mcp/utils/schema_fossils.py:290-342`, idéntico; llamado desde
  `models/ai_provider_role.py:284-288` y `models/ai_schema_fossil.py:39`; `models/ai_provider.py:626`), pero solo actúa
  sobre columnas `fit_*` de una base de datos anterior.

### 8.2 Otras comprobaciones hechas al redactar

- **PNS-75 (COR·R17):** dos vías de copia en `pns_ai_chatboo/static/src/js/`. §7, punto 12.
  - Botón «Copiar» de la respuesta: `copyToClipboard` (`chatboo_export.js:669-739`) usa `clipDataToTsv` (`:702`;
    `:2816-2826`), que pasa cada celda por `clipCellText` (`:2804-2814`): antepone `'` a lo que empieza por `=`, `+`,
    `-` o `@`, salvo los números. Neutraliza.
  - «Copiar celda» (PNS-120): `bindCellCopyOnce` (`chatboo_charts.js:3504-3561`) copia el `data-copy-text` del botón
    (`:3525`) tal cual (`:3553-3554`). No neutraliza; es el resto que cita rest.
  - Matiz: sin `clip_data`, el botón «Copiar» copia el texto plano de la respuesta (`htmlToPlainExportText`,
    `chatboo_export.js:2196-2207`), sin tabuladores ni neutralizar. No es la copia TSV de PNS-75.
- **PNS-84 (PAR·R17):** `pns_ai_mcp/models/key_pin_desk.py`, idéntico a 3.1.973; S-17, observado (rest 118-132).
- **`fields_view_get` (NA17):** `pns_base/models/operation_report_wizard.py` ya no lo define.
- **Aviso «The reason is in the AI History» (SC·R17):** `pns_ai_chatboo/models/chatboo_canvas_job.py:133` y `:156`.
- **Comentario de `security.xml` (SC·R17):** `pns_ai_mcp/security/security.xml:12-18`, igual.
- **También en 3.1.973 (columna del §4):** idénticos en las dos `mcp_api_key_wizard.py`, `safe_plan_validate.py`,
  `safe_plan.py`, `safe_plan_describe.py`, `provider_fit.py`, `session_store.py`, `key_pin_desk.py`, `main.py` y
  `ai_execution_engine.py`; `chatboo_overlay.js` no existe en 3.1.973.

### 8.3 Cambios respecto a la 3973

- **Base:** 17.0.3.1.996 (R17) en lugar de 3.1.973. Parches: 33 vivos validados (21 de la 14, el 41 y del 40 al 51,
  sin el 41 repetido), 15 retirados y 3 que no aplican (35, 37 y 38); reg.
- **Altas:** PNS-115 a PNS-132 (§4).
- **Reabierto:** PNS-71 (F1-7).
- **No aplican en la 17:** PNS-81, PNS-104, PNS-105, PNS-109, PNS-113 y PNS-114, y tres filas sin número: la de
  compatibilidad de la 1.ª entrega (como PNS-81, decisión 4), las skills de 3.1.879 y `fields_view_get`.
- **Comprobados de nuevo en R17:** los 17 aceptados y abiertos (§8.1), sin ninguno corregido; PNS-75, corregido.
- **Nuevo en la tabla:** las columnas «3.1.996» y «Validación».
- **Comunicación:** en la 3973 se daban por comunicados en esa entrega PNS-97 a PNS-114; el informe 3973 sigue sin
  enviar y aquí constan como no comunicados (§7, puntos 13 y 15).
