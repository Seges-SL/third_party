# Copyright (C) 2026 Seges
# License AGPL-3.0 or later (https://www.gnu.org/licenses/agpl-3.0)
"""Usuarios de prueba del staging de pns_ai en la 17 (fase 3, decisiones 255 y 259).

Uso: se pasa por la entrada estándar a ``odoo-bin shell`` (Odoo 17). En el
staging lo lanza ``t4_r17.sh`` (crear) y ``t9_cierre.sh`` (archivar), en un
contenedor desechable del proyecto (``docker compose run --rm -T``, no
``exec``; decisión 266)::

    read -rs SEGES_STG_PASSWORD; export SEGES_STG_PASSWORD
    docker compose -p stg_pns_ai_17 --project-directory <carpeta> \\
        run --rm -T -e SEGES_STG_PASSWORD -e SEGES_STG_MODO \\
        -e SEGES_STG_COMPANIA_B -e SEGES_STG_CONFIRMAR web \\
        odoo shell -d <BD> --logfile= < crear_usuarios_stg.py

Sin Docker: ``odoo-bin shell -c <odoo.conf> -d <BD> < crear_usuarios_stg.py``
con las mismas variables exportadas. ``read -rs`` pide la contraseña sin eco
para que no quede en el historial del shell.

Variables de entorno:

- ``SEGES_STG_MODO``: ``crear`` (por defecto) o ``archivar``.
- ``SEGES_STG_CONFIRMAR=1``: guarda los cambios (``commit``). Sin ella, el
  script hace todo, enseña qué haría y al final deshace (``rollback``).
- ``SEGES_STG_PASSWORD``: obligatoria en ``crear``, sin valor por defecto. Es
  la contraseña de los usuarios nuevos; no se imprime nunca. A un usuario que
  ya existe no se le cambia: escribir ``password`` en un usuario envía el
  aviso «Security Update: Password Changed» (``mail/models/res_users.py``,
  ``write``) y ninguna clave de contexto lo evita.
- Usuario que ya existe (modo ``crear`` repetido): solo se le **añaden** los
  grupos y las compañías que le falten (``Command.link``); no se reescriben
  la contraseña, el ``login``, el correo ni los demás campos, así que no sale
  ningún aviso «Security Update» (solo los envían ``login``, ``password`` y un
  ``email`` distinto, ``mail/models/res_users.py``, ``write``). La salida dice
  qué grupos añade y muestra los efectivos.
- ``SEGES_STG_COMPANIA_B=1``: crea también la compañía B
  (``seges_stg_compania_b``), un contacto en ella (``seges_stg_contacto_b``) y
  el usuario UA (solo en la compañía A). Solo si el cliente lo acepta
  (decisión 259). La compañía A es ``base.main_company``.

Modo ``archivar``: archiva los usuarios ``seges_stg_%`` activos y después las
compañías y los contactos ``seges_stg_%``. No borra nada.

Grupos (xmlid comprobados en el código):

- ``base.group_user`` (Internal User), ``base.group_erp_manager`` (Access
  Rights, «Permisos de acceso»), ``base.group_system`` (Settings, «Ajustes»;
  implica ``group_erp_manager``) y ``base.group_portal``: core 17,
  ``odoo/addons/base/security/base_groups.xml:10``, ``:19``, ``:25`` y ``:67``
  (contenedor del laboratorio, Odoo 17.0-20260908);
- ``base.group_partner_manager`` (Contact Creation, «Creación de contactos»;
  decisión 277): sin él, el usuario interno solo lee contactos
  (``base/security/ir.model.access.csv``, filas ``group_user`` y
  ``group_partner_manager``; ``base_groups.xml:54`` en la referencia
  ``/opt/odoo-src/17.0``). Lo llevan ADM, U, U2 y UA;
- ``pns_ai_mcp.group_ai_writer``, ``pns_ai_mcp.group_ai_conversational`` y
  ``pns_ai_mcp.group_ai_admin`` (implica writer, external url, external api y
  conversational): ``pns_ai_mcp/security/security_groups.xml:16``, ``:39`` y
  ``:46``.

Chatboo pide además una clave MCP generada (``utils/chatboo_access.py``): el
script no la crea; la genera ADM con el asistente de claves (S-15).

Sin correo: contexto con ``no_reset_password`` (sin invitación de
``auth_signup``, ``auth_signup/models/res_users.py``, ``create``),
``mail_create_nolog``, ``mail_create_nosubscribe``, ``mail_notrack`` y
``tracking_disable`` (sin mensajes en el chatter, tampoco el de acceso al
portal); ``notification_type`` = ``inbox`` en los internos (el portal no lo
admite: restricción ``res_users_notification_type``); correos
``@example.invalid``.

Lo que el ``rollback`` no deshace: las secuencias de PostgreSQL avanzan, y
el avatar SVG que Odoo genera para cada usuario interno
(``base/models/res_users.py``, ``create``) queda en el filestore sin
referencias, apuntado en ``checklist/`` para la recogida de huérfanos del
autovacuum (``ir.attachment._gc_file_store``). La compañía B se crea con
``logo`` vacío para no escribir también el logo por defecto.
"""

