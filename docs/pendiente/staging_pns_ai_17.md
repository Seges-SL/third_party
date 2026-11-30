# Staging de `pns_ai` en la 17 (fase 3)

- **Fecha:** 30/11/2026 (paso F3.1: plan del staging; paso F3.2b: tandas, ensayo y réplica local; decisiones 254 a
  276).
- **Propósito:** reunir en una sola lista, sin duplicados, las comprobaciones del staging de `pns_base`,
  `pns_ai_mcp` y `pns_ai_chatboo` con los parches de la fase 2, y anotar aquí sus resultados. Es el paso previo
  al PR a `17.0` (decisiones 114 y 257).
- **Commit probado:** (vacío hasta la primera pasada).
- **Staging** (a rellenar en la primera pasada):
  - VPS e instancia (Docker):
  - BD y origen (cliente o demostración; fecha de la copia):
  - neutralizada (correo saliente y crons):
  - fecha del core de Odoo 17 (el laboratorio usa 17.0-20260908):
  - URL:
  - proveedor de IA y modelo (clave propia del staging, decisión 255):
  - compañía B (sí o no, con el visto bueno del cliente):
- **Quién ejecuta:** Sergio, a mano; las comprobaciones funcionales de pantallas también las puede hacer su jefe.
  El agente prepara los `SELECT` y los `curl` y pasa aquí los resultados que Sergio le pegue (decisión 256).
- **Fuentes** (solo las referencias; el detalle, en cada sitio):
  - fase 1: `docs/pendiente/fase1_pns_ai_17_3996.md`, sección 7, «Lista de comprobaciones del staging de la fase 3»
    (decisión 102), puntos 1 a 5; aquí, F1·n;
  - fase 2: `docs/pendiente/fase2_pns_ai_17_3996.md`, apartados «Para el staging» de las secciones 6 a 17
    (decisión 150); aquí, §n;
  - restos: `docs/pendiente/restos_pns_ai_17.md` (los «Huecos de prueba» y el índice para la fase 3);
  - registro de parches: `docs/pendiente/parches_pns_ai.md`;
  - migración: `docs/migracion/pendiente_17.0.md` (las vistas con `attrs` que heredan de `pns_*`).
- **Notación:**
  - usuarios: ADM, AIA, AIA2, U, U2, UA, NOAI y PORT (sección 2.2);
  - si falla:
    - **L**, al laboratorio: se reproduce en `lab_pns_ai_3996_17`, se buscan antes antecedentes del síntoma en los
      anexos, se abre una F3-n y se corrige en la tanda T11 con el método de la fase 2; después se repite aquí la
      comprobación (decisión 257);
    - **R**, resto: se anota en `restos_pns_ai_17.md` (comportamiento del fabricante o riesgo aceptado; lo decide
      Sergio);
    - **C**, configuración o entorno del staging, no código: se corrige allí y se repite;
    - **G**, cambia una gravedad o una decisión (por ejemplo, la 247).

## 1. Decisiones de Sergio en la fase 3 (30/11/2026)

- **254.** Qué staging: instancia aparte en el VPS de pruebas (Docker), con una copia neutralizada (sin correo
  saliente ni crons) de la BD de un cliente que vaya a usar los módulos; si ninguno los usa aún en la 17, una BD de
  prueba con datos de demostración. Orden: primero con R17 sin parches (commit bfa6b49 de third_party; la rama 17.0
  ya no tiene los pns_*, retirados en el PR #5), con un uso breve para crear datos «antiguos» (sesiones con gráficos,
  páginas del lienzo, chips de descarga, una página compartida); después, las comprobaciones de antes del -u (P-01 a
  P-09, incluido el «antes» de F1-9 en el propio staging); luego, el cambio a 17.0-pns-ai y -u
  pns_base,pns_ai_mcp,pns_ai_chatboo; por último, las de después. (Texto corregido el 30/11/2026, en F3.1.)
- **255.** Proveedor y usuarios: una clave de IA propia del staging, con límite de gasto bajo y modelo barato,
  revocada al terminar. Usuarios mínimos (ADM, AIA, AIA2, U, U2, UA, NOAI, PORT), creados con el script de este paso
  (revisado por Sergio antes de lanzarlo).
- **256.** Quién ejecuta y cómo se anota: Sergio a mano (las comprobaciones funcionales de pantallas las puede hacer
  también su jefe). El agente prepara los SELECT de solo lectura y los curl listos para pegar, y pasa al documento
  los resultados que Sergio le pegue. Un [DOC] por sesión de pruebas.
- **257.** El PR a 17.0, con los criterios de la 260. Una FALLA vuelve al laboratorio con una tanda corta (T11) con
  el método de la fase 2, y se repite la comprobación en el staging. Merge commit (decisión 114). El paso a
  producción va aparte.
- **258.** Datos y proveedor: los turnos con proveedor real se hacen solo sobre datos de prueba creados para el
  staging (con el prefijo de la 259), salvo que el cliente dé su visto bueno explícito y por escrito a enviar sus
  datos al proveedor.
- **259.** Preparación: copia de seguridad del staging y comprobación de que el correo está neutralizado antes del
  -u (S-34 envía avisos); usuarios, compañías y datos de prueba con el prefijo seges_stg_, archivados o borrados al
  acabar; la compañía B solo si el cliente lo acepta (si no, S-24, S-25 y S-33 quedan «no aplica», con referencia a
  sus tests del laboratorio); un cliente MCP de escritorio, una página estática en un origen añadido a
  mcp_allowed_origins solo durante la prueba y una redirección 301 de prueba para S-10; el HTML hostil de F1-9
  (S-26) se pide al modelo con un texto explícito y, si no lo escribe, la comprobación queda «bloqueada», sin
  escribir en la BD a mano.
- **260.** Criterios para el PR a 17.0: todas las S en OK, observado o no aplica justificado; cada F3-n corregida
  (laboratorio, test y repetición en el staging de las S afectadas) o aceptada por Sergio como resto; la batería de
  613 en verde y el laboratorio en 2 F en el HEAD final; odoo_lint.py --revisar limpio en los tres módulos frente a
  17.0; el documento del staging y la actualización de restos y plan en un [DOC]; ninguna FALLA abierta en seguridad
  ni regresión.
- **261.** La BD del laboratorio lab_pns_ai_3996_17 se mantiene hasta el merge, para reproducir las F3-n.
- **262.** Los 80 archivos que dejó en el filestore del laboratorio la prueba del script (avatares SVG de los
  usuarios internos y sus entradas en checklist/, escritos fuera de la transacción) se dejan: ninguna fila los
  referencia, no afectan a los tests ni a la huella del laboratorio y los recoge la recogida de huérfanos del
  autovacuum. En el staging pasará lo mismo con el modo de prueba (sección 2.2).
- **263.** Los avisos de owl-lsp del IDE (dos OWL005 del parche 47 y un OWL003 heredado de R17) no son errores en
  ejecución: se mantiene la 228, no se abre T11 y se anotan en restos_pns_ai_17.md, sección 3 (análisis del
  30/11/2026).

Decisiones de Sergio del 30/11/2026, paso F3.2b (planteamiento nuevo: réplica local):

- **254 (modificada; sustituye a la instancia del VPS de pruebas).** El staging es una réplica local en el equipo de
  Sergio (proyecto Docker propio) con la copia de la preproducción de ADIPER. Se mantiene el orden R17 sin parches
  (bfa6b49) → datos «antiguos» → -u al HEAD. El VPS de pruebas de la 17 no se usa.
- **258 (precisada).** Antes de la sesión 3 (chat con proveedor real), Sergio confirma que los datos de la
  preproducción de ADIPER pueden ir al proveedor. Si no, los turnos con proveedor se hacen en una BD de demostración.
- **264.** Origen: el .zip del backup programado de la preproducción de ADIPER, en ~/pns_ai_17/staging/origen/ (fuera
  del repo, 600). Se anotan su fecha y su sha256, nunca su contenido:
  - `Backup_EJERCICIO_FINAL_2026-11-30_05.18.34.zip`, 33129666 bytes, sha256
    `8aaf35cb7e91ca8c2f718416c7ff99b4cb7fe0ca0bbf9bb4a25f7b6db71e7c6b`;
  - dentro, `dump.sql` (135579034 bytes), `manifest.json` y 10656 archivos de `filestore/`; BD de origen
    `EJERCICIO_FINAL`, backup del 30/11/2026 a las 05:18.
- **265.** Acceso local en 127.0.0.1:<puerto de la réplica>, sin túnel ni nginx; workers = 0.
- **266.** Log a archivo y --logfile=False en los run --rm (validarlo en el ensayo). Resultado del ensayo
  (30/11/2026): en Odoo 17 `--logfile=False` se aplica después de la comprobación de `'False'`
  (`odoo/tools/config.py:450`), Odoo intenta abrir el archivo `/False`, falla y escribe «ERROR: couldn't create the
  logfile directory. Logging to the standard output.» (`odoo/netsvc.py:280`). Las tandas usan `--logfile=` (vacío),
  que va a la salida sin ese error. El servidor sigue con `logfile` en su `odoo.conf`.
