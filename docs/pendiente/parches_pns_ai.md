# Parches de Seges en los módulos pns_ai (Odoo 17)

- **Rama:** `17.0-pns-ai` (fase 2 de `docs/pendiente/plan_pns_ai_17.md`; tandas y registro de cada una en
  `docs/pendiente/fase2_pns_ai_17_3996.md`). A `17.0` llega al final de la fase 3, con PR y merge commit
  (decisión 114).
- **Base del fabricante (R17):** `pns_base` 17.0.1.2.92, `pns_ai_mcp` 17.0.3.1.996 y `pns_ai_chatboo`
  17.0.2.1.597. No se tocan `version`, `depends`, `external_dependencies` ni `i18n`, y no se añade `migrations/`
  (decisión 115).
- **Registro corto (decisión 119):** número, id, tanda, estado y commit. El detalle de cada parche (problema,
  cambio, test y neutralización) está en `14.0:docs/pendiente/parches_pns_ai.md`, con el mismo número; lo propio
  de la 17 (adaptación, citas y resultados), en el registro de su tanda.
- **Creado:** 24/11/2026, en la tanda T0.

## Marcadores

Junto a cada cambio, como en la 14:

```
# Seges: parche N (<id>, <tipo>). Ver docs/pendiente/parches_pns_ai.md
```

`<id>` es el PNS o el id de la 14 (`M1`, `F1`…); `<tipo>`, `seguridad`, `robustez`, `compatibilidad`,
`funcional` o `datos`; en JS, `// …`, y en XML, `<!-- … -->`. Las correcciones de la fase 1 llevan su número
desde el 40 y su F1-n como id (decisión 120). `F1` (27 y 29) es el hallazgo F1 de la revisión E3′ de la 14;
`F1-n`, desde el 40, son los de `fase1_pns_ai_17_3996.md`, sección 5 (decisión 148): en `grep`, `(F1,` y `(F1-`
no se confunden. Los tests de Seges van en `tests/test_seges_*.py`, con el bloque de Seges al final de
`tests/__init__.py`. Listado:

```sh
grep -rn "Seges: parche" pns_base pns_ai_mcp pns_ai_chatboo
```

## Índice

Los parches 1 a 6 eran de la base 3.1.782 de la 14 y se retiraron en el cambio a 3.1.879 (los cubre el
fabricante). De los demás:

| N.º | id | Tanda | Estado | Commit |
|---|---|---|---|---|
| 7 | PNS-90 | T0 (test) | Retirado en 3.1.879 (cubierto por el fabricante); no regresión | — |
| 8 | PNS-91 | T0 (test) | Retirado en 3.1.879 (cubierto por el fabricante); no regresión | — |
| 9 | PNS-85 | T0 (test) | Retirado en 3.1.879 (cubierto por el fabricante); no regresión | — |
| 10 | PNS-83 | T0 (test) | Retirado en 3.1.973 (cubierto por el fabricante); no regresión | — |
| 11 | PNS-82 | T5a | Validado en el laboratorio | `30e75f7` |
| 12 | PNS-01, PNS-02 | T1 | Validado en el laboratorio (con `test_system_action.py`, decisión 140) | `f70c3c0` |
| 13 | M10 | T0 (test) | Retirado en 3.1.973 (cubierto por el fabricante); no regresión | — |
| 14 | M13 | T0 (test) | Retirado en 3.1.973 (cubierto por el fabricante); no regresión | — |
| 15 | PNS-07 | T4 | Validado en el laboratorio | `e5b6600` |
| 16 | PNS-54 | T1 | Validado en el laboratorio | `f70c3c0` |
| 17 | PNS-37 | T1 | Validado en el laboratorio | `f70c3c0` |
| 18 | PNS-19 | T3 | Validado en el laboratorio | `3af8b5b` |
| 19 | PNS-17 | T1 | Validado en el laboratorio | `f70c3c0` |
| 20 | PNS-70 | T6 | Validado en el laboratorio | `381fac2` |
| 21 | PNS-20 | T2 | Validado en el laboratorio | `b391159` |
| 22 | PNS-100 | T4 | Validado en el laboratorio | `e5b6600` |
| 23 | PNS-101 | T0 (test) | Retirado en 3.1.973 (cubierto por el fabricante); no regresión | — |
| 24 | PNS-102 | T3 | Validado en el laboratorio | `3af8b5b` |
| 25 | M1 | T5a | Validado en el laboratorio | `30e75f7` |
| 26 | M2 | T5a | Validado en el laboratorio | `30e75f7` |
| 27 | F1 | T5b | Validado en el laboratorio | `3f65651` |
| 28 | D1 | T5a | Validado en el laboratorio | `30e75f7` |
| 29 | F1 (P-8e a) | T5b | Validado en el laboratorio | `3f65651` |
| 30 | M11 | T0 (test) | Retirado en 3.1.973 (cubierto por el fabricante); no regresión | — |
| 31 | M12 | T0 (test) | Retirado en 3.1.973 (cubierto por el fabricante); no regresión | — |
| 32 | PNS-97 | T1 | Validado en el laboratorio | `f70c3c0` |
| 33 | PNS-29 | T1 | Validado en el laboratorio | `f70c3c0` |
| 34 | PNS-96 | T5b | Validado en el laboratorio | `3f65651` |
| 35 | PNS-109 (NUEVO-2) | — | No aplica: migración atada a 14.0.3.1.973 | — |
| 36 | PNS-103 | T2 | Validado en el laboratorio | `b391159` |
| 37 | PNS-104 | — | No aplica: cada cursor tiene su `Transaction` en la 17 | — |
| 38 | PNS-105 | — | No aplica: la misma causa que el 37 | — |
| 39 | PNS-107 | T4 | Validado en el laboratorio | `e5b6600` |
| 41 | E3 | T4 | Validado en el laboratorio (nuevo en la 17: alias sin llamada en modelos; decisión 173) | `e5b6600` |

