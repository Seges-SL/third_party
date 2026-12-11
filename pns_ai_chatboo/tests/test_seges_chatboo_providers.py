# SPDX-License-Identifier: Apache-2.0
# Copyright (C) 2026 Seges
# Seges: parche 45 (F1-7, seguridad; test de la fase 2, T8).
# Ver docs/pendiente/parches_pns_ai.md
"""Parche 45 (F1-7): /chatboo/providers no lista los proveedores sin cadena.

Sin cadena, ``get_providers_for_agent`` devuelve todos los proveedores
activos, leídos en sudo (``pns_ai_mcp/models/ai_execution_engine.py``,
regla 3). En 3.1.973 la ruta solo usaba la cadena del agente y, sin ella,
devolvía una lista vacía (PNS-71). Con el parche vuelve a ser así; el turno
sigue resolviendo el proveedor en el motor, que no cambia.

Cada caso archiva los enlaces del agente ``pns_ai_chatboo`` y los demás
proveedores activos, y crea dos sin ``endpoint`` (sin sondeo de red,
``_gate_audio_tick_on_save``). Nada sale de la transacción del test.

Cada fallo empieza por una etiqueta:
- [HYPOTHESIS]: falló la comprobación del parche;
- [CHECK]: cambió lo que el parche no debe tocar;
- [SETUP]: falló una precondición; no dice nada del parche.
"""

from odoo.tests import tagged

from .common import SegesChatbooCase

CHATBOO_AGENT = 'pns_ai_chatboo'


@tagged('post_install', '-at_install', 'pns_ai_chatboo', 'seges_t8')
class TestSegesChatbooProviders(SegesChatbooCase):

    def setUp(self):
        super().setUp()
        self.user = self._chat_user('seges_t8_providers')
        self.agent = self.env['ai.agent'].sudo().search([
            ('code', '=', CHATBOO_AGENT), ('active', '=', True),
        ], limit=1)
        self.assertTrue(self.agent, f"[SETUP] no active agent {CHATBOO_AGENT}")
        self.agent.provider_ids.write({'active': False})
        Provider = self.env['ai.provider'].sudo().with_context(
            pns_skip_speech_gate=True,
        )
        Provider.search([('active', '=', True)]).write({'active': False})
        self.provider_a = Provider.create({
            'name': 'seges_t8_a', 'protocol': 'openai',
        })
        self.provider_b = Provider.create({
            'name': 'seges_t8_b', 'protocol': 'openai',
        })

    def _providers(self):
        res = self._jsonrpc(self.user.login, '/chatboo/providers', {})
        result = res.get('result')
        self.assertTrue(
            isinstance(result, dict) and result.get('status') == 'ok',
            f"[SETUP] /chatboo/providers did not answer ok: {res}",
        )
        ids = [row.get('id') for row in result.get('providers') or []]
        return ids, result.get('default_provider_id')

    def test_no_chain_lists_no_provider(self):
        links = self.env['ai.agent.provider'].sudo().search_count([
            ('agent_id', '=', self.agent.id),
        ])
        self.assertFalse(links, "[SETUP] the agent still has a chain")
        ids, default = self._providers()
        self.assertEqual(
            (ids, default), ([], None),
            "[HYPOTHESIS] without a chain the picker must list no provider",
        )

    def test_chain_lists_its_providers(self):
        self.env['ai.agent.provider'].sudo().create({
            'agent_id': self.agent.id,
            'provider_id': self.provider_a.id,
            'priority': 1,
        })
        ids, default = self._providers()
        self.assertEqual(
            (ids, default), ([self.provider_a.id], self.provider_a.id),
            "[CHECK] with a chain the picker lists that chain only",
        )

    def test_engine_still_falls_back(self):
        engine = self.env['ai.execution.engine'].with_user(self.user)
        found = engine.get_providers_for_agent(CHATBOO_AGENT, need='conversation')
        self.assertTrue(
            (self.provider_a | self.provider_b) <= found,
            "[CHECK] without a chain the engine still uses every active provider",
        )
