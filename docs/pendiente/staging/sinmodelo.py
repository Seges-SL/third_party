# Copyright (C) 2026 Seges
# License AGPL-3.0 or later (https://www.gnu.org/licenses/agpl-3.0)
"""S-05, S-06 y S-16 sin modelo (t8_despues.sh PARTE=sinmodelo), con ``rollback``.

Se pasa por la entrada estándar a ``odoo shell`` (``docker compose run --rm -T``).
Todo ocurre en una transacción que se deshace al final, pase lo que pase, y cada
paso va en su propio savepoint: una excepción no deja sin ejecutar los siguientes.

- S-05 (parche 32): AIA crea, cambia y borra una acción de confianza (se esperan
  tres ``AccessError`` y ningún efecto); ADM crea una como control.
- S-06 (parche 17): AIA revierte la fila 4 del diario, intenta revertir la fila de
  deshacer que sale (se espera ``UserError`` y ningún efecto) y vacía la papelera
  (0 en cuarentena).
- S-16 (P-22): ``export_data`` (la exportación nativa) de ``ai.api.key.wizard`` y de
  una fila ficticia de ``ai.key.pin.ask`` (creada una vez, en sudo) con ADM y AIA2,
  que exportan por ``is_admin()`` (``base.group_erp_manager``); AIA, sin
  ``is_admin()`` ni ``base.group_allow_export``, recibe ``UserError``.

Salida: líneas ``SM|caso|…`` con tipos de excepción, mensajes (solo informativos;
pueden salir traducidos), efectos, recuentos, ids y «vacío / no vacío». Un paso que
no llega a ejecutarse escribe «no ejecutado». Nunca valores de la copia ni claves.
"""

import re

from odoo.exceptions import AccessError, UserError

from odoo.addons.pns_ai_mcp.models import ai_change_journal as diario

USUARIOS = {"ADM": "seges_stg_adm", "AIA": "seges_stg_aia", "AIA2": "seges_stg_aia2"}
FILA = 4
SECRETOS = ("generated_key", "manual_key", "mcp_user_id/mcp_api_key_hash")
CONTROL = "mcp_user_id/login"
PIN_CAMPOS = ("pin", "supplied_key")
PIN_CONTROL = "login"
NO = "no ejecutado"


def sal(*partes):
    print("SM|" + "|".join(str(p).replace("|", "/").replace("\n", " ")[:160] for p in partes))


def exc(error):
    texto = (getattr(error, "args", None) or [str(error)])[0]
    lineas = str(texto or "").strip().splitlines()
    return type(error).__name__, lineas[0] if lineas else ""


def paso(funcion):
    """Ejecuta *funcion* en un savepoint. Devuelve (True, resultado) o (False, excepción)."""
    try:
        with env.cr.savepoint():  # noqa: F821 (lo da odoo shell)
            return True, funcion()
    except Exception as error:  # noqa: BLE001 (el llamante la informa)
        return False, error


def usuario(login):
    return env["res.users"].with_context(active_test=False).search(  # noqa: F821
        [("login", "=", login)], limit=1)


def s05(aia, adm):
    Ta = env["ai.trusted.action"].with_context(active_test=False)  # noqa: F821
    modelo = env["ir.model"]._get_id("res.partner")  # noqa: F821
    vals = {"code": "seges_stg_s05", "label": "seges_stg_s05", "danger": "low",
            "model_id": modelo, "preview_method": "seges_stg_s05_preview",
            "apply_method": "seges_stg_s05_apply"}
    sal("S-05", "filas", Ta.search_count([]))
    objetivo = Ta.search([], order="id", limit=1)
    if not objetivo:
        for nombre in ("crear", "cambiar", "borrar"):
            sal("S-05", "AIA", nombre, NO, "", "efecto", NO)
        return

    def huella():
        env.cr.execute(  # noqa: F821
            "SELECT count(*), (SELECT md5(t.label || t.write_date::text) FROM ai_trusted_action t"
            " WHERE t.id = %s) FROM ai_trusted_action", [objetivo.id])
        return env.cr.fetchone()  # noqa: F821

    pasos = (
        ("crear", lambda: Ta.with_user(aia).create(dict(vals))),
        ("cambiar", lambda: objetivo.with_user(aia).write({"label": objetivo.label})),
        ("borrar", lambda: objetivo.with_user(aia).unlink()),
    )
    for nombre, funcion in pasos:
        antes = huella()
        ok, r = paso(funcion)
        despues = huella()
        efecto = "ninguno" if despues == antes else "cambia"
        if ok:
            sal("S-05", "AIA", nombre, "sin error", "", "efecto", efecto)
        else:
            sal("S-05", "AIA", nombre, *exc(r), "efecto", efecto)
    ok, r = paso(lambda: Ta.with_user(adm).create(dict(vals, code="seges_stg_s05_adm")).id)
    sal("S-05", "ADM", "crear", *(("OK", r) if ok else exc(r)))


