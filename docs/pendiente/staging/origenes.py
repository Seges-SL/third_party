# Copyright (C) 2026 Seges
# License AGPL-3.0 or later (https://www.gnu.org/licenses/agpl-3.0)
"""Deja ``pns_ai_mcp.mcp_allowed_origins`` como estaba antes de S-19 (t9_cierre.sh).

Se pasa por la entrada estándar a ``odoo shell``. El valor de antes llega en
``STG_ORIGENES_ANTES`` (el de P-07; vacío = sin parámetro). Sin
``SEGES_STG_CONFIRMAR=1`` enseña el cambio y hace ``rollback``.
"""

import os

CLAVE = "pns_ai_mcp.mcp_allowed_origins"


def main():
    icp = env["ir.config_parameter"].sudo()  # noqa: F821 (lo da odoo shell)
    antes = os.environ.get("STG_ORIGENES_ANTES", "").strip()
    ahora = icp.get_param(CLAVE, "") or ""
    print("ORIGENES|ahora|" + ahora)
    print("ORIGENES|antes|" + antes)
    icp.set_param(CLAVE, antes or False)
    print("ORIGENES|final|" + (icp.get_param(CLAVE, "") or ""))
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
