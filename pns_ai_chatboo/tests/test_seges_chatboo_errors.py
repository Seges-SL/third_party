# SPDX-License-Identifier: Apache-2.0
# Copyright (C) 2026 Seges
# Seges: parche 46 (str(e), seguridad; test de la fase 2, T8).
# Ver docs/pendiente/parches_pns_ai.md
"""Parche 46 (str(e)): las rutas del Chatboo no devuelven el texto de un error.

En R17, 19 sitios de ``controllers/chatboo.py`` devolvían ``str(e)`` de
cualquier excepción. Con el parche, ``_seges_error_text`` deja el mensaje de un
UserError (y de sus subclases) o de un RedirectWarning, como hace el core en
las rutas type='http' (``odoo/http.py:2155-2159``); lo demás recibe la frase
fija de ``_chatboo_failed`` y la traza queda en el log.

Cada sitio se alcanza sustituyendo el primer método que llama la ruta dentro
de su ``try`` (``patch.object`` sin autospec: son métodos ``@api.model`` o del
controlador, no classmethod). Ningún sustituto llega al proveedor, a la red, al
bus ni a un cursor propio (``_reclaim_stuck`` también se sustituye).

Los textos de prueba ``seges-t8-…`` no salen en los mensajes de las
aserciones; ``assertLogs`` y ``mute_logger`` impiden que lleguen al archivo de
log (``unittest/_log.py``: ``propagate = False``).

Cada fallo empieza por una etiqueta:
- [HYPOTHESIS]: falló la comprobación del parche;
- [CHECK]: cambió lo que el parche no debe tocar.
"""

import json
import secrets
from contextlib import ExitStack
from unittest import mock

from odoo.exceptions import (
    AccessError,
    MissingError,
    RedirectWarning,
    UserError,
    ValidationError,
)
from odoo.tests import tagged
from odoo.tools import mute_logger

from odoo.addons.pns_ai_chatboo.controllers import chatboo as chatboo_ctrl
from odoo.addons.pns_ai_mcp.utils import artifact_export

from .common import SegesChatbooCase

FAILED = 'Chatboo could not complete that request.'
LOGGER = 'odoo.addons.pns_ai_chatboo.controllers.chatboo'
HIDDEN = 'Chatboo: %s hidden from the client'

# (site, route, params, answer key, owner, method)
SITES = (
    ('prefs', '/chatboo/prefs', {'card_width_ratio': 0.5}, 'message',
     'res.users', 'chatboo_set_own_card_width_ratio'),
    ('test_connection inner', '/chatboo/test_connection', {}, 'message',
     'provider', 'test_connection'),
    ('test_connection outer', '/chatboo/test_connection', {}, 'message',
     'ctrl', '_resolve_active_provider'),
    ('sessions/list', '/chatboo/sessions/list', {}, 'message',
     'chatboo.session', 'get_user_sessions'),
    ('sessions/create', '/chatboo/sessions/create', {}, 'message',
     'chatboo.session', 'create'),
    ('sessions/load', '/chatboo/sessions/load', {'session_id': 1}, 'message',
     'ctrl', '_own_session'),
    ('sessions/fulfill_export', '/chatboo/sessions/fulfill_export', {
        'session_id': 1, 'filename': 'seges_t8.pdf',
        'mimetype': 'application/pdf', 'datas': '', 'kind': 'pdf',
    }, 'message', 'ctrl', '_own_session'),
    ('export/xlsx', '/chatboo/export/xlsx', {'sections': []}, 'message',
     'xlsx', 'icon_xlsx_payload'),
    ('sessions/save', '/chatboo/sessions/save', {
        'session_id': 1, 'messages': [], 'input_history': [],
    }, 'message', 'ctrl', '_own_session'),
    ('sessions/rename', '/chatboo/sessions/rename', {
        'session_id': 1, 'new_name': 'seges_t8',
    }, 'message', 'ctrl', '_own_session'),
    ('sessions/delete', '/chatboo/sessions/delete', {'session_id': 1}, 'message',
     'ctrl', '_own_session'),
    ('sessions/bulk_delete', '/chatboo/sessions/bulk_delete', {
        'session_ids': [1],
    }, 'message', 'chatboo.session', 'search'),
    ('async/poll', '/chatboo/async/poll', {}, 'message',
     'chatboo.async.request', 'search'),
    ('async/cancel', '/chatboo/async/cancel', {'request_id': 1}, 'error',
     'chatboo.async.request', 'search'),
    ('skills/list', '/chatboo/skills/list', {}, 'message',
     'ai.skill', 'list_for_agent'),
    ('create-skill', '/chatboo/create-skill', {'session_id': 1}, 'message',
     'ctrl', '_own_session'),
    ('delete-skill', '/chatboo/delete-skill', {'skill_code': 'seges_t8'},
     'message', 'ai.skill', 'action_delete_owned'),
    ('rename-skill', '/chatboo/rename-skill', {
        'old_code': 'seges_t8', 'new_code': 'seges_t8_b',
    }, 'message', 'ai.skill', 'action_rename_owned'),
    ('edit-skill', '/chatboo/edit-skill', {'session_id': 1}, 'message',
     'ctrl', '_own_session'),
)


