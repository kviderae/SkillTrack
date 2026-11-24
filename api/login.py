"""Check an email and password against app_user."""

from argon2 import PasswordHasher
from argon2.exceptions import InvalidHashError, VerificationError, VerifyMismatchError

from db import connect


def passwordMatches(passwordHash, password):
    """Return whether the typed password matches the stored Argon2id hash."""
    if not passwordHash:
        return False
    try:
        return PasswordHasher().verify(passwordHash, password)
    except (VerifyMismatchError, VerificationError, InvalidHashError):
        return False


def findUser(email, password):
    """Return the user id and role when the email and password match one row."""
    with connect() as database:
        row = database.execute(
            """
            SELECT user_id, role, password_hash
            FROM app_user
            WHERE email = %s
            """,
            (email,),
        ).fetchone()
    if row is None or not passwordMatches(row["password_hash"], password):
        return None
    return {"userID": str(row["user_id"]), "role": row["role"]}


def loginResult(body):
    """Return the status code and JSON for a login body."""
    email = body.get("email")
    password = body.get("password")
    if not isinstance(email, str) or not isinstance(password, str) or email == "" or password == "":
        return 400, {"error": "email and password are required"}
    found = findUser(email.strip().lower(), password)
    if found is None:
        return 401, {"error": "invalid email or password"}
    return 200, found
