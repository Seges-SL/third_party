# Copyright (C) 2026 Seges
# License AGPL-3.0 or later (https://www.gnu.org/licenses/agpl-3.0)
"""Datos hostiles y lo que se revoca a mano al cerrar el staging (t9_cierre.sh).

Se pasa por la entrada estándar a ``odoo shell``. Borra el contacto hostil de
S-36 (nombre exacto) y lista, sin tocarlos, los planes de los usuarios
``seges_stg_`` (el de S-26 se cancela en Autorizaciones) y las claves MCP
generadas de los ``seges_stg_`` (se revocan con el asistente de claves). Sin
``SEGES_STG_CONFIRMAR=1`` hace ``rollback``.
"""

import os

HOSTIL = "seges_stg_</script><script>alert(1)</script>"
PATRON = "seges\\_stg\\_%"


def main():
    Partner = env["res.partner"].sudo().with_context(active_test=False)  # noqa: F821
    hostiles = Partner.search([("name", "=", HOSTIL)])
    print("CIERRE|contacto_hostil|" + str(len(hostiles)))
    hostiles.unlink()
    usuarios = (
        env["res.users"]  # noqa: F821
        .sudo()
        .with_context(active_test=False)
        .search([("login", "=like", PATRON)])
    )
    planes = env["ai.safe.operation"].sudo().search(  # noqa: F821
        [("create_uid", "in", usuarios.ids)]
    )
    estados = {}
    for plan in planes:
        estado = str(plan["state"]) if "state" in plan._fields else "?"
        estados[estado] = estados.get(estado, 0) + 1
    resumen = ",".join(f"{k}={v}" for k, v in sorted(estados.items()))
    print("CIERRE|planes|" + str(len(planes)) + "|" + resumen)
    claves = env["ai.mcp.user"].sudo().search(  # noqa: F821
        [("user_id", "in", usuarios.ids), ("mcp_api_key_hash", "!=", False)]
    )
    for clave in claves:
        print("CIERRE|clave_mcp|" + clave.user_id.login)
    if os.environ.get("SEGES_STG_CONFIRMAR", "").strip() == "1":
        env.cr.commit()  # noqa: F821
        print("== COMMIT")
    else:
        env.cr.rollback()  # noqa: F821
        print("== ROLLBACK")


try:
    main()
except BaseException:
    env.cr.rollback()  # noqa: F821
    print("== ROLLBACK por error")
    raise
