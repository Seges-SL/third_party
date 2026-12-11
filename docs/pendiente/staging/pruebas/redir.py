# Copyright (C) 2026 Seges
# License AGPL-3.0 or later (https://www.gnu.org/licenses/agpl-3.0)
"""Servicio «pruebas» del staging (perfil del compose): responde 301 a todo (S-10).

Solo en la red interna del proyecto (sin puertos publicados), en el puerto
8080. Lo arranca t8_despues.sh y lo para t9_cierre.sh.
"""

from http.server import BaseHTTPRequestHandler, HTTPServer

DESTINO = "https://example.invalid/destino-de-prueba"


class Redireccion(BaseHTTPRequestHandler):
    def _responder(self):
        self.send_response(301)
        self.send_header("Location", DESTINO)
        self.send_header("Content-Length", "0")
        self.end_headers()

    do_GET = _responder
    do_POST = _responder
    do_HEAD = _responder

    def log_message(self, formato, *args):
        print("pruebas: " + self.command + " " + self.path, flush=True)


HTTPServer(("0.0.0.0", 8080), Redireccion).serve_forever()
