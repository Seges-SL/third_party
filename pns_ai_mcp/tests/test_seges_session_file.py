# SPDX-License-Identifier: Apache-2.0
# Copyright (C) 2026 Seges
# Seges: parche 44 (session_file, seguridad; tests de la fase 2, T7). Ver
# docs/pendiente/parches_pns_ai.md
"""Parche 44 (session_file): quién descarga un adjunto por /pns_ai_mcp/session_file.

Sin el parche, el creador de un adjunto lo descargaba siempre
(controllers/session_file.py, _may_read), aunque ya no pudiera leer el registro
del que cuelga, y también un usuario de portal. Con el parche, como el core
(ir.attachment.check, odoo/addons/base/models/ir_attachment.py:464 y :476):
- un usuario del sistema pasa;
- un usuario no interno, no;
- el creador basta solo si el adjunto no cuelga de un registro (sin res_id);
- con res_id, decide el acceso al registro.

El usuario A está solo en la compañía principal; el contacto de la otra
compañía no tiene usuarios, así que la regla res_partner_rule se lo oculta.
Los adjuntos «de A» se crean en sudo con el uid de A (create_uid = A), como los
archivos de un turno (utils/session_download.py, persist_turn_file_detail).

Casos:
- test_creator_without_record_access_refused: el [HYPOTHESIS] del creador;
- test_portal_creator_orphan_refused: el [HYPOTHESIS] del usuario no interno;
- test_creator_orphan_served y test_creator_with_record_access_served: los
  flujos del turno (huérfano y registro legible) siguen descargando;
- test_core_refuses_same_attachment: /web/content niega lo mismo que el 44.

Cada fallo empieza por una etiqueta:
- [HYPOTHESIS]: falló la comprobación del parche;
- [CHECK]: no se cumplió lo que el test documenta;
- [SETUP]: falló una precondición; no dice nada del parche.
"""

from odoo.tests import HttpCase, tagged
from odoo.tests.common import new_test_user
from odoo.tools import mute_logger

BODY = b'seges t7 session_file body'


@tagged('post_install', '-at_install', 'pns_ai_mcp', 'seges_t7')
class TestSegesSessionFileCreator(HttpCase):

    def setUp(self):
        super().setUp()
        self.user_a = new_test_user(
            self.env, login='seges_t7_creator', groups='base.group_user',
        )
        self.user_p = new_test_user(
            self.env, login='seges_t7_portal', groups='base.group_portal',
        )
        other = self.env['res.company'].create({'name': 'Seges T7 other company'})
        self.hidden = self.env['res.partner'].create({
            'name': 'Seges T7 hidden', 'company_id': other.id,
        })
        self.visible = self.env['res.partner'].create({'name': 'Seges T7 visible'})
        self.env.flush_all()
        self.assertFalse(
            self.env['res.partner'].with_user(self.user_a).search_count(
                [('id', '=', self.hidden.id)]),
            '[SETUP] user A should not see the partner of the other company',
        )
        self.assertTrue(
            self.env['res.partner'].with_user(self.user_a).search_count(
                [('id', '=', self.visible.id)]),
            '[SETUP] user A should see the partner without company',
        )

    def _att(self, user, name, **vals):
        """An attachment whose create_uid is ``user`` (sudo keeps the uid)."""
        att = self.env['ir.attachment'].with_user(user).sudo().create(dict(
            {'name': name, 'raw': BODY, 'mimetype': 'application/octet-stream'},
            **vals))
        self.env.flush_all()
        self.assertEqual(att.create_uid, user, f'[SETUP] create_uid of {name}')
        return att

    def _get(self, user, url):
        self.authenticate(user.login, user.login)
        with mute_logger('odoo.http'):
            return self.url_open(url)

    def test_creator_without_record_access_refused(self):
        att = self._att(self.user_a, 'seges_t7_hidden.bin',
                        res_model='res.partner', res_id=self.hidden.id)
        resp = self._get(self.user_a, f'/pns_ai_mcp/session_file/{att.id}')
        self.assertEqual(
            resp.status_code, 404,
            '[HYPOTHESIS] the creator downloads a file of a record they cannot read',
        )
        self.assertNotIn(BODY, resp.content, '[HYPOTHESIS] the body was served')

    def test_portal_creator_orphan_refused(self):
        att = self._att(self.user_p, 'seges_t7_portal.bin')
        resp = self._get(self.user_p, f'/pns_ai_mcp/session_file/{att.id}')
        self.assertEqual(
            resp.status_code, 404,
            '[HYPOTHESIS] a portal user downloads through session_file',
        )
        self.assertNotIn(BODY, resp.content, '[HYPOTHESIS] the body was served')

    def test_creator_orphan_served(self):
        """A turn file before it is claimed: no res_id (none, or res_id 0)."""
        for name, vals in (
            ('orphan', {}),
            ('res_id 0', {'res_model': 'res.partner', 'res_id': 0}),
        ):
            with self.subTest(case=name):
                att = self._att(self.user_a, f'seges_t7_{name}.bin'.replace(' ', '_'),
                                **vals)
                resp = self._get(self.user_a, f'/pns_ai_mcp/session_file/{att.id}')
                self.assertEqual(
                    (resp.status_code, resp.content), (200, BODY),
                    f'[CHECK] the creator downloads a {name} file',
                )

    def test_creator_with_record_access_served(self):
        att = self._att(self.user_a, 'seges_t7_visible.bin',
                        res_model='res.partner', res_id=self.visible.id)
        resp = self._get(self.user_a, f'/pns_ai_mcp/session_file/{att.id}/x.bin')
        self.assertEqual(
            (resp.status_code, resp.content), (200, BODY),
            '[CHECK] the creator downloads a file of a record they can read',
        )

    def test_core_refuses_same_attachment(self):
        att = self._att(self.user_a, 'seges_t7_hidden_core.bin',
                        res_model='res.partner', res_id=self.hidden.id)
        resp = self._get(self.user_a, f'/web/content/{att.id}')
        self.assertNotEqual(
            resp.status_code, 200,
            '[CHECK] /web/content serves the creator a file of a hidden record',
        )
        self.assertNotIn(BODY, resp.content, '[CHECK] /web/content served the body')
