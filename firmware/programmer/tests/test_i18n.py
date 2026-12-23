import json
import re
import string
import tempfile
import unittest
from pathlib import Path

from bluty_programmer import i18n, settings

PACKAGE = Path(i18n.__file__).parent


def flat(messages, prefix=""):
    for key, value in messages.items():
        if isinstance(value, dict):
            yield from flat(value, f"{prefix}{key}.")
        else:
            yield prefix + key, value


def messages(language):
    return dict(flat(json.loads((PACKAGE / "messages" / f"{language}.json").read_text(encoding="utf-8"))))


class LanguageTest(unittest.TestCase):
    def setUp(self):
        self.addCleanup(i18n.use, i18n.DEFAULT)

    def test_english_unless_spanish_is_chosen(self):
        self.assertEqual(i18n.t("login.submit"), "Sign in")
        i18n.use("es")
        self.assertEqual(i18n.t("login.submit"), "Entrar")
        i18n.use("fr")
        self.assertEqual(i18n.t("login.submit"), "Sign in")

    def test_the_choice_is_remembered(self):
        with tempfile.TemporaryDirectory() as folder:
            path = Path(folder) / "settings.json"
            self.assertEqual(settings.load(path)["language"], "en")
            settings.save({"language": "es"}, path)
            self.assertEqual(settings.load(path)["language"], "es")
            path.write_text('{"language": "fr"}')
            self.assertEqual(settings.load(path)["language"], "en")

    def test_both_languages_say_the_same_things(self):
        english, spanish = messages("en"), messages("es")
        self.assertEqual(english.keys(), spanish.keys())
        for key in english:
            fields = [sorted(name for _, name, _, _ in string.Formatter().parse(text) if name)
                      for text in (english[key], spanish[key])]
            self.assertEqual(*fields, key)
            self.assertTrue(english[key].strip() and spanish[key].strip(), key)

    def test_every_text_the_program_asks_for_exists_and_none_is_left_over(self):
        source = "".join(path.read_text(encoding="utf-8") for path in PACKAGE.glob("*.py"))
        exact = set(re.findall(r'\bt\("([^"]+)"', source))
        starts = tuple(re.findall(r'\bt\(f"([^"{]+)\{', source))
        known = messages("en").keys()
        self.assertEqual(exact - known, set())
        self.assertEqual({key for key in known - exact if not key.startswith(starts)}, set())
        for start in starts:
            self.assertTrue(any(key.startswith(start) for key in known), start)

    def test_no_text_is_written_outside_the_messages(self):
        for path in PACKAGE.glob("*.py"):
            self.assertIsNone(re.search(r"[áéíóúñ¿¡]", path.read_text(encoding="utf-8")), path.name)


if __name__ == "__main__":
    unittest.main()
