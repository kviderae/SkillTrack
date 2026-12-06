"""Integration test: POST /login through the real API handler and PostgreSQL.

Needs the SKILLTRACK_DB_* settings (see .env.example) and a database loaded
with db/schema.sql and db/seed.sql.
"""

import json
import sys
import threading
import unittest
import urllib.error
import urllib.request
from http.server import ThreadingHTTPServer
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parent.parent / "api"))

from server import Handler

seedUserId = "00000000-0000-4000-8000-000000000003"


class TestLoginApi(unittest.TestCase):
    @classmethod
    def setUpClass(cls):
        cls.httpd = ThreadingHTTPServer(("127.0.0.1", 0), Handler)
        cls.port = cls.httpd.server_address[1]
        threading.Thread(target=cls.httpd.serve_forever, daemon=True).start()

    @classmethod
    def tearDownClass(cls):
        cls.httpd.shutdown()
        cls.httpd.server_close()

    def call(self, method, path, body=None):
        data = json.dumps(body).encode() if body is not None else None
        request = urllib.request.Request(
            f"http://127.0.0.1:{self.port}{path}",
            data=data,
            method=method,
            headers={"Content-Type": "application/json"},
        )
        try:
            with urllib.request.urlopen(request) as response:
                return response.status, json.loads(response.read())
        except urllib.error.HTTPError as error:
            return error.code, json.loads(error.read())

    def testSeedStudentLogsIn(self):
        status, payload = self.call(
            "POST", "/login",
            {"email": "kyohei.student@example.com", "password": "skilltrack-seed"},
        )
        self.assertEqual(status, 200)
        self.assertEqual(payload, {"userID": seedUserId, "role": "Student"})

    def testEmailIsCaseInsensitive(self):
        status, _ = self.call(
            "POST", "/login",
            {"email": " Kyohei.Student@Example.com ", "password": "skilltrack-seed"},
        )
        self.assertEqual(status, 200)

    def testWrongPasswordAndUnknownEmailLookAlike(self):
        wrong = self.call(
            "POST", "/login",
            {"email": "kyohei.student@example.com", "password": "nope"},
        )
        unknown = self.call(
            "POST", "/login",
            {"email": "nobody@example.com", "password": "skilltrack-seed"},
        )
        self.assertEqual(wrong, (401, {"error": "invalid email or password"}))
        self.assertEqual(unknown, wrong)

    def testMissingFieldsAreBadRequest(self):
        status, _ = self.call("POST", "/login", {"email": "a@b.c"})
        self.assertEqual(status, 400)

    def testWrongMethodAndUnknownPath(self):
        self.assertEqual(self.call("GET", "/login")[0], 405)
        self.assertEqual(self.call("POST", "/nope", {})[0], 404)


if __name__ == "__main__":
    unittest.main()