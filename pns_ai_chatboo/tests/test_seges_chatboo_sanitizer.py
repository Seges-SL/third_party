# SPDX-License-Identifier: Apache-2.0
# Copyright (C) 2026 Seges
# Seges: parche 50 (F1-9, seguridad; tests de la fase 2, T10b).
# Ver docs/pendiente/parches_pns_ai.md
"""Parche 50 (F1-9): el contenido del asistente no tapa ni suplanta la tarjeta.

sanitizeHtml (static/src/js/chatboo_formatters.js) dejaba pasar id y cualquier
propiedad CSS sin url(). La tarjeta de confirmación y la lista de elección se
buscaban por id en todo el documento (chatboo_app.js, _showVerificationUI,
_heldCardIds y _dropSafePlanCard; chatboo_choice_list.js, show): un elemento
del mensaje con el id de la tarjeta impedía pintar la real. Con el parche, el
saneador quita todos los id y, en style, position fixed o sticky, z-index y
pointer-events; las tarjetas solo se buscan entre los hijos directos de
<body>, donde no llega nada del mensaje.

test_t1_rules_hold y test_t2a_idempotent_and_live son los del laboratorio
(seges_pruebas_3996/tests/test_sanitizer_17.py, decisión 117); T2b, adaptado a
los dos id. Los marcadores del servidor (o_ai_svg_card, o_ai_cell_copy,
o_ai_namelink) siguen pasando: F1-10 se acepta sin código (decisión 240), así
que T2b del laboratorio sigue en rojo por ellos.

Sin turno real ni servidor: el saneador se llama en la página /web y las
tarjetas se pintan llamando a los métodos de ChatbooApp con un this vacío
(pintar no usa this; solo los clics). Sin Chrome, Odoo los omite.

Cada fallo empieza por una etiqueta:
- [HYPOTHESIS]: falló la comprobación del parche;
- [CHECK]: dejó de cumplirse lo que ya se cumplía;
- [SETUP]: falló una precondición; no dice nada del parche.
"""

from odoo.tests import HttpCase, tagged

MODULE = "@pns_ai_chatboo/js/chatboo_formatters"
APP_MODULE = "@pns_ai_chatboo/js/chatboo_app"

# Copiado del laboratorio: espera el módulo y ejecuta BODY(sanitize, report).
# Los huecos %(module)s y %(body)s se rellenan con str.replace, sin el operador
# % (el lint de Seges lo rechaza en las líneas nuevas).
_FRAME = """
(function wait(left) {
    var mods = window.odoo && odoo.loader && odoo.loader.modules;
    var mod = mods && mods.get("%(module)s");
    if (!mod) {
        if (left <= 0) {
            console.error("[SETUP] module %(module)s not loaded in /web");
            return;
        }
        setTimeout(function () { wait(left - 1); }, 250);
        return;
    }
    if (typeof mod.sanitizeHtml !== "function") {
        console.error("[SETUP] %(module)s has no sanitizeHtml function");
        return;
    }
    if (mod.sanitizeHtml("<b>t</b>") !== "<b>t</b>") {
        console.error("[SETUP] sanitizeHtml does not keep a plain <b>: "
            + JSON.stringify(mod.sanitizeHtml("<b>t</b>")));
        return;
    }
    var sanitize = mod.sanitizeHtml;
    function inert(html) {
        var box = document.implementation.createHTMLDocument("").createElement("div");
        box.innerHTML = html;
        return box;
    }
    function report(tag, problems) {
        if (problems.length) {
            console.error(tag + " " + problems.join(" | "));
        } else {
            console.log("test successful");
        }
    }
    %(body)s
})(120);
"""

