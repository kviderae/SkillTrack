"""SkillTrack API: login.

Run from the repository root:

    python3 -m venv .venv
    .venv/bin/pip install -r api/requirements.txt
    cp .env.example .env
    .venv/bin/python api/server.py

PostgreSQL stays in Docker. The API reads its address from .env.
db.py opens PostgreSQL. login.py handles POST /login.
"""

import json
import sys
from http.server import BaseHTTPRequestHandler, ThreadingHTTPServer
from pathlib import Path

import psycopg
from dotenv import load_dotenv

apiDir = Path(__file__).resolve().parent
if str(apiDir) not in sys.path:
    sys.path.insert(0, str(apiDir))

load_dotenv(apiDir.parent / ".env")

from login import loginResult

# Development only: this process accepts connections from the same machine.
# When OHSU hosts the API, replace host and port with the address and port
# of the server that runs this process. These two names are not the database.
# The database address is SKILLTRACK_DB_HOST in .env.
host = "127.0.0.1"
port = 8000
routes = {"/login": "POST"}


class Handler(BaseHTTPRequestHandler):
    """Answer one HTTP request for login."""

    def do_GET(self):
        """Handle a GET request. http.server looks up this name."""
        self.dispatch("GET")

    def do_POST(self):
        """Handle a POST request. http.server looks up this name."""
        self.dispatch("POST")

    def dispatch(self, method):
        """Choose the response from the path and the HTTP method."""
        path = self.path.split("?", 1)[0]
        expected = routes.get(path)
        if expected is None:
            self.respond(404, {"error": "not found"})
            return
        if expected != method:
            self.respond(405, {"error": "method not allowed"})
            return
        try:
            self.loginResponse()
        except psycopg.Error:
            self.respond(500, {"error": "database unavailable"})

    def loginResponse(self):
        """Read the login JSON and send the status from login.py."""
        body = self.readJson()
        if body is None:
            return
        status, payload = loginResult(body)
        self.respond(status, payload)

    def readJson(self):
        """Read a JSON object from the request body, or send an error and return None."""
        length = int(self.headers.get("Content-Length", "0"))
        raw = self.rfile.read(length) if length else b""
        if not raw:
            self.respond(400, {"error": "email and password are required"})
            return None
        try:
            body = json.loads(raw)
        except json.JSONDecodeError:
            self.respond(400, {"error": "body must be JSON"})
            return None
        if not isinstance(body, dict):
            self.respond(400, {"error": "body must be a JSON object"})
            return None
        return body

    def respond(self, status, payload):
        """Send a JSON response with the given status code."""
        body = json.dumps(payload).encode()
        self.send_response(status)
        self.send_header("Content-Type", "application/json")
        self.send_header("Content-Length", str(len(body)))
        self.end_headers()
        self.wfile.write(body)

    def log_message(self, fmt, *args):
        """Skip the default per-request log line. http.server calls this name."""
        return


if __name__ == "__main__":
    ThreadingHTTPServer((host, port), Handler).serve_forever()