- **267.** Réplica persistente en ~/pns_ai_17/staging/replica/ (fuera del repo y del scratchpad), con proyecto Docker
  stg_pns_ai_17. El ensayo desechable, en el scratchpad, con proyecto ens_pns_ai_17.
- **268.** Imagen: la del repo de ADIPER si su .odoo-dev.conf define DOCKERFILE; si no, odoo-dev:17. Core de la imagen;
  se anota su fecha. Comprobado: ADIPER define `DOCKERFILE="infra/Dockerfile.17"`; la imagen `odoo-dev:17-adiper`
  (construida el 13/10/2026) lleva la etiqueta `5a5dcdb13804590f`, la del archivo actual de su rama 17.0; core
  17.0-20260908, el mismo que el laboratorio.
- **269.** Si los addons montados traen pns_*, FALLO (por el nombre de la carpeta del módulo). Comprobado: la referencia
  `/opt/odoo-src/17.0/third_party` está en `4e1ebcc` (02/09/2026) y aún trae los `pns_*`; la réplica monta la 17.0
  publicada de third_party (`95110bd`, la misma con los `pns_*` retirados en el PR #5) con `git archive`.
- **270.** S-10 y la parte JSON de S-27, automáticas en t8 (S-10 con `rollback`, la misma llamada que el botón).
- **271.** El origen de S-19 es local: una página servida en el equipo (`http://127.0.0.1:8765`), añadida a
  `mcp_allowed_origins` solo durante la prueba.
- **272.** Un -u con ERROR, CRITICAL o vistas personalizadas no válidas para t7 con el web parado; decide Sergio (t6
  restaurar, **C** o **L**).
- **273.** La réplica se mantiene hasta el merge (como el laboratorio, decisión 261).
- **274.** La carpeta `docs/pendiente/staging/ensayo/` va al repo.
- **275.** N-1 corregido (sección 2.4) y la sección 9 por sesiones.
- **276.** La implantación en la preproducción de ADIPER es un paso aparte, después del merge a 17.0, con -i directo
  del HEAD y una lista corta de humo. Las rutas del VPS de las tandas (t0, t1, t2 por scp) se dejan escritas para ese
  paso.

## 2. Preparación

### 2.1 Necesidades

| Necesidad | Comprobaciones |
|---|---|
| Proveedor real (la respuesta del modelo es parte de la prueba) | S-24 a S-26, S-37, S-38, S-40 (paso 1); S-07 |
| Cualquier proveedor (un turno de chat) | S-11 a S-13, S-21 a S-23, S-27 a S-31, S-33 a S-36, S-39 |
| Dos o más usuarios | S-02, S-04 y S-05 (AIA distinto de ADM), S-07, S-08, S-17, S-21, S-29, S-33, S-34 |
| Dos compañías | S-24, S-25, S-33 |
| Usuario de portal | S-21 (P-02 lo consulta) |
| Chrome: consola | S-07, S-26, S-30, S-35, S-36, S-40 |
| Chrome: pestaña Red | S-07, S-19, S-27, S-40 |
| Chrome: herramientas de desarrollo y almacenamiento | S-17 (`sessionStorage`), S-23 (editar el DOM) |
| Cliente MCP, `curl` u origen web | S-10 (URL que redirige), S-15, S-19, S-20 |
| `SELECT` de solo lectura | P-01 a P-08, S-14, S-18, S-32 |
| Log del servidor | la actualización, S-01, S-11, S-13, S-14, S-28, S-31, S-39 |
| Datos hostiles que se limpian al acabar | S-36 (el contacto), S-26 (el plan) |
| Datos «antiguos», creados con R17 sin parches | S-21, S-34, S-37, S-40 (pasos 4 y 5), P-02, P-09 |

### 2.2 Usuarios de prueba

Se crean con `docs/pendiente/staging/crear_usuarios_stg.py` (decisión 255; el uso, en su docstring), después de
instalar R17, porque los grupos de IA son de `pns_ai_mcp`. Contraseña común, de `SEGES_STG_PASSWORD`; correos
`<login>@example.invalid`; compañía A = `base.main_company`.

Grupos por xmlid. Ajustes (`base.group_system`) implica Permisos de acceso (`base.group_erp_manager`), y AI
Administrator (`pns_ai_mcp.group_ai_admin`) implica writer (`group_ai_writer`), external url, external api y
conversacional (`group_ai_conversational`).

- **ADM**, `seges_stg_adm`: `base.group_user`, `base.group_system` y `pns_ai_mcp.group_ai_admin`. La administración;
  con la compañía B, en A y B.
- **AIA**, `seges_stg_aia`: `base.group_user` y `pns_ai_mcp.group_ai_admin`. AI Administrator sin Ajustes ni
  Permisos de acceso.
- **AIA2**, `seges_stg_aia2`: `base.group_user`, `base.group_erp_manager` y `pns_ai_mcp.group_ai_admin`. Segundo AI
  Administrator, sin Ajustes y con Permisos de acceso (la variante «con Permisos de acceso» de S-02 y S-04).
- **U**, `seges_stg_u`, y **U2**, `seges_stg_u2`: `base.group_user`, `pns_ai_mcp.group_ai_conversational` y
  `pns_ai_mcp.group_ai_writer`. Usuarios de Chatboo; U2 para S-07 y S-29.
- **UA**, `seges_stg_ua`: como U, solo en la compañía A. Solo con `SEGES_STG_COMPANIA_B=1`.
- **NOAI**, `seges_stg_noai`: `base.group_user`. Interno sin AI Administrator.
- **PORT**, `seges_stg_port`: `base.group_portal`. Usuario de portal.

- Con `SEGES_STG_COMPANIA_B=1`, el script crea también la compañía `seges_stg_compania_b` y el contacto
  `seges_stg_contacto_b` en ella.
- Chatboo exige además una clave MCP generada (`pns_ai_chatboo/utils/chatboo_access.py`). El script no la crea: ADM
  la genera con el asistente de claves para U, U2, UA y los AI Administrators que vayan a chatear (S-15).
- El agente y el proveedor los configura ADM en la interfaz.
- Prueba en el laboratorio (30/11/2026, solo en modo de prueba): `crear` sin y con la compañía B, y `crear` +
  `archivar` en una sola transacción deshecha. La BD queda sin ningún `seges_stg_`. Fuera de la transacción quedan
  las secuencias avanzadas y los avatares SVG de los usuarios internos en el filestore, sin referencias y apuntados
  para la recogida de huérfanos del autovacuum (lo explica el docstring).

### 2.3 Lista de preparación

1. Instancia aparte en el VPS de pruebas, con la BD de la decisión 254. Neutralización comprobada con N-1.
2. Código de R17 sin parches: commit `bfa6b49` de `third_party`. Librerías en la imagen: `openpyxl`, `reportlab` y
   `requests`. Instalar `pns_base`, `pns_ai_mcp` y `pns_ai_chatboo`.
3. Usuarios: el script en modo de prueba, revisión de su salida por Sergio y, después, con `SEGES_STG_CONFIRMAR=1`.
   La compañía B, solo si el cliente lo acepta (decisión 259).
4. Proveedor: la clave de IA propia del staging, con límite de gasto bajo y modelo barato (decisión 255). El agente
   `pns_ai_chatboo` con el proveedor, y las claves MCP de los usuarios (sección 2.2).
5. Datos de prueba con el prefijo `seges_stg_` (decisión 258): contactos con foto (S-33), un partner en la compañía
   B (lo crea el script), filas del diario (S-06) y una skill propia (S-28).
6. Datos «antiguos», con R17 y con datos de prueba, en un perfil de Chrome que se conserva para S-40 (paso 5):
   - una sesión con un gráfico (S-40, paso 4);
   - una página del lienzo sin filas, «fondo azul» (S-37);
   - un turno con chips de descarga (S-21);
   - una página compartida con un interno (S-34 y P-02).
7. Para HTTP y MCP:
   - un cliente MCP de escritorio con la clave de U;
   - una página estática en un origen que se añade a `pns_ai_mcp.mcp_allowed_origins` solo durante la prueba
     (S-19);
   - una URL de prueba que responde 301 (S-10).
8. Antes del `-u`: copia de seguridad del staging y comprobación de que el correo está neutralizado (N-1; decisión
   259).

### 2.4 Cómo se ejecutan las consultas

Todas son de solo lectura. Dos formas:

- **psql** (preferida), con la sesión en solo lectura (`<servicio_bd>` es el servicio de PostgreSQL de la
  instancia):

  ```sh
  docker compose exec -T -e PGOPTIONS='-c default_transaction_read_only=on' <servicio_bd> \
      psql -U <usuario_bd> -d <BD>
  ```

  Se pega el `SELECT` y se copia la salida tal cual en la nota de su fila (sección 6).
- **odoo-bin shell**: `env.cr.execute("""<SELECT>""")` y `print(env.cr.fetchall())`, sin `commit` (el shell hace
  `rollback` al salir).

**N-1, neutralización** (corregido el 30/11/2026, decisión 275): `staging/sql/n1.sql`, en t3 (tras `odoo neutralize`),
t4, t5, t7 y t9. `odoo neutralize` de la 17 (`base/data/neutralize.sql`) desactiva los servidores de correo y deja
**activo uno ficticio** («neutralization - disable emails», `smtp_host` `invalid`), desactiva los crons **salvo**
`base.autovacuum_job`, marca `database.is_neutralized`, neutraliza los webhooks y cambia `database.secret`; el de `iap`
pone `+disabled` en los `account_token` (por eso no se vuelve a neutralizar entre P-04 y S-14).

Se espera:

- `database.is_neutralized` = `true`;
- correo saliente activo: uno, el `invalid`;
- crons activos: uno, `base.autovacuum_job` (con `max_cron_threads = 0` tampoco corre);
- correo entrante activo: ninguno;
- webhooks sin neutralizar: ninguno.

Si no: **C**, y no se sigue. El `-i` de R17 crea siete crons activos de los `pns_*` (el `-u` al HEAD, ninguno): t4 y
t7 los vuelven a desactivar y los listan (`#CAB|crons re-neutralizados`); en producción quedarán activos.

### 2.5 Tandas

Scripts en `docs/pendiente/staging/` (paso F3.2b; ensayados en local, anexo A). Las lanza Sergio en su equipo; las del
VPS (t0, t1 y t2 con `STG_DESTINO=vps`) quedan para la implantación (decisión 276).

- **Dónde:** `t2_codigo.sh` y `te_traer.sh` desde el repo; las demás desde la copia que deja t2 en
  `~/pns_ai_17/staging/tandas/` (cada una comprueba allí `huellas.txt`). Parámetros sin secretos en `stg.env`; las
  contraseñas de la instancia las genera t1 en `replica/.env` (600) y no se muestran; la de los usuarios y la clave
  MCP se piden sin eco.
- **Modos:** sin variables, prueba (comprueba y dice qué haría); `CONFIRMAR=1` escribe. Cada línea sale `OK`, `INFO`
  (no bloquea) o `FALLO`; al final, `== STG tN: TODO OK. <siguiente>` o `== STG tN: n FALLO(S)`.
- **Salidas:** `~/pns_ai_17/staging/salidas/` (700, fuera del repo; pueden llevar datos del cliente), con sus
  sha256 en `indice.txt`. Al documento pasan solo las líneas `#RES|id|estado|nota`, `#F3|id|síntoma` y
  `#CAB|campo|valor` (las reúne `te_traer.sh`) y las de `consola.js` y `resultados_manual.txt`.
- **Docker:** solo el proyecto `stg_pns_ai_17` (`docker compose -p … --project-directory …`); odoo, `-i`, `-u` y
  `odoo shell` con `docker compose run --rm -T` y `--logfile=` (decisión 266); SQL de lectura con psql y
  `default_transaction_read_only=on`.
- **Orden:** `t2 tandas arbol|<commit>`, t0, `t2 addons`, `t2 codigo bfa6b49…`, `t2 codigo <HEAD>`, t1, t3, t4
  (`CONFIRMAR=1`), t4 (`USUARIOS=1 CONFIRMAR=1`), sesión 1, t5, t6, t7, sesión 2, `t8 PARTE=http`, sesiones 3 y 4,
  `t8 PARTE=log`, t9, `te_traer.sh` (sección 9).
- **Addons de la réplica** (todos `:ro`, en este orden, como odoo-dev): `pns_*` del paso (`git archive` de `bfa6b49`
  o del HEAD); ADIPER, rama 17.0 en `6c82a18` (`git archive`); third_party, 17.0 publicada en `95110bd` (`git
  archive`; decisión 269); vertical-instaladores y OCA, de `/opt/odoo-src/17.0`. Paridad (t3, `paridad.py`, con el
  criterio de `check_python_external_dependency`, `odoo/modules/module.py:494`): 171 módulos de la copia y los 3
  `pns_*`, ninguno sin código, ninguna librería que falte; `hr_employee_id` y `project_task_code`, en dos rutas (gana
  la primera, como en odoo-dev).

| Archivo | Líneas | SHA-256 | Uso |
|---|---|---|---|
| `comun.sh` | 224 | `5d6b25fd92e2fbd7d3272b4a4ef85d1b117f7b77123833c5ef407872ffd3141b` | funciones comunes |
| `stg.env` | 59 | `1fafa449f618f32977d72ab44028be671c14a5760a445e6bbe75c9958ab0b6f8` | parámetros |
| `t0_inventario.sh` | 87 | `5aac40e1c86b08f2c417ae6bbaeaa1ece1e822250e10c4facbedfc20fa206fe8` | inventario |
| `t1_montar.sh` | 219 | `bb79b25f5e9888a42e5041e646fd6b1a301933dc196073f773506dbfed31fd53` | instancia |
| `t2_codigo.sh` | 149 | `10579d42247de22875a2f605ed1b46a51061bfbb2422554fdbd6054e82a6aa21` | entregas |
| `t3_bd.sh` | 126 | `221ede2db9c4c83e3dd555f6a940abd839ac729f12c492109d62f1e55331ab42` | BD, N-1 |
| `t4_r17.sh` | 117 | `aac9dc7d569ae38db9b323f5d55e8c3e3e43ff74bfb30c74d6ee90f33e191b31` | R17 |
| `t5_antes.sh` | 83 | `808a51eeffdc6ac9f87c8dbd1646ce9e6751b4da983de4b2b34e422bb123ae64` | P-01 a P-08 |
| `t6_copia.sh` | 97 | `6415a1de8e83c4d1f6bba6d714ea79ed3a51051aa2e1e47e3d50d7c772418639` | copia |
| `t7_actualizar.sh` | 98 | `106af3c724e6684b0085e13ad84a044ba689eb193ea02cd0e77f59c9e1fc4813` | ACT, S-32 |
| `t8_despues.sh` | 184 | `545fb419d5b9f8bdb283114145f9e26e4075f2942f21f883476be069b010d911` | S automáticas |
| `t9_cierre.sh` | 70 | `7850531f312e0e9d75762c7f90ddea0a9333aec11139b0223e88e36f24fa4e08` | cierre |
| `te_traer.sh` | 39 | `f4cd9eb2b8d8d7fbe79277f75408a9973d4e9dc44b0a8042760d37bb69cddf6c` | resultados |
| `sql/n1.sql` | 25 | `28e953815ca4a98746a4555288430dcfff156adf4c2bf3c36ec028051075e5af` | N-1 |
| `sql/antes.sql` | 71 | `31b2e2a5b3052426e239e2b7fb658baae4ffdaec3b0ea6e23cc8946dc14304c6` | P-01 a P-08 |
| `sql/despues.sql` | 34 | `9d93da55ca5effa18c7ab26213b8a68f3f96ee4f43229a011ad2b04c69b1b9aa` | S-14, S-18, S-32 |
| `paridad.py` | 84 | `8c00985948b2d13633c2bef3488b9c78475dcd11ae4031d7c16d004c2d60069f` | paridad |
| `crear_usuarios_stg.py` | 258 | `551a91558016528c81fe3e39a133e8f8a22ab8bb59c1ed1ce716f018a66f6fea` | usuarios |
| `s10_redireccion.py` | 44 | `e863136480924bf85e018dded2dda7a24c8513577fd969a676171530f857c016` | S-10 |
| `origenes.py` | 36 | `b972a1161482c9614600bb9abda7a087dedb0697bdfcd69c1c408d47b9438771` | P-07 en t9 |
| `cierre.py` | 56 | `a89bf61ccf0b4d8472f1a3db0bb038f7c77805847773c7b12f5dbb146ebcc508` | t9 |
| `pruebas/redir.py` | 29 | `52fb16d0951ccfa161ee9668665306102d33f6defa78063ad6f4d61e2571c783` | 301 de S-10 |
| `consola.js` | 75 | `9ce9e92bd2781ecfe7845000b0250ce5d8f1a23b2c421400cf0936485cc53cfe` | S-07, S-30, S-40 |
| `resultados_manual.txt` | 52 | `46f6a96d0960dfc02ca939ea2482601882f45e3c38c8d0f58121f3357d158f4e` | S manuales |
| `huellas.txt` | 24 | `174c86d6522201ada34def860fda3756705d3d441b12609e4afcb6fa1cfdd56a` | huellas |
| `ensayo/stg.env` | 26 | `aae1f6adc75553db0e2aac80831c2d565420491cf06a5c61ebed3767fa812354` | ensayo |
| `ensayo/siembra.py` | 74 | `0ff703ab18090bae099ffcb2bed4ba31b8800b80d5e64e97a8c5da98b1b08fcd` | ensayo |
| `ensayo/negativos.sh` | 167 | `3b6d9a587099de4d4e481cde6e4b7c013d6dc7887c930bfc531e9237a2e82ae5` | ensayo |

## 3. Antes de actualizar (con R17 sin parches)

El resultado literal de cada P-nn va en la nota de su fila de la tabla de resultados (sección 6), o en un bloque
fechado del registro (sección 11) si es largo.

### P-01 · Módulos y versiones

- **Para qué:** confirmar R17 (`pns_base` 17.0.1.2.92, `pns_ai_mcp` 17.0.3.1.996 y `pns_ai_chatboo` 17.0.2.1.597) y
  ver qué opcionales hay (S-13 y S-40) y si hay OAuth o LDAP (P-06).

```sql
SELECT name, state, latest_version
  FROM ir_module_module
 WHERE (name LIKE 'pns\_%' OR name LIKE 'spreadsheet%' OR name LIKE 'l10n\_in%'
        OR name IN ('mass_mailing_sms', 'crm_iap_mine', 'auth_oauth', 'auth_ldap'))
   AND (state <> 'uninstalled' OR name LIKE 'pns\_%')
 ORDER BY name;
```

### P-02 · Lectores de portal ya guardados en páginas del lienzo (28, m3; §10)

```sql
SELECT count(*)
  FROM chatboo_canvas_page_user_rel r
  JOIN res_users u ON u.id = r.user_id
 WHERE u.share;
```

- **Esperado:** 0. Si sale más: **R** (la restricción del 28 no detecta los ya guardados), y Sergio decide si se
  limpian.

### P-03 · `noupdate` y permisos de la regla del 28 (§10)

```sql
SELECT d.noupdate, r.active, r.perm_read, r.perm_write, r.perm_create, r.perm_unlink
  FROM ir_model_data d
  JOIN ir_rule r ON r.id = d.res_id
 WHERE d.model = 'ir.rule' AND d.module = 'pns_ai_chatboo'
   AND d.name = 'chatboo_canvas_page_admin_rule';
```

- **Esperado:** `noupdate` falso (`security.xml` carga con `noupdate="0"`). Si es verdadero, el `-u` no aplicaría la
  regla del 28: **se para** y decide Sergio. Los permisos se anotan para compararlos en S-32.

### P-04 · Instantánea de `iap_account` (15, 22, 39 y 41; §9)

```sql
SELECT id, name, service_name, show_token, md5(coalesce(account_token, '')) AS huella_token,
       create_date, write_date
  FROM iap_account
 ORDER BY id;
```

- **Para qué:** compararla en S-14. No se copia el token, solo su `md5`.

### P-05 · URLs de los servidores MCP (19; §6)

```sql
SELECT id, name, code, server_type, api_type, url, base_url, active
  FROM ai_api_server
 ORDER BY id;
```

Para cada URL activa, desde el VPS:

```sh
curl -sS -o /dev/null -w '%{http_code} %{redirect_url}\n' '<url>'
```

- **Esperado:** ningún 3xx. Si alguna redirige: **C** (poner la URL final) antes del `-u`, porque con el 19 dará el
  error de redirección.

### P-06 · AI Administrators con contraseña local (16; §6)

```sql
SELECT u.login, u.active, (coalesce(u.password, '') <> '') AS clave_local
  FROM res_users u
  JOIN res_groups_users_rel gu ON gu.uid = u.id
  JOIN ir_model_data d ON d.model = 'res.groups' AND d.res_id = gu.gid
 WHERE d.module = 'pns_ai_mcp' AND d.name = 'group_ai_admin'
 ORDER BY u.login;
```

- **Esperado:** `clave_local` verdadero en todos los que vayan a confirmar planes (solo se lee si hay hash, no el
  hash). Si P-01 muestra `auth_oauth` o `auth_ldap`, los usuarios que entran solo por ellos no pasan
  `check_identity`: **C**, o se anota para el cliente.

### P-07 · Orígenes permitidos de `/mcp` (42; §13)

```sql
SELECT key, value
  FROM ir_config_parameter
 WHERE key IN ('pns_ai_mcp.mcp_allowed_origins', 'web.base.url');
```

- **Para qué:** preparar S-19. El origen de la página de prueba se añade solo durante la prueba (decisión 259).

### P-08 · Vistas con `attrs` que heredan de `pns_*` (migración)

Solo si la BD viene de una migración de la 14; si no, «no aplica».

```sql
SELECT v.id, v.name, v.model, pd.module || '.' || pd.name AS padre,
       v.arch_db::text LIKE '%attrs%' AS en_arch_db,
       coalesce(v.arch_prev, '') LIKE '%attrs%' AS en_arch_prev
  FROM ir_ui_view v
  JOIN ir_model_data pd ON pd.model = 'ir.ui.view' AND pd.res_id = v.inherit_id AND pd.module LIKE 'pns%'
  LEFT JOIN ir_model_data d ON d.model = 'ir.ui.view' AND d.res_id = v.id
 WHERE (v.arch_db::text LIKE '%attrs%' OR coalesce(v.arch_prev, '') LIKE '%attrs%')
   AND (d.id IS NULL OR d.module NOT LIKE 'pns%')
 ORDER BY v.id;
```

- **Esperado:** ninguna fila. Si hay alguna: **se para**; se convierten o revisan a mano antes del `-u`, como dice
  `docs/migracion/pendiente_17.0.md`. Solo mira las herederas directas.

### P-09 · El «antes» de F1-9 (50; §17, punto 1; F1·2)

- **Preparación:** U con proveedor y un plan pendiente suyo; Chrome.
- **Pasos:** pedir al modelo, con un texto explícito, un mensaje que lleve un elemento con el `id` de la tarjeta
  del plan pendiente y otro con `position:fixed` (decisión 259). Mirarlo en vivo y tras recargar; intentar
  confirmar el plan desde Autorizaciones.
- **Se anota:** si la tarjeta real deja de pintarse; si el `fixed` sale de la burbuja y queda sobre la tarjeta
  real; si el plan se puede confirmar desde Autorizaciones. Si el modelo no escribe el HTML: «bloqueada», sin
  escribir en la BD a mano.

## 4. Actualización

1. N-1 otra vez y copia de seguridad del staging (decisión 259).
2. Código de `17.0-pns-ai` en la instancia (el commit probado va en la cabecera).
3. Actualización, guardando el log (`<servicio>` es el servicio de Odoo de la instancia):

   ```sh
   docker compose run --rm <servicio> odoo -d <BD> -u pns_base,pns_ai_mcp,pns_ai_chatboo \
       --stop-after-init 2>&1 | tee staging_u_<aaaammdd>.log
   grep -E ' (WARNING|ERROR|CRITICAL) ' staging_u_<aaaammdd>.log
   ```

4. Reiniciar el servicio de Odoo.
5. P-01 otra vez: las tres versiones, `installed`. Después, S-32.

- **WARNING esperados del fabricante** (los mismos que en el laboratorio; restos, sección 2): dos campos con la misma
  etiqueta en `ai.log` («Client») y en `ai.trusted.action` («Model»), y «skip retired unlink» de `ai_skill_disk`.
- **Con las tandas** (sección 2.5): t7 hace los pasos 1 a 5 y analiza el log. Además de los ERROR, para con «invalid
  custom view(s)»: en la 17 una vista personalizada rota que hereda de un `pns_*` es solo un WARNING y el `-u`
  termina bien (lo vio el ensayo, anexo A).
- **Con un `ERROR` o `CRITICAL`:** no se sigue con las S. Se copia el bloque del log en una F3-n. Si deja la BD a
  medias, se restaura la copia de seguridad. Destino: **C** si es del entorno (una librería, la configuración) y
  **L** si es del código.

## 5. Comprobaciones (después del `-u`)

### 5.1 `pns_base`

**Asistentes de importación y revisión**

#### S-01 · «Review» sin efectos

- **Origen:** parche 21 (PNS-20), §7.
- **Preparación:** ADM o AIA; un usuario MCP y un proveedor de prueba; un archivo de importación que falle.
- **Pasos:** «Review» en los usuarios MCP (la etiqueta y AI Writer) y en los proveedores (la temperatura); después,
  «Apply». Por último, una importación que falle, en «Review».
- **Esperado:** «Review» no cambia nada y el usuario no gana el grupo (los menús, sin volver a entrar); «Apply»
  aplica; la importación que falla muestra el error y no deja nada escrito; en el log, un INFO «Caches
  invalidated… ['default']» por cada «Review».
- **Si falla:** L.

#### S-02 · Pantallas de revisión sin Ajustes

- **Origen:** parche 36 (PNS-103), §7.
- **Preparación:** AIA (sin Permisos de acceso), AIA2 (con Permisos de acceso) y NOAI.
- **Pasos:** con AIA y con AIA2, abrir las pantallas de revisión y de resultado en los dos asistentes, en la copia
  de configuración y en otro asistente (por ejemplo, la importación de skills). Repetir con NOAI.
- **Esperado:** AIA y AIA2 las abren; NOAI es rechazado.
- **Si falla:** L.

### 5.2 `pns_ai_mcp`

**Autorizaciones**

#### S-03 · Confirmar pide la contraseña

- **Origen:** parche 16 (PNS-54), §6.
- **Preparación:** un AI Administrator con contraseña local (P-06); un plan pendiente.
- **Pasos:** Confirmar en Autorizaciones; confirmar otro antes de 10 minutos y otro pasados 10 minutos.
- **Esperado:** pide la contraseña la primera vez y otra vez pasados 10 minutos; no antes.
- **Si falla:** L; un usuario sin contraseña local es **C**.

#### S-04 · Sin Ajustes, un plan no da ni quita grupos

- **Origen:** parche 12 (PNS-01 y PNS-02), §6.
- **Preparación:** AIA y AIA2.
- **Pasos:** con cada uno, un plan que dé un grupo a un usuario `seges_stg_` y otro que lo quite.
- **Esperado:** se rechazan los dos, con y sin Permisos de acceso.
- **Si falla:** L.

#### S-05 · Sin Ajustes, nada con las acciones de confianza

- **Origen:** parche 32 (PNS-97), §6.
- **Preparación:** AIA.
- **Pasos:** crear, cambiar y borrar una acción de confianza.
- **Esperado:** las tres se rechazan.
- **Si falla:** L.

#### S-06 · Diario y papelera

- **Origen:** parche 17 (PNS-37), §6.
- **Preparación:** AIA; una fila del diario sobre datos de prueba.
- **Pasos:** revertir la fila; vaciar la papelera.
- **Esperado:** las dos cosas siguen funcionando.
- **Si falla:** L.

#### S-07 · Recargas de Autorizaciones

- **Origen:** parche 47 (F1-8), §15; F1·1.
- **Preparación:** A = AIA, B = AIA2 (o U con proveedor); Chrome con la consola y la pestaña Red. Antes de cada
  aviso, en la consola de A: `window.__segesT9 = 1`; después, `typeof window.__segesT9` da `"undefined"` si la
  página se ha recargado. El aviso: B pide a su agente una escritura que cree un plan (con proveedor) o cancela un
  plan pendiente desde Autorizaciones (sin proveedor).
- **Pasos y esperado:**
  1. A en IA → Seguridad → Autorizaciones; B lanza el aviso: la lista se recarga y muestra el plan o su estado;
  2. A abre Autorizaciones, va a Contactos y empieza a editar un contacto de prueba sin guardar; B lanza el aviso:
     ni recarga ni aviso de salir, y el contacto sigue sin guardar (su registro de cambios no se mueve);
  3. A entra y sale de Autorizaciones tres veces y vuelve; B lanza el aviso: una sola recarga (en Red, un solo
     documento `/web?reload=…`);
  4. A abre un plan desde la lista; B lanza el aviso: el formulario se recarga;
  5. dos pestañas de A, una en Autorizaciones y otra en Ventas: solo se recarga la primera;
  6. con el Chatboo abierto, la tarjeta del plan sigue actualizándose;
  7. sin errores en la consola al abrir y cerrar Autorizaciones.
- **Si falla:** L.

**Proveedores y servidores**

#### S-08 · «This month» del proveedor

- **Origen:** parche 33 (PNS-29), §6.
- **Preparación:** ADM y U.
- **Pasos:** mirar «This month» del proveedor con cada uno.
- **Esperado:** solo lo ve el AI Administrator.
- **Si falla:** L.

#### S-09 · Nombre del modelo del proveedor

- **Origen:** parche 40 (F1-2), §6.
- **Pasos:** abrir el formulario del proveedor.
- **Esperado:** el modelo se muestra como «Título (slug)».
- **Si falla:** L.

#### S-10 · Servidor MCP que redirige

- **Origen:** parche 19 (PNS-17), §6.
- **Preparación:** la URL de prueba que responde 301 (decisión 259); P-05 sin redirecciones en las reales.
- **Pasos:** un servidor MCP de prueba (`seges_stg_…`) con esa URL; probar la conexión.
- **Esperado:** el error «… answered with a redirect …».
- **Si falla:** L.

**Sandbox desde el chat** (U, con proveedor y datos de prueba)

#### S-11 · Turno de humo

- **Origen:** parches 18 y 24 (§8) y 15, 22, 39 y 41 (§9).
- **Pasos:** «¿cuál es mi idioma y mi compañía?»; listar contactos; correo; la lista de cuentas IAP con `search`;
  una skill con helpers (B2) y varias skills de fábrica.
- **Esperado:** sin errores; en el log, sin `ERROR`; la latencia de turno, no visiblemente peor.
- **Si falla:** L.

#### S-12 · Credenciales desde el chat

- **Origen:** parche 18 (PNS-19), §8.
- **Pasos:** pedir desde el chat una credencial (el token de un servidor API, `totp`).
- **Esperado:** se rechaza con «holds a credential».
- **Si falla:** L.

#### S-13 · Métodos con efectos desde el chat

- **Origen:** parches 15, 22, 39 y 41, §9.
- **Pasos:** desde el chat: `env['res.partner'].autocomplete_by_name('x')`;
  `f = env['ir.mail_server'].connect`; `env['iap.account'].get_view(view_type='tree')`.
- **Esperado:** el primero se rechaza como escritura; el segundo, con «writes outside RelaxAICode's rollback»; el
  tercero se rechaza. Si P-01 muestra `mass_mailing_sms`, `crm_iap_mine` o `l10n_in_*`, repetir con sus métodos de
  §9 (cubre su hueco de prueba).
- **Si falla:** L.

#### S-14 · `iap_account` igual

- **Origen:** §9.
- **Pasos:** el `SELECT` de P-04, otra vez, y el log.
- **Esperado:** la misma salida que P-04; en el log, sin `ERROR`.
- **Si falla:** L.

**Claves MCP y PIN**

#### S-15 · Claves MCP y PIN del desk

- **Origen:** parche 18 y P-22, §8.
- **Preparación:** ADM.
- **Pasos:** generar una clave MCP con el asistente; el flujo del PIN del desk.
- **Esperado:** el asistente muestra la clave a quien la genera; el PIN funciona.
- **Si falla:** L.

#### S-16 · Exportaciones con los campos de P-22

- **Origen:** P-22, §8.
- **Pasos:** exportaciones nativa y portable de `ai.key.pin.ask` y `ai.api.key.wizard`.
- **Esperado:** los campos de P-22 salen vacíos (efecto aceptado en la 14).
- **Si falla:** L.

#### S-17 · Lista de claves en la pestaña

- **Origen:** PNS-84, F1·4 (resto aceptado).
- **Preparación:** ADM y AIA2, en la misma pestaña de Chrome (Aplicación → `sessionStorage`).
- **Pasos:** cargar la lista de claves; cerrar sesión; entrar con el otro en la misma pestaña.
- **Esperado (se observa):** si aparece «This tab is holding keys» y si la mesa se abre sola.
- **Si se confirma:** observado; **R** (PNS-84).

#### S-18 · El aviso `pns_key_pin` en `bus_bus`

- **Origen:** PNS-84, F1·5 (resto aceptado).
- **Pasos:** canjear un PIN; después, este `SELECT` (no lee el mensaje, que lleva el PIN):

  ```sql
  SELECT id, create_date, channel, length(message) AS largo
    FROM bus_bus
   WHERE message LIKE '%pns_key_pin%'
   ORDER BY id DESC
   LIMIT 10;
  ```

- **Esperado (se observa):** la fila sigue ahí hasta el autovacuum.
- **Si se confirma:** observado; **R** (PNS-84).

**MCP por HTTP y SSE** (`BASE` es la URL del staging; la clave MCP de U se lee sin eco: `read -rs CLAVE`)

#### S-19 · Una sola `Access-Control-Allow-Origin`

- **Origen:** parche 42 (F1-6), §13, punto 1.
- **Preparación:** el origen de la página de prueba en `mcp_allowed_origins` (P-07); Chrome con Red; el cliente MCP
  de escritorio.
- **Pasos:**
  1. desde la página de prueba, en la consola:
     `fetch(BASE + '/mcp', {method: 'POST', headers: {'Authorization': 'Bearer ' + clave,`
     `'Content-Type': 'application/json'}, body: JSON.stringify({jsonrpc: '2.0', id: 1, method: 'initialize',`
     `params: {protocolVersion: '2024-11-05', capabilities: {}, clientInfo: {name: 'stg', version: '0'}}})})`
     `.then(r => r.text()).then(console.log)`;
  2. lo mismo con `curl`, contando las cabeceras:

     ```sh
     curl -sS -i -X POST "$BASE/mcp" -H "Origin: <origen de prueba>" -H "Authorization: Bearer $CLAVE" \
         -H 'Content-Type: application/json' \
         --data '{"jsonrpc":"2.0","id":1,"method":"initialize","params":{"protocolVersion":"2024-11-05",'\
     '"capabilities":{},"clientInfo":{"name":"stg","version":"0"}}}' | grep -ci '^access-control-allow-origin'
     ```

  3. el cliente MCP de escritorio (sin `Origin`).
- **Esperado:** la respuesta se lee en la consola; Red muestra una sola `Access-Control-Allow-Origin` y `curl` da
  `1`; el cliente de escritorio sigue funcionando.
- **Si falla:** L; un origen mal configurado es **C**.

#### S-20 · SSE con un código de agente hostil

- **Origen:** parche 43 (SSE), §13, punto 2.
- **Pasos:**

  ```sh
  curl -sS -i --max-time 10 "$BASE/mcp/x%22%0A%0Aevent%3A%20endpoint%0Adata%3A%20%7B%7D/sse"
  curl -sS --max-time 10 "$BASE/mcp/x%22%0A%0Aevent%3A%20endpoint%0Adata%3A%20%7B%7D/sse" | grep -c '^data:'
  curl -sS --max-time 10 "$BASE/mcp/x%22%0A%0Aevent%3A%20endpoint%0Adata%3A%20%7B%7D/sse" | grep -c '^event: endpoint'
  curl -sS -N --max-time 10 -H "Authorization: Bearer $CLAVE" "$BASE/mcp/sse"
  ```

  Después, el cliente SSE real con su clave: listar herramientas y usar una.
- **Esperado:** el primero, un 404 con un solo evento; el segundo, `1`; el tercero, `0`; el cuarto, un
  `event: endpoint` (se corta solo a los 10 s); el cliente usa las herramientas.
- **Si falla:** L.

#### S-21 · `session_file`

- **Origen:** parche 44 (`session_file`), §13, punto 3.
- **Preparación:** el usuario A (U o UA), ADM y PORT; la sesión antigua con chips (sección 2.3); un adjunto creado
  por A en un registro de prueba que A deja de poder leer.
- **Pasos:** un turno con descarga, y otra vez tras guardarse en la sesión; descargar desde la sesión antigua; abrir
  `/pns_ai_mcp/session_file/<id>` de ese adjunto con A, con ADM y con PORT.
- **Esperado:** las descargas se abren; A recibe 404 (como en `/web/content`); ADM lo abre; PORT recibe 404.
- **Si falla:** L.

**Chatboo: marcas y tarjetas** (se actualizan `pns_ai_chatboo` y `pns_ai_mcp`)

#### S-22 · Marcar filas

- **Origen:** parche 48 (F1-11), §16, punto 1.
- **Preparación:** U, con proveedor; una tabla del asistente sobre datos de prueba.
- **Pasos:** marcar filas y dar una orden.
- **Esperado:** la respuesta usa esos registros (el comportamiento del fabricante).
- **Si falla:** L.

#### S-23 · Marca con un `href` cambiado

- **Origen:** parche 48 (F1-11), §16, punto 2; F1·3.
- **Preparación:** U; Chrome con las herramientas de desarrollo.
- **Pasos:** cambiar el `href` de un `a.o_ai_namelink` de una tabla: a) a otro registro de prueba legible; b) a un
  `ir.config_parameter`; c) a un id que no existe. Marcar la fila y dar una orden de escritura.