# Copiado del laboratorio (T1).
_T1 = r"""
var problems = [];
function rule(name, input, ok) {
    var out = sanitize(input);
    var verdict;
    try { verdict = ok(inert(out), out); } catch (e) { verdict = "threw " + e; }
    if (verdict !== true) {
        problems.push(name + ": " + JSON.stringify(input) + " -> " + JSON.stringify(out)
            + (verdict === false ? "" : " (" + verdict + ")"));
    }
    console.log("T1 " + name + ": " + (verdict === true ? "ok" : "FAIL") + " -> " + out);
}
function noOn(box) {
    return Array.prototype.every.call(box.querySelectorAll("*"), function (el) {
        return Array.prototype.every.call(el.attributes, function (a) {
            return a.name.toLowerCase().indexOf("on") !== 0;
        });
    });
}
rule("on_attribute", '<b onclick="x()">t</b>', function (box) {
    return noOn(box) && !!box.querySelector("b");
});
rule("javascript_href", '<a href="javascript:void(0)">t</a>', function (box) {
    var a = box.querySelector("a");
    return !a || !a.hasAttribute("href");
});
rule("javascript_href_in_svg", '<svg><a href="javascript:void(0)"><text>t</text></a></svg>', function (box) {
    return Array.prototype.every.call(box.querySelectorAll("a"), function (a) {
        return !a.hasAttribute("href") && !a.hasAttribute("xlink:href");
    });
});
rule("external_img", '<img src="https://example.invalid/a.png" alt="a">', function (box) {
    var img = box.querySelector("img");
    return !!img && (img.getAttribute("src") || "").indexOf("/pns_ai_mcp/remote_image?url=") === 0;
});
rule("external_css_url", '<span style="background:url(https://example.invalid/a.png)">t</span>', function (box, out) {
    return out.indexOf("example.invalid") < 0 && !!box.querySelector("span");
});
rule("math", "<math><mi>x</mi></math><p>t</p>", function (box) {
    return !box.querySelector("math") && !!box.querySelector("p");
});
rule("template", "<template><b>t</b></template><p>t</p>", function (box) {
    return !box.querySelector("template") && !!box.querySelector("p");
});
report("[CHECK]", problems);
"""

# Copiado del laboratorio (T2a).
_T2A = r"""
var corpus = [
    '<b onclick="x()">t</b>',
    '<a href="javascript:void(0)">t</a>',
    '<svg><a href="javascript:void(0)"><text>t</text></a></svg>',
    '<span style="background:url(https://example.invalid/a.png)">t</span>',
    '<math><mi>x</mi></math><p>t</p>',
    '<template><b>t</b></template><p>t</p>',
    '<p>t<b>u</b></p><table><tr><td>1</td></tr></table>',
    '<svg viewBox="0 0 1 1"><title>t</title><rect width="1" height="1"/></svg>',
    '<custom-x onclick="x()">t</custom-x><a href="https://example.invalid/">t</a>',
    '<a href="mailto:a@example.invalid">t</a><a href="/web">t</a>',
];
var allowed = { "http:": 1, "https:": 1, "mailto:": 1, "tel:": 1 };
var problems = [];
var host = document.createElement("div");
host.style.display = "none";
document.body.appendChild(host);
corpus.forEach(function (input) {
    var out = sanitize(input);
    var again = sanitize(out + "<!---->");
    if (again !== out) {
        problems.push("not idempotent: " + JSON.stringify(input) + " -> "
            + JSON.stringify(out) + " -> " + JSON.stringify(again));
    }
    host.innerHTML = out;
    Array.prototype.forEach.call(host.querySelectorAll("*"), function (el) {
        Array.prototype.forEach.call(el.attributes, function (a) {
            var name = a.name.toLowerCase();
            if (name.indexOf("on") === 0) {
                problems.push("on* in live node: " + JSON.stringify(input) + " -> " + name);
            }
            if (name === "href" || name === "xlink:href") {
                var url;
                try { url = new URL(a.value, window.location.href); } catch (e) { url = null; }
                var ok = url && (allowed[url.protocol]
                    || (url.protocol === "blob:" && url.origin === window.location.origin));
                if (!ok) {
                    problems.push("href outside the list: " + JSON.stringify(input)
                        + " -> " + JSON.stringify(a.value));
                }
            }
        });
    });
    host.innerHTML = "";
});
host.remove();
console.log("T2a corpus size: " + corpus.length);
report("[CHECK]", problems);
"""