def s06(aia):
    J = env["ai.change.journal"].with_user(aia)  # noqa: F821
    fila = J.browse(FILA)
    if not fila.exists():
        sal("S-06", "fila", FILA, "no existe")
        return
    sal("S-06", "fila", FILA, "op", fila.op, "modelo", fila.model_name, "estado", fila.state)
    sal("S-06", "fila", FILA, "revertible", "si" if fila._check_can_revert() else "no")
    antes = diario.write_vals_from_before(diario.loads_payload(fila.sudo().before_json))
    ok, r = paso(fila.action_revert)
    sal("S-06", "revertir", *(("OK", "") if ok else exc(r)))
    if not ok:
        for linea in ("estado tras revertir", "fila de deshacer", "revertir la de deshacer"):
            sal("S-06", linea, NO)
    else:
        fila.invalidate_recordset()
        sal("S-06", "fila", FILA, "estado tras revertir", fila.state)
        for rec_id, vals in antes.items():
            rec = env[fila.model_name].sudo().browse(rec_id)  # noqa: F821
            for campo, valor in vals.items():
                igual = str(rec[campo] or "") == str(valor or "")
                sal("S-06", "registro", rec_id, campo,
                    "igual al antes" if igual else "distinto del antes")
        nueva = J.search([("reverts_id", "=", FILA)])
        sal("S-06", "fila de deshacer", ",".join(str(i) for i in nueva.ids) or "ninguna",
            "reversible", "si" if any(nueva.mapped("reversible")) else "no")
        if not nueva:
            sal("S-06", "revertir la de deshacer", NO)
        else:
            def huella():
                env.cr.execute(  # noqa: F821
                    "SELECT count(*), (SELECT state FROM ai_change_journal WHERE id = %s),"
                    " (SELECT md5(state || reversible::text || write_date::text)"
                    " FROM ai_change_journal WHERE id = %s) FROM ai_change_journal",
                    [FILA, nueva[0].id])
                return env.cr.fetchone()  # noqa: F821
            n0, _estado0, h0 = huella()
            ok2, r2 = paso(nueva[:1].action_revert)
            n1, estado1, h1 = huella()
            sal("S-06", "revertir la de deshacer", *(("sin error", "") if ok2 else exc(r2)))
            sal("S-06", "tras el 2.º intento", "fila 4", estado1,
                "fila de deshacer", "sin cambios" if h1 == h0 else "cambia",
                "filas nuevas", n1 - n0)
    sal("S-06", "papelera", "en cuarentena", len(J._quarantined()))
    ok, r = paso(J.action_empty_trash)
    if ok:
        n = re.findall(r"\d+", str(((r or {}).get("params") or {}).get("message") or ""))
        sal("S-06", "papelera", "borradas", n[0] if n else "sin dato")
    else:
        sal("S-06", "papelera", "borradas", NO, *exc(r))


def acceso(etiqueta, u):
    env_u = u.with_user(u).env
    admin = env_u.is_admin()
    permiso = u.has_group("base.group_allow_export")
    if admin:
        via = "is_admin (base.group_erp_manager)" if u.has_group("base.group_erp_manager") \
            else "is_admin (superusuario)"
    elif permiso:
        via = "base.group_allow_export"
    else:
        via = "ninguna"
    sal("S-16", "acceso", etiqueta, "is_admin", "si" if admin else "no",
        "group_allow_export", "si" if permiso else "no", "vía", via)