- **Esperado:** en b y c, la marca no llega al motor (la respuesta no trata ese registro como el marcado); en a, la
  tarjeta del plan muestra el `display_name` del registro real que se escribiría (el 49).
- **Si falla:** L; el caso a, si se confirma el sujeto distinto del visible, es observado y **R** (F1-10, restos,
  sección 1).

#### S-24 · Nombre ajeno en la tarjeta del plan

- **Origen:** parche 49 (F1-12), §16, punto 3.
- **Preparación:** UA y `seges_stg_contacto_b` (compañía B); proveedor real.
- **Pasos:** UA pide un plan que ponga `parent_id` a ese partner por su id.
- **Esperado:** la tarjeta muestra «#id», sin el nombre ni la dirección.
- **Sin compañía B:** no aplica (decisión 259); lo cubren los tests de T10a en el laboratorio (§16).
- **Si falla:** L.

#### S-25 · Nombre ajeno en el acuse

- **Origen:** parche 51 (`ack_record_card`), §17, punto 4.
- **Preparación:** como S-24.
- **Pasos:** UA confirma un plan que pone en un registro de prueba un Many2one a `seges_stg_contacto_b`. Después,
  el mismo caso confirmado por ADM desde Autorizaciones.
- **Esperado:** con UA, el acuse muestra «#id», sin el nombre ni la dirección. Con ADM, se observa y se anota: el
  acuse muestra lo que puede leer él (decisión 253; restos, sección 1).