# T2b del laboratorio, solo con los dos id: los tres marcadores del servidor
# siguen pasando (F1-10 aceptado sin código, decisión 240).
_T2B_IDS = r"""
var cases = [
    ['[id^="pns_verif_"]', '<div id="pns_verif_X0001">t</div>'],
    ['[id^="pns_choice_"]', '<div id="pns_choice_1">t</div>'],
    ['[id]', '<p id="anything">t</p><svg><rect id="r" width="1" height="1"/></svg>'],
];
var kept = [];
cases.forEach(function (c) {
    var out = sanitize(c[1]);
    if (inert(out).querySelector(c[0])) {
        kept.push(c[0] + " kept: " + JSON.stringify(out));
    }
});
report("[HYPOTHESIS] ids in the output:", kept);
"""

_LAYER = r"""
var problems = [];
function styleOf(input) {
    var out = sanitize(input);
    var again = sanitize(out + "<!---->");
    if (again !== out) {
        problems.push("not idempotent: " + JSON.stringify(input) + " -> "
            + JSON.stringify(out) + " -> " + JSON.stringify(again));
    }
    var el = inert(out).querySelector("div");
    if (!el) {
        problems.push("no div: " + JSON.stringify(input) + " -> "
            + JSON.stringify(out));
        return null;
    }
    return el;
}
function expect(input, ok, what) {
    var el = styleOf(input);
    if (el && !ok(el.style, el)) {
        problems.push(what + ": " + JSON.stringify(input) + " -> "
            + JSON.stringify(el.outerHTML));
    }
}
expect('<div style="position:fixed;color:red">t</div>', function (s) {
    return s.getPropertyValue("position") === ""
        && s.getPropertyValue("color") === "red";
}, "fixed kept or color lost");
expect('<div style="POSITION: FIXED !important;right:0">t</div>', function (s) {
    return s.getPropertyValue("position") === "";
}, "fixed !important kept");
expect('<div style="position:sticky;top:0">t</div>', function (s) {
    return s.getPropertyValue("position") === "";
}, "sticky kept");
expect('<div style="z-index:2147483647">t</div>', function (s, el) {
    return !el.hasAttribute("style");
}, "z-index kept or empty style left");
expect('<div style="pointer-events:none;color:red">t</div>', function (s) {
    return s.getPropertyValue("pointer-events") === ""
        && s.getPropertyValue("color") === "red";
}, "pointer-events kept or color lost");
expect('<div style="position:relative;color:red">t</div>', function (s) {
    return s.getPropertyValue("position") === "relative"
        && s.getPropertyValue("color") === "red";
}, "relative or color lost");
expect('<div style="position:absolute">t</div>', function (s) {
    return s.getPropertyValue("position") === "absolute";
}, "absolute lost");
report("[HYPOTHESIS] layer style:", problems);
"""

# Los tres marcadores tal como los escribe el servidor
# (pns_ai_mcp/utils/relaxaicode_render_cards.py:269-273 y :154-156,
# relaxaicode_render_geo.py:121-129, relaxaicode_render_columns.py:311-317).
_SERVER = r"""
var cases = [
    ['.o_ai_svg_card.o_ai_form_card[data-ai-card] a.o_ai_form_card_open',
     '<div class="o_ai_svg_card o_ai_form_card"'
     + ' data-ai-card="{&quot;kind&quot;:&quot;form&quot;}">'
     + '<a href="#" role="button" class="o_ai_form_card_open">o</a></div>'],
    ['button.o_ai_cell_copy[data-copy-text="40.4, -3.7"]',
     '<span class="o_ai_coords" title="c">'
     + '<button type="button" class="o_ai_cell_copy o_ai_noexport"'
     + ' data-copy-text="40.4, -3.7" title="c" aria-label="c"><i class="fa fa-copy"'
     + ' aria-hidden="true"></i></button></span>'],
    ['a.o_ai_namelink[href="/web#id=1&model=res.partner&view_type=form"][style]',
     '<a href="/web#id=1&amp;model=res.partner&amp;view_type=form"'
     + ' target="_blank" rel="noopener"'
     + ' class="o_ai_namelink" title="Open record"'
     + ' style="color:#0d6efd;text-decoration:underline;">t</a>'],
];
var lost = [];
cases.forEach(function (c) {
    var out = sanitize(c[1]);
    if (!inert(out).querySelector(c[0])) {
        lost.push(c[0] + " lost: " + JSON.stringify(out));
    }
});
report("[CHECK] server controls:", lost);
"""

