# Copyright (C) 2026 Seges
# License AGPL-3.0 or later (https://www.gnu.org/licenses/agpl-3.0)
"""S-10 (parche 19): un servidor MCP que responde con una redirección (t8_despues.sh).

Se pasa por la entrada estándar a ``odoo shell`` (``docker compose run --rm -T``).
Crea en la transacción un servidor ``seges_stg_s10`` con la URL de
``STG_URL_301`` (el servicio «pruebas» del compose, que responde 301), lanza
``action_test_connection`` (lo que hace el botón «Test connection») y deshace
todo con ``rollback``. Imprime ``S10|redireccion|<mensaje>`` si el error es
«… answered with a redirect …», ``S10|otro|<mensaje>`` si es otro y
``S10|sin error`` si no falla.
"""

import os

from odoo.exceptions import UserError

TEXTO = "answered with a redirect"


def main():
    url = os.environ["STG_URL_301"]
    servidor = env["ai.api.server"].sudo().create(  # noqa: F821 (lo da odoo shell)
        {
            "name": "seges_stg_s10",
            "code": "seges_stg_s10",
            "api_type": "mcp",
            "server_type": "sse",
            "url": url,
        }
    )
    try:
        servidor.action_test_connection()
        print("S10|sin error")
    except UserError as error:
        texto = str(error).replace("\n", " ")[:200]
        print("S10|" + ("redireccion" if TEXTO in texto else "otro") + "|" + texto)


try:
    main()
finally:
    env.cr.rollback()  # noqa: F821
    print("== ROLLBACK")