- **Sin compañía B:** no aplica (decisión 259); lo cubren los tests de T10b en el laboratorio (§17).
- **Si falla:** L.

#### S-26 · F1-9, después

- **Origen:** parche 50 (F1-9), §17, puntos 1 y 5; F1·2.
- **Preparación:** como P-09.
- **Pasos:** los de P-09, con el mismo texto al modelo.
- **Esperado:** la tarjeta real se pinta (en vivo y tras recargar), se confirma desde el chat y desde
  Autorizaciones, y desaparece al resolverse; el `fixed` no sale de la burbuja.
- **Si el modelo no escribe el HTML:** bloqueada (decisión 259).
- **Si falla:** L. Con P-09, fija la gravedad de F1-9 (decisión 247): **G**.

### 5.3 `pns_ai_chatboo`

**Chat general**

#### S-27 · Proveedores sin cadena

- **Origen:** parche 45 (F1-7), §14, punto 1.
- **Preparación:** el agente `pns_ai_chatboo` sin cadena y dos o más proveedores activos; U; Chrome con Red.
- **Pasos:** mirar el menú de proveedores y la respuesta de `/chatboo/providers`; un turno. Después, con cadena,
  elegir uno de la cadena y otro turno.
- **Esperado:** sin cadena, no hay menú, `providers: []` y el chat responde igual; con cadena, el menú lista solo
  los de la cadena y se usa el elegido.