def _secret():
    return f'seges-t8-{secrets.token_hex(8)}'


@tagged('post_install', '-at_install', 'pns_ai_chatboo', 'seges_t8')
class TestSegesChatbooErrors(SegesChatbooCase):

    def setUp(self):
        super().setUp()
        self.user = self._chat_user('seges_t8_errors')
        self._login(self.user.login)

    def _patched(self, owner, method, exc):
        """Context in which ``method`` raises ``exc`` (no real call)."""
        stack = ExitStack()
        Ctrl = chatboo_ctrl.ChatbooController
        if owner == 'provider':
            provider = mock.Mock(**{f'{method}.side_effect': exc})
            stack.enter_context(mock.patch.object(
                Ctrl, '_resolve_active_provider', return_value=provider,
            ))
            return stack
        if owner == 'ctrl':
            target = Ctrl
        elif owner == 'xlsx':
            target = artifact_export
        else:
            target = type(self.env[owner])
        if owner == 'chatboo.async.request':
            stack.enter_context(mock.patch.object(
                target, '_reclaim_stuck', return_value=None,
            ))
        stack.enter_context(mock.patch.object(target, method, side_effect=exc))
        return stack

    def _call(self, route, params):
        res = self._jsonrpc(self.user.login, route, params)
        return res, res.get('result') or {}

    def test_internal_error_hidden(self):
        for site, route, params, key, owner, method in SITES:
            secret = _secret()
            exc = RuntimeError(f'relation "chatboo_session" {secret}')
            with self.subTest(site=site):
                with self.assertLogs(LOGGER, 'WARNING') as logs:
                    with self._patched(owner, method, exc):
                        res, result = self._call(route, params)
                body = json.dumps(res)
                self.assertTrue(
                    result.get('status') == 'error' and result.get(key) == FAILED,
                    f"[HYPOTHESIS] {site}: the client must get the fixed sentence",
                )
                self.assertTrue(
                    secret not in body,
                    f"[HYPOTHESIS] {site}: the error text reached the client",
                )
                hidden = [
                    record for record in logs.records
                    if record.msg == HIDDEN and record.exc_info
                    and secret in str(record.exc_info[1])
                ]
                self.assertTrue(
                    hidden,
                    f"[HYPOTHESIS] {site}: no traceback of the hidden error in the log",
                )

    def test_user_error_shown(self):
        for site, route, params, key, owner, method in SITES:
            text = _secret()
            with self.subTest(site=site):
                with mute_logger(LOGGER), self._patched(owner, method, UserError(text)):
                    __, result = self._call(route, params)
                self.assertTrue(
                    result.get('status') == 'error' and result.get(key) == text,
                    f"[CHECK] {site}: a UserError must keep its message",
                )

    def test_user_error_kinds(self):
        kinds = (
            ('UserError', UserError),
            ('AccessError', AccessError),
            ('ValidationError', ValidationError),
            ('MissingError', MissingError),
            ('RedirectWarning', lambda text: RedirectWarning(text, 1, 'seges_t8')),
        )
        for name, build in kinds:
            text = _secret()
            with self.subTest(kind=name):
                with mute_logger(LOGGER), self._patched(
                    'chatboo.session', 'get_user_sessions', build(text),
                ):
                    __, result = self._call('/chatboo/sessions/list', {})
                self.assertTrue(
                    result.get('message') == text,
                    f"[HYPOTHESIS] {name}: the client must get its own message",
                )

    def test_open_form_control(self):
        secret = _secret()
        exc = RuntimeError(f'relation "chatboo_session" {secret}')
        with self.assertLogs(LOGGER, 'ERROR'):
            with mock.patch.object(chatboo_ctrl, 'form_action', side_effect=exc):
                res, result = self._call('/chatboo/open-form', {'model': 'res.partner'})
        self.assertTrue(
            result.get('message') == FAILED and secret not in json.dumps(res),
            "[CHECK] open-form (fixed in R17) hides the error",
        )