import os

from odoo import Command

PREFIJO = "seges_stg_"
DOMINIO = "example.invalid"
COMPANIA_B = PREFIJO + "compania_b"
CONTACTO_B = PREFIJO + "contacto_b"
# patrón de =like: los _ del prefijo, literales
PATRON = PREFIJO.replace("_", "\\_") + "%"

G_USER = "base.group_user"
G_ACCESS = "base.group_erp_manager"
G_SYSTEM = "base.group_system"
G_PORTAL = "base.group_portal"
G_PARTNER = "base.group_partner_manager"
G_WRITER = "pns_ai_mcp.group_ai_writer"
G_CONV = "pns_ai_mcp.group_ai_conversational"
G_ADMIN = "pns_ai_mcp.group_ai_admin"

# (rol, login, grupos, solo con la compañía B)
USUARIOS = [
    ("ADM", PREFIJO + "adm", [G_USER, G_SYSTEM, G_ADMIN, G_PARTNER], False),
    ("AIA", PREFIJO + "aia", [G_USER, G_ADMIN], False),
    ("AIA2", PREFIJO + "aia2", [G_USER, G_ACCESS, G_ADMIN], False),
    ("U", PREFIJO + "u", [G_USER, G_CONV, G_WRITER, G_PARTNER], False),
    ("U2", PREFIJO + "u2", [G_USER, G_CONV, G_WRITER, G_PARTNER], False),
    ("UA", PREFIJO + "ua", [G_USER, G_CONV, G_WRITER, G_PARTNER], True),
    ("NOAI", PREFIJO + "noai", [G_USER], False),
    ("PORT", PREFIJO + "port", [G_PORTAL], False),
]

# grupos efectivos que se enseñan (con los implícitos)
EFECTIVOS = [
    ("interno", G_USER),
    ("portal", G_PORTAL),
    ("ajustes", G_SYSTEM),
    ("permisos", G_ACCESS),
    ("ai_admin", G_ADMIN),
    ("writer", G_WRITER),
    ("conv", G_CONV),
    ("contactos", G_PARTNER),
]

CTX = {
    "no_reset_password": True,
    "mail_create_nolog": True,
    "mail_create_nosubscribe": True,
    "mail_notrack": True,
    "tracking_disable": True,
    "active_test": False,
}
# al archivar, sin active_test: res.partner.write busca los usuarios activos
# del contacto (base/models/res_partner.py) y contaría los ya archivados
CTX_ARCHIVAR = {k: v for k, v in CTX.items() if k != "active_test"}


def _si(nombre):
    return os.environ.get(nombre, "").strip() == "1"


def _grupos(xmlids):
    grupos = env["res.groups"]  # noqa: F821 (lo da odoo-bin shell)
    for xmlid in xmlids:
        grupo = env.ref(xmlid, raise_if_not_found=False)  # noqa: F821
        if not grupo:
            raise SystemExit(f"ERROR: no existe el grupo {xmlid}")
        grupos |= grupo
    return grupos


def _idioma():
    Lang = env["res.lang"].with_context(active_test=True)  # noqa: F821
    return "es_ES" if Lang.search_count([("code", "=", "es_ES")]) else False


def _compania_b(Company, Partner, compania_a):
    compania = Company.search([("name", "=", COMPANIA_B)], limit=1)
    accion = "reutilizar"
    if not compania:
        compania = Company.create({"name": COMPANIA_B, "logo": False})
        accion = "crear"
    elif not compania.active:
        compania.write({"active": True})
        accion = "reactivar"
    print(f"  compañía {COMPANIA_B}: {accion} (id {compania.id})")
    if compania == compania_a:
        raise SystemExit("ERROR: la compañía B coincide con la A")
    contacto = Partner.search([("name", "=", CONTACTO_B)], limit=1)
    accion = "reutilizar"
    vals = {"company_id": compania.id, "active": True}
    if not contacto:
        contacto = Partner.create(dict(vals, name=CONTACTO_B))
        accion = "crear"
    else:
        contacto.write(vals)
    print(f"  contacto {CONTACTO_B}: {accion} (id {contacto.id}, en B)")
    return compania


