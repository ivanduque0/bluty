"""The remembered password, in the computer's keychain (macOS Keychain, Windows Credential Manager).

Never in a file: it can read the boards' secrets. One entry per server, so it's never offered to another one.
"""

import json

import keyring

SERVICE = "bluty-programmer"

# `except Exception` below: besides its own errors, keyring lets the system's through (pywintypes.error on Windows),
# and a keychain that fails must never keep anyone from signing in.


class CredentialsError(Exception):
    pass


def _entry(server):
    try:
        entry = json.loads(keyring.get_password(SERVICE, server) or "{}")
    except Exception:
        return {}
    return entry if isinstance(entry, dict) else {}


def load(server, email):
    """That account's password, or "" when there's none or the keychain can't be read."""
    entry = _entry(server)
    password = entry.get("password")
    return password if entry.get("email") == email and isinstance(password, str) else ""


def save(server, email, password):
    if load(server, email) == password:
        return
    forget(server)  # on Windows, keyring keeps a copy of an entry it overwrites
    try:
        keyring.set_password(SERVICE, server, json.dumps({"email": email, "password": password}))
    except Exception as error:
        raise CredentialsError(str(error)) from error


def forget(server):
    try:
        if keyring.get_password(SERVICE, server) is not None:
            keyring.delete_password(SERVICE, server)
    except Exception as error:
        raise CredentialsError(str(error)) from error