def s16(usuarios):
    cr = env.cr  # noqa: F821
    cr.execute(
        "SELECT count(*),"
        " count(*) FILTER (WHERE coalesce(w.generated_key, '') <> ''),"
        " count(*) FILTER (WHERE coalesce(w.manual_key, '') <> ''),"
        " count(*) FILTER (WHERE coalesce(m.mcp_api_key_hash, '') <> ''),"
        " count(*) FILTER (WHERE coalesce(u.login, '') <> '')"
        " FROM ai_api_key_wizard w"
        " LEFT JOIN ai_mcp_user m ON m.id = w.mcp_user_id"
        " LEFT JOIN res_users u ON u.id = m.user_id")
    filas, *llenas = cr.fetchone()
    sal("S-16", "bd", "ai.api.key.wizard", "filas", filas)
    for campo, n in zip(SECRETOS + (CONTROL,), llenas):
        sal("S-16", "bd", "ai.api.key.wizard", campo, "llenas", n)
    for etiqueta in ("ADM", "AIA2", "AIA"):
        acceso(etiqueta, usuarios[etiqueta])

    ok, ask = paso(lambda: env["ai.key.pin.ask"].sudo().create({  # noqa: F821
        "login": "seges_stg_s16", "email": "seges_stg_s16@example.invalid",
        "pin": "000000", "supplied_key": "seges_stg_s16_ficticia"}))
    sal("S-16", "ai.key.pin.ask", "fila ficticia", ask.id if ok else NO, *(() if ok else exc(ask)))
    # en la BD, dentro de la transacción y antes de exportar: pin y supplied_key llenos
    for campo in PIN_CAMPOS:
        if not ok:
            sal("S-16", "bd", "ai.key.pin.ask", campo, "llena", NO)
            continue
        env.flush_all()  # noqa: F821
        cr.execute("SELECT count(*) FROM ai_key_pin_ask WHERE id = %s"
                   " AND coalesce(" + campo + ", '') <> ''", [ask.id])
        sal("S-16", "bd", "ai.key.pin.ask", campo, "llena", cr.fetchone()[0])

    W = env["ai.api.key.wizard"]  # noqa: F821
    columnas = list(SECRETOS) + [CONTROL]
    for etiqueta in ("ADM", "AIA2"):
        u = usuarios[etiqueta]
        okw, datos = paso(lambda: W.with_user(u).search([]).export_data(columnas).get("datas") or [])
        if okw:
            sal("S-16", etiqueta, "ai.api.key.wizard", "filas exportadas", len(datos))
            for i, campo in enumerate(columnas):
                n = sum(1 for fila in datos if fila[i] not in ("", None, False))
                sal("S-16", etiqueta, "ai.api.key.wizard", campo, "llenas", n)
        else:
            sal("S-16", etiqueta, "ai.api.key.wizard", "export_data", *exc(datos))
            sal("S-16", etiqueta, "ai.api.key.wizard", "filas exportadas", NO)
            for campo in columnas:
                sal("S-16", etiqueta, "ai.api.key.wizard", campo, "llenas", NO)
        campos = list(PIN_CAMPOS) + [PIN_CONTROL]
        if not ok:
            for campo in campos:
                sal("S-16", etiqueta, "ai.key.pin.ask", campo, NO)
            continue
        okp, fila = paso(lambda: ask.with_user(u).export_data(campos).get("datas")[0])
        if not okp:
            sal("S-16", etiqueta, "ai.key.pin.ask", "export_data", *exc(fila))
            for campo in campos:
                sal("S-16", etiqueta, "ai.key.pin.ask", campo, NO)
            continue
        for campo, valor in zip(campos, fila):
            sal("S-16", etiqueta, "ai.key.pin.ask", campo,
                "vacío" if valor in ("", None, False) else "no vacío")

    aia = usuarios["AIA"]
    oka, r = paso(lambda: W.with_user(aia).search([]).export_data(columnas))
    sal("S-16", "AIA", "ai.api.key.wizard", "export_data", *(("sin error", "") if oka else exc(r)))


def main():
    usuarios = {k: usuario(v) for k, v in USUARIOS.items()}
    faltan = [k for k, u in usuarios.items() if not u]
    if faltan:
        sal("ERROR", "faltan usuarios", ",".join(faltan))
        return
    for caso, funcion in (("S-05", lambda: s05(usuarios["AIA"], usuarios["ADM"])),
                          ("S-06", lambda: s06(usuarios["AIA"])),
                          ("S-16", lambda: s16(usuarios))):
        ok, r = paso(funcion)
        if not ok:
            sal("ERROR", caso, *exc(r))


try:
    main()
finally:
    env.cr.rollback()  # noqa: F821
    print("== ROLLBACK")