def _completar(usuario, grupos, companias):
    """Añade a un usuario existente los grupos y compañías que le falten.

    Solo ``Command.link``: no quita nada ni reescribe otros campos (contraseña,
    login, correo), así que no envía ningún aviso «Security Update».
    """
    faltan = grupos - usuario.groups_id
    faltan_c = companias - usuario.company_ids
    vals = {}
    if faltan:
        vals["groups_id"] = [Command.link(g.id) for g in faltan]
    if faltan_c:
        vals["company_ids"] = [Command.link(c.id) for c in faltan_c]
    if not usuario.active:
        vals["active"] = True
    if not vals:
        return "reutilizar, sin cambios (contraseña sin cambiar)"
    usuario.write(vals)
    xmlids = sorted(g.get_external_id().get(g.id, str(g.id)) for g in faltan)
    nombres = ", ".join(xmlids) or "ningún grupo"
    return "reutilizar, añade " + nombres + " (contraseña sin cambiar)"


def crear(con_b):
    clave = os.environ.get("SEGES_STG_PASSWORD", "")
    if not clave:
        raise SystemExit("ERROR: falta SEGES_STG_PASSWORD (sin valor por defecto)")
    Users = env["res.users"].with_context(**CTX)  # noqa: F821
    Company = env["res.company"].with_context(**CTX)  # noqa: F821
    Partner = env["res.partner"].with_context(**CTX)  # noqa: F821
    compania_a = env.ref("base.main_company")  # noqa: F821
    compania_b = _compania_b(Company, Partner, compania_a) if con_b else None
    idioma = _idioma()
    for rol, login, xmlids, solo_con_b in USUARIOS:
        if solo_con_b and not con_b:
            print(f"  {rol:5} {login}: omitido (sin SEGES_STG_COMPANIA_B=1)")
            continue
        grupos = _grupos(xmlids)
        companias = compania_a
        if compania_b and rol == "ADM":
            companias |= compania_b
        vals = {
            "name": f"{login} ({rol})",
            "email": f"{login}@{DOMINIO}",
            "groups_id": [Command.set(grupos.ids)],
            "company_id": compania_a.id,
            "company_ids": [Command.set(companias.ids)],
            "active": True,
        }
        if idioma:
            vals["lang"] = idioma
        if G_PORTAL not in xmlids:
            # el portal no admite inbox (res_users_notification_type)
            vals["notification_type"] = "inbox"
        usuario = Users.search([("login", "=", login)], limit=1)
        if usuario:
            accion = _completar(usuario, grupos, companias)
        else:
            usuario = Users.create(dict(vals, login=login, password=clave))
            accion = "crear"
        # A o B, nunca el nombre de la compañía (datos del cliente; decisión 278)
        letras = ", ".join("A" if c == compania_a else "B" for c in usuario.company_ids)
        print(f"  {rol:5} {login}: {accion} (id {usuario.id})")
        print(f"        grupos: {', '.join(xmlids)}")
        print(f"        compañías: {letras}; idioma: {usuario.lang}")
        tiene = [n for n, g in EFECTIVOS if usuario.has_group(g)]
        print(f"        efectivos: {', '.join(tiene)}")


def archivar():
    dominio = [("active", "=", True)]
    Users = env["res.users"].with_context(**CTX_ARCHIVAR)  # noqa: F821
    usuarios = Users.search(dominio + [("login", "=like", PATRON)])
    for usuario in usuarios:
        print(f"  usuario {usuario.login}: archivar (id {usuario.id})")
    usuarios.write({"active": False})
    for modelo in ("res.company", "res.partner"):
        Model = env[modelo].with_context(**CTX_ARCHIVAR)  # noqa: F821
        registros = Model.search(dominio + [("name", "=like", PATRON)])
        for registro in registros:
            print(f"  {modelo} {registro.name}: archivar (id {registro.id})")
        registros.write({"active": False})
    if not usuarios:
        print("  no hay usuarios seges_stg_ activos")


def main():
    modo = os.environ.get("SEGES_STG_MODO", "crear").strip() or "crear"
    confirmar = _si("SEGES_STG_CONFIRMAR")
    con_b = _si("SEGES_STG_COMPANIA_B")
    bd = env.cr.dbname  # noqa: F821
    print(f"== crear_usuarios_stg: BD {bd}, modo {modo}, compañía B {con_b}")
    print("   " + ("CONFIRMAR: se guardarán los cambios" if confirmar else
                    "PRUEBA: al final se deshace todo (rollback)"))
    if modo == "crear":
        crear(con_b)
    elif modo == "archivar":
        archivar()
    else:
        raise SystemExit(f"ERROR: modo desconocido: {modo}")
    env.flush_all()  # noqa: F821
    if confirmar:
        env.cr.commit()  # noqa: F821
        print("== COMMIT: cambios guardados")
    else:
        env.cr.rollback()  # noqa: F821
        print("== ROLLBACK: no se ha guardado nada")


try:
    main()
except BaseException:
    env.cr.rollback()  # noqa: F821
    print("== ROLLBACK por error: no se ha guardado nada")
    raise
