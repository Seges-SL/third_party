# SPDX-License-Identifier: Apache-2.0
# Copyright (C) 2026 Seges
# Seges: parche 47 (F1-8, compatibilidad; tests de la fase 2, T9). Ver
# docs/pendiente/parches_pns_ai.md
"""Parche 47 (F1-8): el aviso pns_safe_plan solo recarga Autorizaciones.

safe_operation_action_buttons.js se suscribía a pns_safe_plan en cada setup de
una lista o un formulario de ai.safe.operation, y el bus_service de la 17 no
tiene unsubscribe (addons/bus/static/src/services/bus_service.js:232): al ir a
otro menú, la suscripción seguía viva y el aviso recargaba la página entera
estés donde estés. Con el parche hay una sola suscripción por página y solo
recarga mientras una vista de Autorizaciones está montada.

Cómo se prueba, sin servidor de bus ni recarga real:
- antes de abrir Autorizaciones se envuelve EventTarget.addEventListener para
  capturar el bus interno al que subscribe() añade "pns_safe_plan"; el aviso se
  simula con dispatchEvent en ese bus, que es lo que hace handleMessage
  (bus_service.js:73);
- la acción cliente "reload" se sustituye por un contador
  (registry.category("actions"), force); nunca se recarga la página;
- el recuento de oyentes empieza al instalar el envoltorio, con el cliente web
  ya cargado y el chat sin abrir (el único otro oyente, chatboo_app.js:468, se
  registra al montar ChatbooApp): solo cuenta los que añade la navegación por
  Autorizaciones.
Cada test abre /web en una página nueva. Sin Chrome, Odoo los omite.

Cada fallo empieza por una etiqueta:
- [HYPOTHESIS]: falló la comprobación del parche;
- [CHECK]: dejó de cumplirse lo que ya se cumplía (el comportamiento del
  fabricante);
- [SETUP]: falló una precondición; no dice nada del parche;
- [ERROR]: excepción inesperada del propio test.
"""

from odoo import Command
from odoo.tests import HttpCase, tagged

_HELPERS = r"""
const tagged = (tag, message) => Object.assign(new Error(message), { tag });
const setup = (message) => tagged("[SETUP]", message);
const check = (message) => tagged("[CHECK]", message);
const hypothesis = (message) => tagged("[HYPOTHESIS]", message);
const sleep = (ms) => new Promise((resolve) => setTimeout(resolve, ms));
const AUTHORIZATIONS = "pns_ai_mcp.action_ai_safe_operation_admin";
const ELSEWHERE = "base.action_partner_form";

async function waitFor(predicate, what) {
    for (let left = 100; left > 0; left--) {
        if (predicate()) {
            return;
        }
        await sleep(100);
    }
    throw setup(`timed out waiting for ${what}`);
}
function getModule(name) {
    const mod = odoo.loader.modules.get(name);
    if (!mod) {
        throw setup(`JS module ${name} not found`);
    }
    return mod;
}
function start() {
    const root = odoo.__WOWL_DEBUG__ && odoo.__WOWL_DEBUG__.root;
    if (!root) {
        throw setup("odoo.__WOWL_DEBUG__.root not found");
    }
    if (document.querySelector(".o_chatboo_persistent_overlay")) {
        throw setup("the chat is mounted: its listener would be counted");
    }
    const state = { reloads: 0, listeners: 0, buses: new Set() };
    const { registry } = getModule("@web/core/registry");
    registry.category("actions").add(
        "reload", () => { state.reloads++; }, { force: true }
    );
    const original = EventTarget.prototype.addEventListener;
    EventTarget.prototype.addEventListener = function (type, ...rest) {
        if (type === "pns_safe_plan") {
            state.listeners++;
            state.buses.add(this);
        }
        return original.call(this, type, ...rest);
    };
    return { action: root.env.services.action, state };
}
const shown = (selector) => () => Boolean(
    document.querySelector(`.o_action_manager ${selector}`)
);
async function openAuthorizations(t) {
    await t.action.doAction(AUTHORIZATIONS);
    await waitFor(shown(".o_list_view"), "the Authorizations list");
}
async function goElsewhere(t) {
    await t.action.doAction(ELSEWHERE);
    await waitFor(
        () => shown(".o_kanban_view")() && !shown(".o_list_view")(),
        "the contacts kanban"
    );
}
async function notify(t) {
    if (t.state.buses.size !== 1) {
        throw setup(`${t.state.buses.size} buses got a pns_safe_plan listener`);
    }
    const before = t.state.reloads;
    const payload = {
        type: "pns_safe_plan",
        verification_id: "seges-t9",
        status: "pending",
        executed: false,
    };
    for (const bus of t.state.buses) {
        bus.dispatchEvent(new CustomEvent("pns_safe_plan", { detail: payload }));
    }
    await sleep(500);
    return t.state.reloads - before;
}
async function run(steps) {
    try {
        await steps(start());
        console.log("test successful");
    } catch (e) {
        const tag = e.tag || "[ERROR]";
        console.error(`${tag} ${e.message}`);
    }
}
"""

_ON_SCREEN = _HELPERS + r"""
return run(async (t) => {
    await openAuthorizations(t);
    const reloads = await notify(t);
    if (reloads !== 1) {
        throw check(`Authorizations on screen: ${reloads} reloads, expected 1`);
    }
});
"""

_AFTER_LEAVING = _HELPERS + r"""
return run(async (t) => {
    await openAuthorizations(t);
    await goElsewhere(t);
    const reloads = await notify(t);
    if (reloads !== 0) {
        throw hypothesis(
            `Authorizations closed: ${reloads} reloads from another menu, expected 0`
        );
    }
});
"""

_ONE_SUBSCRIPTION = _HELPERS + r"""
return run(async (t) => {
    const baseline = t.state.listeners;
    await openAuthorizations(t);
    await goElsewhere(t);
    await openAuthorizations(t);
    const added = t.state.listeners - baseline;
    if (added !== 1) {
        throw hypothesis(
            `opening Authorizations twice added ${added} pns_safe_plan listeners, ` +
            `expected 1`
        );
    }
    const reloads = await notify(t);
    if (reloads !== 1) {
        throw hypothesis(`Authorizations reopened: ${reloads} reloads, expected 1`);
    }
});
"""


def _wrap(body):
    return "(async () => {" + body + "})();"


@tagged('post_install', '-at_install', 'pns_ai_mcp', 'seges_t9')
class TestSegesSafePlanViews(HttpCase):
    """Las vistas de Autorizaciones y el aviso pns_safe_plan (parche 47)."""

    def setUp(self):
        super().setUp()
        # Autorizaciones es el menú de los AI Administrators (y su regla ve
        # todos los planes). Sin commit: el servidor del test usa este cursor.
        admin = self.env.ref('base.user_admin')
        group = self.env.ref('pns_ai_mcp.group_ai_admin')
        admin.groups_id = [Command.link(group.id)]

    def _browse(self, body):
        self.browser_js(
            "/web",
            _wrap(body),
            ready="odoo.isReady === true",
            login="admin",
            timeout=120,
        )

    def test_reloads_while_on_screen(self):
        """[CHECK] Con Autorizaciones en pantalla, el aviso recarga una vez."""
        self._browse(_ON_SCREEN)

    def test_no_reload_after_leaving(self):
        """[HYPOTHESIS] Tras ir a otro menú, el aviso no recarga."""
        self._browse(_AFTER_LEAVING)

    def test_one_subscription_per_page(self):
        """[HYPOTHESIS] Abrir Autorizaciones dos veces deja un solo oyente."""
        self._browse(_ONE_SUBSCRIPTION)
