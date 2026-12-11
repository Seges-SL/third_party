// Fragmentos de consola del staging de pns_ai en la 17 (S-07, S-30, S-35 y S-40).
// Guárdalo como Snippet de Chrome (Fuentes → Snippets) en el perfil del staging y ejecútalo con
// Ctrl+Intro en cada página (una recarga lo borra). Cada resultado sale en una línea #RES|… que
// se copia tal cual en resultados_manual.txt. No lee cookies, claves ni datos de registros.
/* eslint-disable no-console */
(function () {
    "use strict";
    const linea = (id, texto) => console.log("#RES|" + id + "|" + texto);

    // S-07: marca la página; tras el aviso de B, ver() dice si se ha recargado
    window.segesS07 = {
        marcar() {
            window.__segesT9 = 1;
            console.log("S-07: página marcada; lanza el aviso desde B y ejecuta segesS07.ver(n)");
        },
        ver(paso) {
            const nav = performance.getEntriesByType("navigation")[0] || {};
            const recargada = typeof window.__segesT9 === "undefined";
            const reload = String(nav.name || "").includes("reload=");
            linea(
                "S-07.p" + paso,
                "recargada=" + recargada + "; navegación=" + nav.type + "; ?reload=" + reload
            );
        },
    };

    // S-30, S-35 y S-40: errores de consola desde que se instala (en esta página)
    window.segesErrores = {
        lista: [],
        instalar() {
            const lista = this.lista;
            const error = console.error.bind(console);
            const aviso = console.warn.bind(console);
            console.error = (...a) => {
                lista.push("error: " + a.map(String).join(" ").slice(0, 160));
                error(...a);
            };
            console.warn = (...a) => {
                lista.push("warn: " + a.map(String).join(" ").slice(0, 160));
                aviso(...a);
            };
            window.addEventListener("error", (e) => lista.push("excepción: " + e.message));
            window.addEventListener("unhandledrejection", (e) =>
                lista.push("promesa: " + String(e.reason).slice(0, 160))
            );
            document.addEventListener("securitypolicyviolation", (e) =>
                lista.push("csp: " + e.violatedDirective + " " + e.blockedURI)
            );
            console.log("segesErrores instalado: haz la prueba y ejecuta segesErrores.ver('S-30')");
        },
        ver(id) {
            const errores = this.lista.filter((t) => !t.startsWith("warn: "));
            const luxon = this.lista.filter((t) => t.toLowerCase().includes("luxon")).length;
            linea(id, "errores=" + errores.length + "; luxon=" + luxon);
            this.lista.slice(0, 10).forEach((t) => console.log("   " + t));
        },
    };

    // S-40: versiones de Chart.js (Odoo y Chatboo) y si chart.umd.min.js?seges=20 vino de caché
    window.segesS40 = function (paso) {
        const odoo = window.Chart && window.Chart.version;
        const chatboo = window.PnsChatbooChart && window.PnsChatbooChart.version;
        const umd = performance
            .getEntriesByType("resource")
            .filter((e) => e.name.includes("chart.umd.min.js"))
            .map((e) => e.name.split("/").pop() + (e.transferSize === 0 ? " (caché)" : " (red)"));
        linea(
            "S-40.p" + paso,
            "Chart=" + odoo + "; PnsChatbooChart=" + chatboo + "; umd=" + (umd.join(",") || "-")
        );
    };
    console.log(
        "consola.js: segesS07.marcar()/ver(n), segesErrores.instalar()/ver(id), segesS40(n)"
    );
})();
