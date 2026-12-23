"""The remembered password, with a keychain in memory."""

import json
import unittest
from unittest import mock

try:
    from keyring.errors import KeyringError, PasswordDeleteError

    from bluty_programmer import credentials
except ImportError as error:
    raise unittest.SkipTest(str(error)) from error

SERVER = "http://localhost:3000"


class CredentialsTest(unittest.TestCase):
    def setUp(self):
        self.stored = {}
        patch = mock.patch.object(credentials, "keyring", mock.Mock(
            get_password=lambda service, name: self.stored.get((service, name)),
            set_password=lambda service, name, value: self.stored.update({(service, name): value}),
            delete_password=self.delete))
        self.keyring = patch.start()
        self.addCleanup(patch.stop)

    def delete(self, service, name):
        if (service, name) not in self.stored:
            raise PasswordDeleteError("not found")
        del self.stored[service, name]

    def test_it_is_only_for_its_account_and_server(self):
        credentials.save(SERVER, "a@b.co", "secret")
        self.assertEqual(credentials.load(SERVER, "a@b.co"), "secret")
        self.assertEqual(credentials.load(SERVER, "other@b.co"), "")
        self.assertEqual(credentials.load("http://elsewhere", "a@b.co"), "")

    def test_another_account_replaces_it(self):
        credentials.save(SERVER, "a@b.co", "secret")
        credentials.save(SERVER, "c@d.co", "other")
        self.assertEqual(len(self.stored), 1)
        self.assertEqual(credentials.load(SERVER, "c@d.co"), "other")

    def test_forgetting_erases_it_and_can_be_repeated(self):
        credentials.save(SERVER, "a@b.co", "secret")
        credentials.forget(SERVER)
        credentials.forget(SERVER)
        self.assertEqual(self.stored, {})

    def test_a_keychain_that_fails(self):
        # On Windows keyring lets the system's own errors through.
        for error in (KeyringError("locked"), OSError(1312, "no logon session")):
            self.keyring.get_password = self.keyring.set_password = mock.Mock(side_effect=error)
            self.keyring.delete_password = self.keyring.set_password
            self.assertEqual(credentials.load(SERVER, "a@b.co"), "")
            with self.assertRaises(credentials.CredentialsError):
                credentials.save(SERVER, "a@b.co", "secret")
            with self.assertRaises(credentials.CredentialsError):
                credentials.forget(SERVER)

    def test_the_previous_entry_is_erased_before_storing_another(self):
        # Windows' keyring keeps a copy of the entry it overwrites.
        credentials.save(SERVER, "a@b.co", "secret")
        self.keyring.set_password = mock.Mock(side_effect=lambda *_: self.assertEqual(self.stored, {}))
        credentials.save(SERVER, "a@b.co", "secret")
        self.keyring.set_password.assert_not_called()
        credentials.save(SERVER, "a@b.co", "changed")
        self.keyring.set_password.assert_called_once()

    def test_an_entry_it_cannot_read_counts_as_none(self):
        for value in ("not json", json.dumps(["a"]), json.dumps({"email": "a@b.co", "password": 1})):
            self.stored[credentials.SERVICE, SERVER] = value
            self.assertEqual(credentials.load(SERVER, "a@b.co"), "")