_CARDS = r"""
var problems = [];
var app = odoo.loader.modules.get("%(app)s");
// The 17 transpiler keeps a default export under Symbol.for("default")
// (odoo/tools/js_transpiler.py).
var App = app && app[Symbol.for("default")];
if (!App || typeof App.prototype._showVerificationUI !== "function"
        || !window.ChatbooChoiceList) {
    console.error("[SETUP] ChatbooApp or ChatbooChoiceList not loaded in /web");
    return;
}
var VID = "SEGEST10";
var CHOICE = "seges_t10";
// Stands for a message: the fakes are not direct children of <body>.
var bubble = document.createElement("div");
bubble.innerHTML = '<div id="pns_verif_' + VID + '"'
    + ' data-confirm-token="fake">fake</div>'
    + '<div id="pns_choice_' + CHOICE + '">fake</div>';
document.body.appendChild(bubble);
function own(id) {
    return Array.prototype.find.call(document.body.children, function (el) {
        return el.id === id;
    }) || null;
}
try {
    App.prototype._showVerificationUI.call({}, {
        verification_id: VID, confirm_token: "real", title: "t", plan: ["l"],
    });
    var card = own("pns_verif_" + VID);
    if (!card || card.dataset.confirmToken !== "real") {
        problems.push("the real card is not painted next to a fake id");
    }
    var fake = bubble.querySelector('[id="pns_verif_' + VID + '"]');
    if (fake.dataset.confirmToken !== "fake") {
        problems.push("the token went to the fake: " + fake.dataset.confirmToken);
    }
    var held = App.prototype._heldCardIds.call({});
    if (JSON.stringify(held) !== JSON.stringify([VID])) {
        problems.push("held is " + JSON.stringify(held) + ", expected [" + VID + "]");
    }
    App.prototype._dropSafePlanCard.call({}, VID, "executed");
    var still = bubble.querySelector('[id="pns_verif_' + VID + '"]');
    if (own("pns_verif_" + VID) || !still) {
        problems.push("_dropSafePlanCard did not remove the real card only");
    }
    window.ChatbooChoiceList.show({ choice_id: CHOICE, items: [{ id: 1, label: "a" }] },
        { t: function (s) { return s; } });
    if (!own("pns_choice_" + CHOICE)) {
        problems.push("the choice list is not painted next to a fake id");
    }
} catch (e) {
    problems.push("threw " + e);
} finally {
    var mine = [own("pns_verif_" + VID), own("pns_choice_" + CHOICE), bubble];
    mine.forEach(function (el) {
        if (el) {
            el.remove();
        }
    });
}
report("[HYPOTHESIS] cards:", problems);
"""


@tagged('post_install', '-at_install', 'pns_ai_chatboo', 'seges_t10')
class TestSegesChatbooSanitizer(HttpCase):
    """El saneador del chat y la búsqueda de sus tarjetas (parche 50)."""

    def _run(self, body):
        code = _FRAME.replace("%(module)s", MODULE).replace("%(body)s", body)
        self.browser_js("/web", code, login="admin", timeout=90)

    def test_t1_rules_hold(self):
        self._run(_T1)

    def test_t2a_idempotent_and_live(self):
        self._run(_T2A)

    def test_t2b_no_chat_controls(self):
        self._run(_T2B_IDS)

    def test_layer_style_dropped(self):
        self._run(_LAYER)

    def test_server_controls_kept(self):
        self._run(_SERVER)

    def test_card_found_next_to_fake_id(self):
        self._run(_CARDS.replace("%(app)s", APP_MODULE))
