# SPDX-License-Identifier: Apache-2.0
# Copyright (C) 2026 Seges
# Seges: parche 48 (F1-11, seguridad y robustez; tests de la fase 2, T10a).
# Ver docs/pendiente/parches_pns_ai.md
"""Parche 48 (F1-11): las marcas de filas y los chips sin adjunto.

Marcas. /chatboo/stream llama a session.remember_marks(data.get('refs')) como
el usuario (controllers/chatboo.py, _own_session); el modelo y el id salen del
enlace a.o_ai_namelink de la fila, que viene del HTML de la respuesta y lo
puede escribir el modelo. clean_marks (pns_ai_mcp/utils/record_marks.py) solo
mira el tipo. Con el parche, remember_marks descarta las marcas a modelos que
no existen, a registros que no existen y a los que el usuario no puede leer
(ACL y reglas). test_t3_marks_checked_on_save es el de T3 del laboratorio
(seges_pruebas_3996/tests/test_marks_17.py, decisión 117).

Chips. _claim_turn_file_chips dejaba pasar sin mirar un chip sin adjunto, y su
URL llega al t-att-href de los chips sin filtro de esquema (X14). Con el
parche solo pasan '#', una URL vacía o una ruta de este servidor.

Sin red ni proveedor: un usuario, una compañía, un parámetro y partners creados
aquí, en la transacción del test.

Cada fallo empieza por una etiqueta:
- [HYPOTHESIS]: falló la comprobación del parche;
- [CHECK]: dejó de cumplirse lo que ya se cumplía;
- [SETUP]: falló una precondición; no dice nada del parche.
"""

from odoo import Command
from odoo.exceptions import AccessError
from odoo.tests import TransactionCase, tagged
from odoo.tests.common import new_test_user


@tagged('post_install', '-at_install', 'pns_ai_chatboo', 'seges_t10')
class TestSegesChatbooMarks(TransactionCase):

    @classmethod
    def setUpClass(cls):
        super().setUpClass()
        main = cls.env.company
        cls.user_u = new_test_user(
            cls.env, login='seges_t10_marks_u', groups='base.group_user',
            company_id=main.id, company_ids=[Command.set([main.id])],
        )
        cls.param = cls.env['ir.config_parameter'].sudo().create({
            'key': 'seges_t10.marks.unreadable', 'value': 'x',
        })
        cls.partner = cls.env['res.partner'].create({
            'name': 'seges_t10 marks partner',
        })
        cls.other_company = cls.env['res.company'].sudo().create({
            'name': 'seges_t10 marks company B',
        })
        cls.hidden_partner = cls.env['res.partner'].sudo().create({
            'name': 'seges_t10 marks hidden partner',
            'company_id': cls.other_company.id,
        })

    def _session(self):
        try:
            session = self.env['chatboo.session'].sudo().create({
                'name': 'seges_t10 marks session', 'user_id': self.user_u.id,
            })
        except Exception as exc:  # noqa: BLE001  # pylint: disable=broad-except
            self.fail(f"[SETUP] could not create a chatboo.session: {exc!r}")
        return session.with_user(self.user_u)

    def _kept(self, session, refs):
        session.remember_marks(refs)
        return [(m['model'], m['id']) for m in session.get_marks()]

    def test_t3_marks_checked_on_save(self):
        session = self._session()
        Param = self.env['ir.config_parameter'].with_user(self.user_u)
        with self.assertRaises(
            AccessError, msg="[SETUP] user U can read ir.config_parameter",
        ):
            Param.browse(self.param.id).read(['key'])
        self.partner.with_user(self.user_u).read(['name'])  # [SETUP] U reads it
        self.env.cr.execute(
            "SELECT COALESCE(MAX(id), 0) + 100000 FROM res_partner",
        )
        missing_id = self.env.cr.fetchone()[0]
        self.assertFalse(
            self.env['res.partner'].browse(missing_id).exists(),
            "[SETUP] the missing partner id exists",
        )

        refs = [
            {'model': 'ir.config_parameter', 'id': self.param.id, 'label': 't'},
            {'model': 'res.partner', 'id': missing_id, 'label': 't'},
            {'model': 'res.partner', 'id': self.partner.id, 'label': 't'},
        ]
        kept = self._kept(session, refs)
        self.assertEqual(
            kept, [('res.partner', self.partner.id)],
            f"[HYPOTHESIS] remember_marks kept marks the user cannot read or "
            f"that do not exist; kept {kept!r} (unreadable "
            f"ir.config_parameter#{self.param.id}, missing res.partner#{missing_id})",
        )

    def test_marks_none_keeps_marks(self):
        session = self._session()
        refs = [{'model': 'res.partner', 'id': self.partner.id, 'label': 't'}]
        first = self._kept(session, refs)
        self.assertEqual(
            first, [('res.partner', self.partner.id)],
            f"[CHECK] a readable partner mark was not kept: {first!r}",
        )
        session.remember_marks(None)
        again = [(m['model'], m['id']) for m in session.get_marks()]
        self.assertEqual(
            again, first,
            f"[CHECK] remember_marks(None) changed the marks: {again!r}",
        )

    def test_marks_unknown_model_dropped(self):
        session = self._session()
        refs = [
            {'model': 'seges.no.such.model', 'id': 1, 'label': 't'},
            {'model': 'res.partner', 'id': self.partner.id, 'label': 't'},
        ]
        kept = self._kept(session, refs)
        self.assertEqual(
            kept, [('res.partner', self.partner.id)],
            f"[HYPOTHESIS] a mark to a model that does not exist was kept: {kept!r}",
        )

    def test_marks_rule_hidden_record_dropped(self):
        session = self._session()
        hidden = self.hidden_partner.with_user(self.user_u)
        with self.assertRaises(
            AccessError, msg="[SETUP] user U reads the partner of company B",
        ):
            hidden.read(['name'])
        refs = [
            {'model': 'res.partner', 'id': self.hidden_partner.id, 'label': 't'},
            {'model': 'res.partner', 'id': self.partner.id, 'label': 't'},
        ]
        kept = self._kept(session, refs)
        self.assertEqual(
            kept, [('res.partner', self.partner.id)],
            f"[HYPOTHESIS] a mark to a partner hidden by the company rule was "
            f"kept: {kept!r} (hidden res.partner#{self.hidden_partner.id})",
        )

    def test_chip_pending_export_kept(self):
        session = self._session()
        chips = [
            {'name': 'seges_t10.pdf', 'url': '#', 'mimetype': 'application/pdf'},
            {'name': 'seges_t10.docx', 'pending': True, 'fulfill': 'docx'},
        ]
        kept = session._claim_turn_file_chips(chips)
        self.assertEqual(
            [c['name'] for c in kept], ['seges_t10.pdf', 'seges_t10.docx'],
            f"[CHECK] a pending export chip was dropped: {kept!r}",
        )

    def test_chip_foreign_url_dropped(self):
        session = self._session()
        bad = [
            'https://evil.example/x.pdf',
            'javascript:alert(1)',
            '//evil.example/x.pdf',
            '/\\evil.example/x.pdf',
        ]
        chips = [{'name': f'seges_t10_{i}', 'url': url} for i, url in enumerate(bad)]
        chips.append({'name': 'seges_t10_local', 'url': '/web/image/1'})
        kept = session._claim_turn_file_chips(chips)
        self.assertEqual(
            [c['name'] for c in kept], ['seges_t10_local'],
            f"[HYPOTHESIS] a chip without a file kept a foreign URL: "
            f"{[c.get('url') for c in kept]!r}",
        )