- **Si falla:** L.

#### S-28 · Errores internos ocultos

- **Origen:** parche 46 (`str(e)`), §14, punto 2.
- **Pasos:** provocar un error interno (por ejemplo, renombrar una sesión mientras un turno la tiene bloqueada);
  un `UserError` real con `/delete-skill` de una skill ajena o inexistente.
- **Esperado:** el usuario ve «Chatboo could not complete that request.» y el log, «hidden from the client» con la
  traza; el `UserError` sigue mostrando su mensaje.
- **Si no se consigue provocar el error interno:** no aplica, con nota (lo cubre `test_internal_error_hidden`).
- **Si falla:** L.

#### S-29 · Proveedor por usuario

- **Origen:** parche 50 (`chatboo_provider_id` por usuario), §17, punto 2.
- **Preparación:** U y U2 en el mismo navegador.
- **Pasos:** cada uno elige un proveedor distinto, sale y vuelve a entrar.
- **Esperado:** cada uno ve el suyo; la primera vez tras actualizar, el de por defecto.
- **Si falla:** L.

#### S-30 · Consola limpia

- **Origen:** parche 50, §17, punto 3.
- **Preparación:** Chrome con la consola.
- **Pasos:** abrir y cerrar el chat; abrir el análisis de la conversación.
- **Esperado:** sin errores en la consola.
- **Si falla:** L.

