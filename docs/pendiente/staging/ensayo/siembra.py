# Copyright (C) 2026 Seges
# License AGPL-3.0 or later (https://www.gnu.org/licenses/agpl-3.0)
"""Siembra del ensayo: sustituye a la sesión 1 del navegador (solo en ens_pns_ai_17).

Se pasa por la entrada estándar a ``odoo shell`` con R17 instalado y los
usuarios ``seges_stg_`` guardados. Sin proveedor: crea para U una sesión de
Chatboo, una página del lienzo «fondo azul» compartida con NOAI y un adjunto
de U sobre un registro que U no puede leer (``ir.config_parameter``, S-21);
y guarda el hash de la clave MCP de U que llega en ``SIEMBRA_CLAVE`` (no se
imprime). El origen de S-19 no se toca aquí: lo añade ADM en la sesión 2, tras
el -u (en el ensayo, ``origenes.py``). Hace ``commit`` e imprime
``SIEMBRA|att|<id>``.
"""

import base64
import os

from odoo import Command


def usuario(login):
    Users = env["res.users"].sudo()  # noqa: F821 (lo da odoo shell)
    return Users.search([("login", "=", login)], limit=1)


def main():
    u = usuario("seges_stg_u")
    noai = usuario("seges_stg_noai")
    if not (u and noai):
        raise SystemExit("ERROR: faltan seges_stg_u o seges_stg_noai")
    sesion = env["chatboo.session"].sudo().create(  # noqa: F821
        {"name": "seges_stg_sesion_antigua", "user_id": u.id, "messages": "[]"}
    )
    pagina = (
        env["chatboo.canvas.page"]  # noqa: F821
        .with_user(u)
        .sudo()
        .create(
            {
                "name": "seges_stg_fondo_azul",
                "design": '<div style="background:#0000ff">seges_stg</div>',
                "user_ids": [Command.set(noai.ids)],
            }
        )
    )
    icp = env["ir.config_parameter"].sudo()  # noqa: F821
    registro = icp.search([("key", "=", "web.base.url")], limit=1)
    adjunto = (
        env["ir.attachment"]  # noqa: F821
        .with_user(u)
        .sudo()
        .create(
            {
                "name": "seges_stg_s21.txt",
                "datas": base64.b64encode(b"seges_stg"),
                "res_model": "ir.config_parameter",
                "res_id": registro.id,
                "mimetype": "text/plain",
            }
        )
    )
    McpUser = env["ai.mcp.user"].sudo()  # noqa: F821
    McpUser.ensure_all_users_have_record()
    McpUser.search([("user_id", "=", u.id)], limit=1)._store_api_key_hash(
        os.environ["SIEMBRA_CLAVE"]
    )
    env.cr.commit()  # noqa: F821
    print("SIEMBRA|sesion|" + str(sesion.id))
    print("SIEMBRA|pagina|" + str(pagina.id) + "|propietario|" + pagina.owner_id.login)
    print("SIEMBRA|att|" + str(adjunto.id) + "|creador|" + adjunto.create_uid.login)
    print("== COMMIT")


main()
