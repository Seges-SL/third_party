# Copyright (C) 2026 Seges
# License AGPL-3.0 or later (https://www.gnu.org/licenses/agpl-3.0)
"""Paridad de la instancia con una copia: código y librerías (t3_bd.sh, solo lectura).

Se lanza con ``python3 -`` dentro del contenedor web del proyecto (``dc run --rm
--no-deps -T --entrypoint python3 web - < paridad.py``). Lee ``addons_path`` de
``/etc/odoo/odoo.conf`` (más los addons del core) y la lista de módulos de la
variable ``STG_MODULOS_COPIA`` (separados por comas). No importa Odoo.

Imprime una línea por hallazgo y un resumen:

- ``FALTA|<módulo>``: instalado en la copia y sin código en el addons_path;
- ``DUP|<módulo>|<ruta que gana>|<otras>``: en varias rutas (gana la primera);
- ``LIB|<módulo>|<librería>|<error>``: dependencia Python que no está, con el mismo
  criterio que Odoo 17 (``check_python_external_dependency``,
  ``odoo/modules/module.py:494``): la distribución de PyPI y, si no, el import;
- ``RESUMEN|<módulos>|<faltan>|<duplicados>|<librerías que fallan>``.
"""

import ast
import configparser
import importlib
import importlib.metadata
import os

CONF = "/etc/odoo/odoo.conf"
CORE = "/usr/lib/python3/dist-packages/odoo/addons"


def rutas():
    conf = configparser.ConfigParser()
    conf.read(CONF)
    lista = [r.strip() for r in conf["options"]["addons_path"].split(",") if r.strip()]
    return lista + [CORE]


def falta_libreria(lib):
    """Vacío si Odoo 17 la daría por instalada; si no, el error."""
    try:
        importlib.metadata.distribution(lib)
        return ""
    except importlib.metadata.PackageNotFoundError:
        pass
    try:
        importlib.import_module(lib)
        return ""
    except Exception as error:  # noqa: BLE001 (cualquier fallo cuenta)
        return type(error).__name__ + ": " + str(error)[:80]


def manifiesto(ruta):
    with open(os.path.join(ruta, "__manifest__.py"), encoding="utf-8") as archivo:
        return ast.literal_eval(archivo.read())


def main():
    modulos = [m for m in os.environ.get("STG_MODULOS_COPIA", "").split(",") if m]
    addons = rutas()
    faltan = dups = libs = 0
    vistas = {}
    for modulo in sorted(set(modulos)):
        donde = [
            os.path.join(r, modulo)
            for r in addons
            if os.path.isfile(os.path.join(r, modulo, "__manifest__.py"))
        ]
        if not donde:
            faltan += 1
            print("FALTA|" + modulo)
            continue
        if len(donde) > 1:
            dups += 1
            print("DUP|" + modulo + "|" + donde[0] + "|" + ",".join(donde[1:]))
        externas = manifiesto(donde[0]).get("external_dependencies", {})
        for lib in externas.get("python", []):
            if lib not in vistas:
                vistas[lib] = falta_libreria(lib)
            if vistas[lib]:
                libs += 1
                print("LIB|" + modulo + "|" + lib + "|" + vistas[lib])
    print(f"RESUMEN|{len(set(modulos))}|{faltan}|{dups}|{libs}")


main()