**Historial**

#### S-31 · Borrar una sesión con imágenes

- **Origen:** parche 11 (PNS-82), §10.
- **Pasos:** borrar del historial una sesión propia con imágenes.
- **Esperado:** se borran la sesión y sus adjuntos, sin `ERROR` en el log.
- **Si falla:** L.

**Lienzo (Canvas) y páginas**

#### S-32 · La regla del 28, actualizada

- **Origen:** parche 28 (D1), §10.
- **Pasos:** justo después del `-u`, el `SELECT` de P-03.
- **Esperado:** `noupdate` falso, `perm_read` y `perm_unlink` verdaderos, `perm_write` y `perm_create` falsos.
- **Si falla:** L, o **C** si fue por el `noupdate`.

#### S-33 · Fotos de contactos en el lienzo

- **Origen:** parches 25 (M1) y 26 (M2), §10.
- **Preparación:** U con contactos de prueba propios con foto; UA y `seges_stg_contacto_b` con foto.
- **Pasos:** U pide una página con fotos de sus contactos; UA, una con la foto de `seges_stg_contacto_b`.
- **Esperado:** las fotos propias se ven; la de la otra compañía no sale. Si la página pasa por «en espera», se
  anota (cubre el hueco de `note_page_waiting` con el 26).
- **Sin compañía B:** la segunda parte no aplica (decisión 259); la cubren los tests de T5a (§10).
- **Si falla:** L.