- **Estados:** Pendiente → Aplicado → Validado en el laboratorio → Validado en staging. Además, «Retirado» (lo
  cubre el fabricante) y «No aplica» (clasificación, secciones 5 y 6, y su sección 11, punto 5).
- **Commit:** el `[FIX]` de la tanda (el `[ADD]` de los tests y el `[DOC]` del registro, en el registro de la
  tanda). En los retirados, «—»: sus tests de no regresión van en el `[ADD]` de T0.
- **«T0 (test)»:** el test de la 14 se conserva como no regresión de la corrección del fabricante (decisión 116).

## Tests sin parche (T0)

| Test | Módulo | Archivo | Qué cubre |
|---|---|---|---|
| E0′ | `pns_ai_chatboo` | `test_seges_chatboo_smoke.py` | esqueleto de los tests de Chatboo |
| Anexo de PNS-26 | `pns_ai_mcp` | `test_seges_verify_execute_40001.py` | `verification/execute`; 2 casos con `skip` |
| Decisión 185 (T7, `18d16a6`) | `pns_ai_mcp` | `test_seges_sandbox_credentials.py` | 2 credenciales en la caja A |

## Correcciones de la fase 1 (desde el 40)

Reciben número al portarse, uno por corrección y en el orden de las tandas, con su F1-n como id (decisión 120).
El 41 es E3 (T4, en el índice): las correcciones se numeran desde el 42 (decisión 173). El 43 y el 44 no tienen
F1-n: sus ids son «SSE» y «session_file» (decisión 208). El 46 tampoco tiene F1-n: su id es «str(e)» (decisiones 74
y 221). T10 se parte en T10a y T10b (decisión 229), con la numeración por el orden de las tandas (decisión 230).
El 48 apunta al commit que contiene su código, el `[ADD]` de T10a (decisión 239). El 51 es el resto de la 236 y su
id es «ack_record_card» (decisión 243): F1-10 no lleva parche (decisión 240). No quedan pendientes: la fase 2 está
cerrada (30/11/2026).

- **Caso 24 (T3, sin número):** la parte de `_has_field_access` y `_check_field_access` (ganchos «Odoo 17+» del
  guardián, que no existen en la 17) la cierra el parche 18. La caja A con uid 1 (en `su`, sin guardián) queda
  como resto conocido, sin código ni test (decisiones 162 y 168); en la 14 pasa lo mismo. Detalle en
  `docs/pendiente/fase2_pns_ai_17_3996.md`, sección 8.

| N.º | id | Tanda | Estado | Commit |
|---|---|---|---|---|
| 40 | F1-2 | T1 | Validado en el laboratorio | `f70c3c0` |
| 42 | F1-6 | T7 | Validado en el laboratorio | `e4ef82a` |
| 43 | SSE | T7 | Validado en el laboratorio | `e4ef82a` |
| 44 | session_file | T7 | Validado en el laboratorio | `e4ef82a` |
| 45 | F1-7 | T8 | Validado en el laboratorio | `63a6882` |
| 46 | str(e) | T8 | Validado en el laboratorio | `63a6882` |
| 47 | F1-8 | T9 | Validado en el laboratorio | `d7769a9` |
| 48 | F1-11 | T10a | Validado en el laboratorio | `1d4956c` |
| 49 | F1-12 | T10a | Validado en el laboratorio | `5c1ec57` |
| 50 | F1-9 | T10b | Validado en el laboratorio | `80c46e8` |
| 51 | ack_record_card | T10b | Validado en el laboratorio | `80c46e8` |

- F1-10: aceptado sin parche (decisión 240); el resto, en `docs/pendiente/restos_pns_ai_17.md`.
