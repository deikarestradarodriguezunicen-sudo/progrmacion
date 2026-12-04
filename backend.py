from http.server import HTTPServer, SimpleHTTPRequestHandler
import json

class MiBackend(SimpleHTTPRequestHandler):
    def do_POST(self):
        if self.path == "/api/saludar":
            largo = int(self.headers.get("Content-Length", 0))
            cuerpo = self.rfile.read(largo).decode("utf-8")
            datos = json.loads(cuerpo)
            nombre = datos.get("nombre", "")

            respuesta = {
                "mensaje": f"¡Hola, {nombre}! Esta respuesta vino desde tu Backend."
            }

            self.send_response(200)
            self.send_header("Content-Type", "application/json")
            self.end_headers()
            self.wfile.write(json.dumps(respuesta).encode("utf-8"))

print("Backend encendido en http://localhost:8000")
HTTPServer(("localhost", 8000), MiBackend).serve_forever()