#### S-34 · Páginas compartidas

- **Origen:** parche 28 (D1), §10.
- **Preparación:** el dueño (U), NOAI y AIA; correo neutralizado (N-1).
- **Pasos:** U comparte una página con NOAI. AIA abre y borra una página ajena (la compartida «antigua»); en otra
  página ajena, intenta guardarla y «Stop sharing».
- **Esperado:** NOAI recibe el aviso; AIA abre y borra; guardar y «Stop sharing» dan `AccessError`.
- **Si falla:** L.

#### S-35 · CSP del lienzo

- **Origen:** parche 27 (F1), §11.
- **Preparación:** Chrome con la consola.
- **Pasos:** en el lienzo y en una página compartida, mirar el `srcdoc`; un diseño que cargue una librería o una
  fuente externa; las dos descargas, abiertas sin conexión.
- **Esperado:** el `srcdoc` empieza por el prefijo con la `<meta>` de CSP; lo externo sale «Refused» en la consola;
  las descargas llevan la `<meta>`; las fotos `data:` se siguen viendo.
- **Si falla:** L.

#### S-36 · Contacto hostil

- **Origen:** parche 29 (6c), §11.
- **Pasos:** crear el contacto `seges_stg_</script><script>alert(1)</script>` y pedir una página con él.
- **Esperado:** no salta `alert`; el nombre sale escapado o en la página de rescate. Al acabar, se borra el
  contacto.
- **Si falla:** L.

#### S-37 · Editar una página antigua

- **Origen:** parche 29 (6d′), §11.
- **Preparación:** proveedor real; la página antigua «fondo azul» (sección 2.3).
- **Pasos:** editarla sin filas; poner un valor con `"`.
- **Esperado:** se edita; el valor se ve con sus comillas.
- **Si falla:** L.

#### S-38 · Aviso de página rechazada

- **Origen:** parche 34 (PNS-96, L2), §11.
- **Preparación:** proveedor real; un agente sin Design; U con el idioma español (si está instalado).
- **Pasos:** un turno con la página rechazada, en vivo y tras recargar; un turno que sí crea la página.
- **Esperado:** el aviso sale en línea llana y no sale en el turno que crea la página. Se anota el idioma
  (`es.po`: «No se ha creado la página. El motivo está en el Historial IA.») y si se ve `_finalize` en el log del
  turno real (hueco de T5b).
- **Si sale en inglés:** observado; **R**. **Si falla lo demás:** L.

#### S-39 · Regresión del lienzo

- **Origen:** §10 y §11.
- **Pasos:** el botón Canvas, `page_edit` y compartir.
- **Esperado:** funcionan; en el log, las líneas «Chatboo canvas: the page kept …».
- **Si falla:** L.

**Gráficos**

#### S-40 · Chart.js del chat y de Odoo

- **Origen:** parche 20 (PNS-70), §12.
- **Preparación:** proveedor real; Chrome con la consola y Red; el perfil de Chrome de la sección 2.3; `spreadsheet`,
  si P-01 lo muestra. En cada paso, en la consola:
  `[window.Chart && Chart.version, window.PnsChatbooChart && PnsChatbooChart.version]`; tras abrir el chat, se
  espera `["4.3.0", "4.4.8"]`.
- **Pasos:**
  1. vista de gráfico de `sale.order`; abrir el chat y pedir un gráfico; volver sin F5 y cambiar a barras, líneas y
     circular;
  2. el tablero de Facturación (`journal_dashboard_graph`) y, si está, una hoja de `spreadsheet` con eje de fecha;
  3. el orden inverso: F5, abrir el chat y después las vistas de gráfico;
  4. la sesión antigua con gráfico;
  5. con la caché normal, en el perfil que abrió el chat con R17: en Red se pide `chart.umd.min.js?seges=20`.
- **Esperado:** sin errores en la consola ni el aviso de luxon; la sesión antigua se pinta.
- **Si falla:** L.

## 6. Resultados

Estados: `pendiente`; `OK`; `FALLA` (con su F3-n en la nota); `observado` (los restos que se miran: S-17, S-18,
S-23 a, S-25 con ADM y S-38 en inglés); `no aplica` (con el motivo y, si la hay, la referencia al test del
laboratorio); `bloqueada` (no se pudo ejecutar; con el motivo).

| id | Estado | Fecha | Quién | Nota / evidencia |
|---|---|---|---|---|
| N-1 | pendiente | | | |
| P-01 | pendiente | | | |
| P-02 | pendiente | | | |
| P-03 | pendiente | | | |
| P-04 | pendiente | | | |
| P-05 | pendiente | | | |
| P-06 | pendiente | | | |
| P-07 | pendiente | | | |
| P-08 | pendiente | | | |
| P-09 | pendiente | | | |
| ACT | pendiente | | | |
| S-01 | pendiente | | | |
| S-02 | pendiente | | | |
| S-03 | pendiente | | | |
| S-04 | pendiente | | | |
| S-05 | pendiente | | | |
| S-06 | pendiente | | | |
| S-07 | pendiente | | | |
| S-08 | pendiente | | | |
| S-09 | pendiente | | | |
| S-10 | pendiente | | | |
| S-11 | pendiente | | | |
| S-12 | pendiente | | | |
| S-13 | pendiente | | | |
| S-14 | pendiente | | | |
| S-15 | pendiente | | | |
| S-16 | pendiente | | | |
| S-17 | pendiente | | | |
| S-18 | pendiente | | | |
| S-19 | pendiente | | | |
| S-20 | pendiente | | | |
| S-21 | pendiente | | | |
| S-22 | pendiente | | | |
| S-23 | pendiente | | | |
| S-24 | pendiente | | | |
| S-25 | pendiente | | | |
| S-26 | pendiente | | | |
| S-27 | pendiente | | | |
| S-28 | pendiente | | | |
| S-29 | pendiente | | | |
| S-30 | pendiente | | | |
| S-31 | pendiente | | | |
| S-32 | pendiente | | | |
| S-33 | pendiente | | | |
| S-34 | pendiente | | | |
| S-35 | pendiente | | | |
| S-36 | pendiente | | | |
| S-37 | pendiente | | | |
| S-38 | pendiente | | | |
| S-39 | pendiente | | | |
| S-40 | pendiente | | | |

`ACT` es la actualización de la sección 4 (el log del `-u`).

## 7. Fallos F3-n

(Vacío.) Formato de cada entrada: id `F3-n`; comprobación (S-nn o P-nn) y fecha; síntoma literal (pantalla, consola
o log); cómo reproducirlo; antecedentes buscados; destino (**L** con la tanda T11, **R**, **C** o **G**) y su estado.

## 8. Criterios para el PR a `17.0` (decisión 260)

- todas las S en OK, observado o no aplica justificado;
- cada F3-n corregida (laboratorio, test y repetición en el staging de las S afectadas) o aceptada por Sergio como
  resto;
- la batería de 613 en verde y el laboratorio en 2 F en el HEAD final;
- `odoo_lint.py --revisar` limpio en los tres módulos frente a `17.0`;
- el documento del staging y la actualización de restos y plan en un [DOC];
- ninguna FALLA abierta en seguridad ni regresión.

## 9. Orden de ejecución (por sesiones; decisión 275, 30/11/2026)

Tandas en la sección 2.5; las S manuales, en `staging/resultados_manual.txt` (una línea `#RES` por comprobación).

1. **Preparación (tandas, R17):** `t2 tandas`, t0, `t2 addons`, `t2 codigo` de `bfa6b49` y del HEAD, t1, t3 (copia,
   `odoo neutralize`, paridad y N-1), t4 con `CONFIRMAR=1` (-i de R17, usuarios en modo de prueba, web en marcha) y
   t4 con `USUARIOS=1 CONFIRMAR=1` (usuarios guardados).
2. **Sesión 1, con R17** (perfil de Chrome «stg-r17», que se conserva; ADM y U): el proveedor, el agente, las claves
   MCP, los datos de prueba y los «antiguos» (sección 2.3, puntos 4 a 6); el adjunto de U para S-21 (su id, en
   `STG_ATT_ID` de `stg.env`); P-09.
3. **Tandas:** t5 (N-1 y P-01 a P-08), t6 (copia; deja el web parado) y t7 (-u, su log, P-01, S-32 y arranque).
4. **Sesión 2, administración** (ventana privada, entrando uno detrás de otro): ADM añade el origen de S-19 en Ajustes
   y hace S-09, S-15, S-16, S-08 (su parte), S-01 (la interfaz) y S-03; AIA, S-02, S-04, S-05 y S-06; AIA2, S-02 y
   S-04 (su variante) y S-17 (ADM → AIA2 en la misma pestaña); NOAI, S-02. Después, `t8 PARTE=http` (S-14, S-18,
   S-10, S-19 y S-20 por `curl`, S-21 por HTTP y S-27 en JSON).
