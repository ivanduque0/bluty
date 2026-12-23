"""The program's texts: English by default, Spanish optional, as in the CMS."""

import json
from pathlib import Path

LANGUAGES = ("en", "es")
DEFAULT = "en"

_messages = {language: json.loads((Path(__file__).parent / "messages" / f"{language}.json").read_text(encoding="utf-8"))
             for language in LANGUAGES}
_language = DEFAULT


def use(language):
    global _language
    _language = language if language in LANGUAGES else DEFAULT


def current():
    return _language


def t(key, **values):
    """The text at `key` ("login.title") in the language in use."""
    text = _messages[_language]
    for part in key.split("."):
        text = text[part]
    return text.format(**values)
