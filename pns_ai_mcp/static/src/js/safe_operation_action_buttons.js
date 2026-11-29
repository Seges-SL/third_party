/** @odoo-module **/
/**
 * Operations cogMenu item for Approvals (safe_operation) list view (Odoo 17+).
 * Opens Approval Tools (refresh expiry + export).
 *
 * SPDX-License-Identifier: Apache-2.0
 * Copyright (C) 2025-2026 Patanegra Soft <https://patanegra.com>
 */
import { registry } from "@web/core/registry";
import { Component, xml } from "@odoo/owl";
// Seges: parche 47 (F1-8, compatibilidad). Ver docs/pendiente/parches_pns_ai.md
import { onMounted, onWillUnmount } from "@odoo/owl";
import { DropdownItem } from "@web/core/dropdown/dropdown_item";
import { _t } from "@web/core/l10n/translation";
import { pnsPatch } from "@pns_base/js/pns_patch";
import { ListController } from "@web/views/list/list_controller";
import { FormController } from "@web/views/form/form_controller";

function _isSafePlanView(controller) {
    return (
        controller.props?.resModel === "ai.safe.operation"
        || controller.env?.searchModel?.resModel === "ai.safe.operation"
    );
}

function _reloadSafePlanView(controller) {
    if (!_isSafePlanView(controller)) {
        return;
    }
    // Same client reload as the Confirm button (_notify_reload).
    const action = controller.env.services.action;
    if (action && typeof action.doAction === "function") {
        action.doAction({ type: "ir.actions.client", tag: "reload" });
    }
}

// Seges: parche 47 (F1-8, compatibilidad). Ver docs/pendiente/parches_pns_ai.md
// The 17 bus_service has no unsubscribe (bus_service.js:232): one subscription
// per setup outlived its view and reloaded the page from any menu. One
// subscription per page; it reloads only while an Authorizations view is shown.
const segesSafePlanViews = new Set();
let segesSafePlanListening = false;

function _bindSafePlanBus(controller) {
    const bus = controller.env.services.bus_service;
    if (!_isSafePlanView(controller)) {
        return;
    }
    onMounted(() => segesSafePlanViews.add(controller));
    onWillUnmount(() => segesSafePlanViews.delete(controller));
    if (segesSafePlanListening || typeof bus.subscribe !== "function") {
        return;
    }
    segesSafePlanListening = true;
    bus.subscribe("pns_safe_plan", () => {
        const [shown] = segesSafePlanViews;
        if (shown) {
            _reloadSafePlanView(shown);
        }
    });
}

pnsPatch(ListController.prototype, "pns_ai_mcp.safe_operation_action_buttons", {
    setup() {
        super.setup();
        _bindSafePlanBus(this);
    },
});

pnsPatch(FormController.prototype, "pns_ai_mcp.safe_operation_action_buttons", {
    setup() {
        super.setup();
        _bindSafePlanBus(this);
    },
});

class SafeOperationToolsCogItem extends Component {
    static template = xml`<DropdownItem onSelected.bind="openWizard"><i class="fa fa-cog me-2"></i> <t t-esc="toolsLabel"/></DropdownItem>`;
    static components = { DropdownItem };
    static props = {};

    get toolsLabel() {
        return _t("Tools");
    }

    openWizard() {
        this.env.services.action.doAction("pns_ai_mcp.action_safe_operation_tools_wizard");
    }
}

registry.category("cogMenu").add("safe_operation_tools", {
    Component: SafeOperationToolsCogItem,
    groupNumber: 20,
    isDisplayed: (env) => env.config.viewType === "list" && env.searchModel?.resModel === "ai.safe.operation",
});
