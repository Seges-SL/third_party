# SPDX-License-Identifier: Apache-2.0
# Copyright (C) 2026 Seges
# Seges: parche 49 (F1-12, seguridad; tests de la fase 2, T10a).
# Ver docs/pendiente/parches_pns_ai.md
"""Parche 49 (F1-12): la tarjeta del plan, con los permisos del usuario.

describe_safe_plan (controllers/safe_plan_describe.py) escribe la tarjeta de
confirmación. _names_for leía el display_name de los destinos con sudo y, en un
Many2one, placed_label (utils/record_label.py) leía en sudo el nombre y la
dirección: la tarjeta nombraba registros que el usuario no puede leer. Con el
parche, un registro que el usuario no puede leer, o que no existe, sale como
#id; placed_label solo se llama para un registro legible. La tarjeta se
describe con el env del usuario del plan (su=False). describe_safe_plan
devuelve una lista de líneas: los casos las unen antes de buscar en ellas.

Sin red ni proveedor: un usuario, una compañía, un parámetro y partners creados
aquí; describe_safe_plan solo lee.

Cada fallo empieza por una etiqueta:
- [HYPOTHESIS]: falló la comprobación del parche;
- [CHECK]: dejó de cumplirse lo que ya se cumplía;
- [SETUP]: falló una precondición; no dice nada del parche.
"""

from odoo import Command
from odoo.exceptions import AccessError
from odoo.tests import TransactionCase, tagged
from odoo.tests.common import new_test_user

from ..controllers.safe_plan_describe import _names_for, describe_safe_plan

HIDDEN_NAME = 'seges_t10 describe hidden partner'
HIDDEN_STREET = 'seges_t10 hidden street 7'


@tagged('post_install', '-at_install', 'pns_ai_mcp', 'seges_t10')
class TestSegesSafePlanDescribe(TransactionCase):

    @classmethod
    def setUpClass(cls):
        super().setUpClass()
        main = cls.env.company
        cls.user_u = new_test_user(
            cls.env, login='seges_t10_describe_u', groups='base.group_user',
            company_id=main.id, company_ids=[Command.set([main.id])],
        )
        cls.partner = cls.env['res.partner'].create({
            'name': 'seges_t10 describe partner',
        })
        cls.other_company = cls.env['res.company'].sudo().create({
            'name': 'seges_t10 describe company B',
        })
        cls.hidden_partner = cls.env['res.partner'].sudo().create({
            'name': HIDDEN_NAME,
            'street': HIDDEN_STREET,
            'company_id': cls.other_company.id,
        })
        cls.param = cls.env['ir.config_parameter'].sudo().create({
            'key': 'seges_t10.describe.unreadable', 'value': 'x',
        })
        cls.env_u = cls.env(user=cls.user_u)

    def _setup_hidden(self):
        with self.assertRaises(
            AccessError, msg="[SETUP] user U reads the partner of company B",
        ):
            self.hidden_partner.with_user(self.user_u).read(['name'])

    def _missing_partner_id(self):
        self.env.cr.execute(
            "SELECT COALESCE(MAX(id), 0) + 100000 FROM res_partner",
        )
        return self.env.cr.fetchone()[0]

    def test_names_for_readable_shows_name(self):
        shown = _names_for(self.env_u, 'res.partner', [self.partner.id])
        self.assertEqual(
            shown, self.partner.display_name,
            f"[CHECK] a readable partner is not named by its display_name: {shown!r}",
        )

    def test_names_for_unreadable_shows_id(self):
        self._setup_hidden()
        missing = self._missing_partner_id()
        partners = _names_for(
            self.env_u, 'res.partner', [self.hidden_partner.id, missing],
        )
        params = _names_for(self.env_u, 'ir.config_parameter', [self.param.id])
        expected = (f'#{self.hidden_partner.id}, #{missing}', f'#{self.param.id}')
        self.assertEqual(
            (partners, params), expected,
            f"[HYPOTHESIS] the card names records the user cannot read or that "
            f"do not exist: {(partners, params)!r}, expected {expected!r}",
        )

    def test_targets_unreadable_by_id(self):
        self._setup_hidden()
        steps = [{
            'op': 'write', 'model': 'res.partner',
            'ids': [self.hidden_partner.id], 'values': {'comment': 'x'},
        }]
        desc = '\n'.join(describe_safe_plan(self.env_u, steps))
        self.assertTrue(
            HIDDEN_NAME not in desc and f'#{self.hidden_partner.id}' in desc,
            f"[HYPOTHESIS] the write target is named although the user cannot "
            f"read it: {desc!r}",
        )

    def test_many2one_unreadable_no_address(self):
        self._setup_hidden()
        steps = [{
            'op': 'write', 'model': 'res.partner',
            'ids': [self.partner.id],
            'values': {'parent_id': self.hidden_partner.id},
        }]
        desc = '\n'.join(describe_safe_plan(self.env_u, steps))
        self.assertTrue(
            HIDDEN_NAME not in desc and HIDDEN_STREET not in desc
            and f'#{self.hidden_partner.id}' in desc,
            f"[HYPOTHESIS] the Many2one value shows the name or the address of a "
            f"record the user cannot read: {desc!r}",
        )
