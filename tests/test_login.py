import sys
import unittest
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parent.parent / "api"))

from login import loginResult, passwordMatches

seedHash = "$argon2id$v=19$m=65536,t=3,p=4$hFrAuw7peeQyk/Eos3zwEA$ZVVjTITh4RVLUC4muQECkvHb1rlGiL6fuJjUKas/BVM"


class TestLogin(unittest.TestCase):
    def testMissingEmailOrPassword(self):
        for body in ({}, {"email": "", "password": "x"}, {"email": "a@b.c", "password": ""}):
            status, payload = loginResult(body)
            self.assertEqual(status, 400)
            self.assertEqual(payload["error"], "email and password are required")

    def testPasswordCheck(self):
        self.assertTrue(passwordMatches(seedHash, "skilltrack-seed"))
        self.assertFalse(passwordMatches(seedHash, "wrong-password"))
        self.assertFalse(passwordMatches("", "skilltrack-seed"))