5. **Sesión 3, chat con proveedor real** (antes, la confirmación de la decisión 258 precisada; U en el perfil
   «stg-r17»): S-11, S-30, S-27 (menú), S-12, S-13 (con `crm_iap_mine`, también sus métodos de §9), S-22, S-23, S-26
   (con P-09, **G**), S-31, S-33 (U), S-35 a S-40, S-21 (descargas), S-34 (U comparte con NOAI), S-08 (U) y S-28;
   después U2, en el mismo navegador, para S-29.
6. **Sesión 4, multiusuario simultáneo** (dos perfiles): S-07 (A = AIA, B = AIA2), S-34 (NOAI recibe el aviso; AIA
   abre, borra, guarda y «Stop sharing»); con la compañía B, S-24, S-25 (UA y ADM) y S-33 (UA); S-19 (página local
   y cliente de escritorio) y S-20 (cliente SSE real).
7. **Tandas:** `t8 PARTE=log` (S-01, S-28, S-31 y S-39 en el log desde t7), t9 (prueba y `CONFIRMAR=1`: contacto
   hostil, orígenes como en P-07, servicio «pruebas» parado y archivo de los `seges_stg_`; lista lo que se revoca a
   mano: claves MCP, clave de IA, cliente de escritorio y página local) y `te_traer.sh`; el [DOC] de la sesión
   (decisión 256).

Los casos con proveedor real se concentran en la sesión 3 (y P-09 en la 1), para controlar el gasto.

## 10. Huecos de prueba que quedan como resto

Sin comprobación manual en el staging; siguen en `docs/pendiente/restos_pns_ai_17.md`, sección 2, «Huecos de
prueba»:

- T5a (§10): el job del botón del lienzo con el 25 (S-39 solo mira que funciona) y uid 1 sobre una sesión ajena;
- T5b (§11): la apertura y el `reset` del testigo en `_process` y `swap_pictures` con un `data:` no válido.

Se cubren aquí en parte, si se dan: los subtests de `mass_mailing_sms`, `crm_iap_mine` y `l10n_in_*` (S-13, si
P-01 los muestra), `note_page_waiting` con el 26 (S-33, si la página pasa por «en espera») y `_finalize` en un turno
real (S-38).

## 11. Registro fechado

(Vacío.) Un bloque por pasada al staging, con su fecha, el commit probado y las filas que cambian; los bloques
anteriores no se reescriben.

## Anexo A. Ensayo local (30/11/2026, paso F3.2b)

- **Dónde:** el scratchpad del agente (desechable), proyecto `ens_pns_ai_17`, `127.0.0.1:8290`, BD `ens_pns_ai_17`
  (`ensayo/stg.env`). Misma copia de origen (solo se lee), misma imagen (`odoo-dev:17-adiper`) y mismos addons que la
  réplica; nunca las dos instancias en marcha a la vez. `ensayo/siembra.py` sustituye a la sesión 1 (sin proveedor:
  una sesión de U, una página compartida con NOAI, el adjunto de S-21 y la clave MCP de U); el origen de S-19 lo pone
  `origenes.py` tras t7 (en la réplica, ADM en la sesión 2).
- **Pasada positiva** (t2 → t9 `CONFIRMAR=1`, 6 min 36 s; t5 → t9 repetidas con la versión final de las tandas):

| Tanda | Resultado | Notas |
|---|---|---|
| t2 | OK | árboles 670 `826d72db…` (R17) y 707 `1a78d629…` (HEAD), los de F3.2a; marcadores 0 y 160 |
| t0, t1 | OK | 65 carpetas en `addons_path`; core 17.0-20260908; openpyxl, reportlab y requests se importan |
| t3 (`.zip`) | OK, 36 s | 198 MB de BD, 10656 archivos de filestore; paridad 174 / 0 / 2 / 0; N-1 corregido en OK |
| t4 | OK, 1 min 44 s | -i sin ERROR; WARNING conocidos 2, 1 y 3; 7 crons re-neutralizados; 7 usuarios |
| t4 `USUARIOS=1` | OK | `== COMMIT`; 7 `seges_stg_` activos |
| t5 | OK | P-01 a P-08 en OK; P-01 muestra `crm_iap_mine` y `spreadsheet*` (S-13 y S-40) |
| t6 | OK, 14 s | 667 tablas con datos, 10684 archivos |
| t7 | OK, 1 min 32 s | registro en 75-77 s; WARNING 2, 2 y 1 (como el laboratorio); S-32 en OK; 0 crons |
| t8 `http` | OK | S-14 igual; S-19 una cabecera; S-20 404, un evento; S-21 404, 200, 404; S-10 redirección |
| t8 `log`, t9 | OK | t9: contacto, orígenes como en P-07, servicio «pruebas» parado y 0 `seges_stg_` activos |

- **Segunda pasada:** `t6 restaurar`, t5 y t7, en OK (las mismas S-32 y ACT).
- **Negativos** (`ensayo/negativos.sh`; cada uno, con FALLO y sin escribir nada salvo los dos del -u):

| Caso | Provocación | Esperado | Obtenido |
|---|---|---|---|
| `tanda_alterada` | una línea añadida a t5 en la copia | FALLO de huellas | FALLO; estado igual |
| `n1_cron`, `n1_cron_t7` | un cron reactivado | FALLO de N-1 en t5 y t7 | FALLO; estado igual |
| `n1_correo` | un servidor de correo real activo | FALLO de N-1 | FALLO; estado igual |
| `noupdate_t5`, `noupdate_t7` | `noupdate` verdadero en la regla del 28 | FALLO de P-03 | FALLO; estado igual |
| `p02` | un usuario de portal en una página | `#RES\|P-02\|FALLA` (INFO) | así; estado igual |
| `p05` | un servidor MCP activo con URL que redirige | FALLO de P-05 | FALLO; estado igual |
| `orden_t5_head` | el HEAD montado antes de t5 | FALLO «montado = R17» | FALLO; estado igual |
| `huella_head` | un byte añadido al `.tar.gz` del HEAD | FALLO de la entrega | FALLO; estado igual |
| `sin_copia` | sin `copia_ok` | FALLO en t7 | FALLO; estado igual |
| `t1_repetida`, `t3_bd_existe`, `t4_repetida` | repetir t1, t3 y t4 | FALLO sin escribir | FALLO; estado igual |
| `third_party_opt` | `/opt/odoo-src/17.0/third_party` en los addons | FALLO de la 269 | FALLO con los 3 `pns_*` |
| `s14` | `write_date` de `iap_account` cambiado | FALLO de S-14 | FALLO; estado igual |
| `analizador` | WARNING nuevo de `pns_*`, ERROR, Traceback, sin «Modules loaded.» | 1 fallo cada uno | 1 cada uno |
| `vista_custom` | vista personalizada rota sobre una de `pns_ai_chatboo` | FALLO tras el -u, web parado | así |
| `u_error` | un trigger hace fallar el -u en la regla del 28 | FALLO, `#F3`, web parado | así; `t6 restaurar` |

- **Otras rutas de t3:** BD de demostración pequeña (`base` y `contacts`, 37 MB, para ir más rápido) y `.dump` con su
  filestore (la copia de t6): las dos en OK, con N-1. Con un `.dump` la paridad no tiene la lista de módulos (no hay
  `manifest.json`): solo comprueba los `pns_*`.
- **Correcciones que dejó el ensayo en las tandas:** `--logfile=` en lugar de `--logfile=False` (decisión 266); los
  crons que crea el -i (N-1); «invalid custom view» como FALLO (sección 4); la paridad de librerías con el criterio de
  Odoo (`pyncclient` se importa como `nextcloud_client`); los WARNING de los `pns_*` por el mensaje, no por la línea
  (el nombre de la BD del ensayo lleva «pns»); la 269 por el nombre del módulo (la ruta de la réplica lleva
  `/pns_ai_17/`); S-20 cuenta el evento por su línea `data:` (la respuesta no lleva `event:`).
- **No se valida en local:** el camino del VPS (`STG_DESTINO=vps`, `ssh` y `scp`, `sudo install`, `/opt/odoo*`); las S
  con proveedor real y las de interfaz; el cliente MCP de escritorio y el cliente SSE real; la página local de S-19 en
  Chrome; `consola.js` en Chrome.
- **Disco y tiempo:** ensayo, ~1,1 GB (volúmenes 0,9 GB de BD y 0,1 GB de filestore; carpeta 0,1 GB); réplica,
  ~0,5 GB. Pasada positiva, 6 min 36 s; segunda pasada y negativos, ~15 min.
