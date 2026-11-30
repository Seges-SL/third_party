# SPDX-License-Identifier: Apache-2.0
# Copyright (C) 2026 Seges
# Seges: parche 51 (ack_record_card, seguridad; tests de la fase 2, T10b).
# Ver docs/pendiente/parches_pns_ai.md
"""Parche 51 (ack_record_card): la tarjeta de acuse, con los permisos del usuario.

Tras confirmar un plan, record_card (utils/ack_record_card.py) escribe la
tarjeta del registro que el plan acaba de crear o copiar. En un Many2one,
_value_text llamaba a placed_label (utils/record_label.py), que lee en sudo el
nombre y la dirección: la tarjeta nombraba un destino que el usuario no puede
leer (en la 17, escribir un Many2one no exige leer el destino; decisión 236).
Con el parche, placed_label solo se llama para un destino legible
(env(su=False)); los demás salen como #id, como en la tarjeta del plan (49,
decisión 233), y la tarjeta sigue saliendo.

Los dos env reales: _resolve_confirm pasa un env del usuario sin sudo
(models/safe_operation.py, env1) y _resolve_execute pasa self.env, el del
registro buscado en sudo por la ruta (controllers/verification_ui.py,
_get_owned_verification), con el uid del usuario.

El sujeto es una cuenta bancaria (res.partner.bank, legible para un usuario
interno) y su titular, un partner que una regla global, creada en el cursor
del test, oculta a todos salvo en sudo. Sin red ni proveedor.

Cada fallo empieza por una etiqueta:
- [HYPOTHESIS]: falló la comprobación del parche;
- [CHECK]: dejó de cumplirse lo que ya se cumplía;
- [SETUP]: falló una precondición; no dice nada del parche.
"""

from odoo import Command
from odoo.exceptions import AccessError
from odoo.tests import TransactionCase, tagged
from odoo.tests.common import new_test_user

from ..utils.ack_record_card import record_card
from ..utils.record_label import placed_label

HIDDEN_NAME = 'seges_t10 ack hidden holder'
HIDDEN_STREET = 'seges_t10 ack hidden street 9'


@tagged('post_install', '-at_install', 'pns_ai_mcp', 'seges_t10')
class TestSegesAckRecordCard(TransactionCase):

    @classmethod
    def setUpClass(cls):
        super().setUpClass()
        main = cls.env.company
        cls.user_u = new_test_user(
            cls.env, login='seges_t10_ack_u', groups='base.group_user',
            company_id=main.id, company_ids=[Command.set([main.id])],
        )
        cls.holder = cls.env['res.partner'].create({
            'name': 'seges_t10 ack holder',
            'street': 'seges_t10 ack street 3',
        })
        cls.hidden_holder = cls.env['res.partner'].create({
            'name': HIDDEN_NAME,
            'street': HIDDEN_STREET,
        })
        cls.env['ir.rule'].create({
            'name': 'seges_t10 ack: hide one partner',
            'model_id': cls.env.ref('base.model_res_partner').id,
            'domain_force': f"[('name', '!=', {HIDDEN_NAME!r})]",
        })
        Bank = cls.env['res.partner.bank']
        cls.bank = Bank.create({
            'acc_number': 'SEGEST10ACK01', 'partner_id': cls.holder.id,
        })
        cls.hidden_bank = Bank.create({
            'acc_number': 'SEGEST10ACK02', 'partner_id': cls.hidden_holder.id,
        })
        # _resolve_confirm: the user's env; _resolve_execute: sudo, same uid.
        cls.env_u = cls.env(user=cls.user_u, su=False)
        cls.env_exec = cls.env(user=cls.user_u, su=True)

    def _setup_hidden(self):
        with self.assertRaises(
            AccessError, msg="[SETUP] user U reads the hidden holder",
        ):
            self.hidden_holder.with_user(self.user_u).read(['name'])
        seen = self.hidden_bank.with_user(self.user_u).read(['acc_number'])
        self.assertEqual(
            seen[0]['acc_number'], 'SEGEST10ACK02',
            "[SETUP] user U cannot read the bank account of the hidden holder",
        )

    def _card(self, env, bank):
        card = record_card(
            env, 'res.partner.bank', bank.id,
            values={'partner_id': bank.partner_id.id},
        )
        return card, '\n'.join(card or [])

    def _assert_hidden(self, env, path):
        self._setup_hidden()
        card, text = self._card(env, self.hidden_bank)
        self.assertTrue(
            card and f'#{self.hidden_holder.id}' in text
            and HIDDEN_NAME not in text and HIDDEN_STREET not in text,
            f"[HYPOTHESIS] {path}: the ack card names the holder the user cannot "
            f"read, or is gone: {card!r}",
        )

    def test_unreadable_holder_by_id_execute_env(self):
        self._assert_hidden(self.env_exec, "execute env (sudo, uid U)")

    def test_unreadable_holder_card_kept_confirm_env(self):
        self._assert_hidden(self.env_u, "confirm env (user U, no sudo)")

    def test_readable_holder_placed_label(self):
        label = placed_label(self.env, 'res.partner', self.holder.id)
        self.assertIn(
            'seges_t10 ack street 3', label,
            f"[SETUP] placed_label gives no address for the holder: {label!r}",
        )
        card, text = self._card(self.env_u, self.bank)
        self.assertTrue(
            card and label in text,
            f"[CHECK] a readable holder is not shown by placed_label {label!r}: "
            f"{card!r}",
        )
