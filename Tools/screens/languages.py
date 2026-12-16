"""The languages a capture runs in, read from the one list the app offers (`AppLanguageCatalog`, StrandCore), and
how the iOS app is put into one: `-AppleLanguages` / `-AppleLocale`, which is also what the app's own picker
writes (`AppLanguage.apply`); pseudo runs use Apple's double-length and accented pseudo-language arguments.
"""
from __future__ import annotations

import re
from dataclasses import dataclass

from . import routes

CATALOG = routes.ROOT / "Packages/StrandCore/Sources/StrandCore/AppLanguageCatalog.swift"
PSEUDO_IOS = "en-pseudo"
PSEUDO = (PSEUDO_IOS,)

# Region for -AppleLocale, so dates and numbers read as they would on a phone set to that language.
IOS_REGION = {"en": "US", "de": "DE", "es": "ES", "fr": "FR", "it": "IT", "pt-PT": "PT", "pl": "PL", "ru": "RU",
              "zh": "CN", "zh-Hant": "TW"}

# Apple's pseudo-language switches: every localized string doubled and accented, and a log line for each key
# missing from every table. Text that reaches the screen without these marks came from no table.
IOS_PSEUDO_ARGS = ["-NSDoubleLocalizedStrings", "YES", "-NSAccentuateLocalizedStrings", "YES",
                   "-NSShowNonLocalizedStrings", "YES"]

_ENTRY = re.compile(
    r'\.init\(tag:\s*"([^"]+)",\s*autonym:\s*"([^"]+)",\s*englishName:\s*"([^"]+)",\s*'
    r'(?:appleCatalogCode:\s*"([^"]*)",\s*)?'
    r'androidQualifier:\s*(?:"([^"]+)"|nil)\)', re.S)


@dataclass(frozen=True)
class Language:
    tag: str
    english: str
    apple_code: str


def offered(text: str | None = None) -> list[Language]:
    text = text if text is not None else CATALOG.read_text(encoding="utf-8")
    found = [Language(tag, english, apple or tag)
             for tag, _autonym, english, apple, _qualifier in _ENTRY.findall(text)]
    if not found:
        raise routes.RouteParseError(f"no languages found in {CATALOG}; the catalogue's shape changed")
    return found


def for_platform(platform: str, pseudo: bool = False) -> list[str]:
    """Language tags a capture on `platform` (only "ios" since the Android app was removed) runs in: every offered
    language, then the pseudo-language when asked."""
    if platform != "ios":
        raise ValueError(f"unknown platform {platform!r}: only ios is captured")
    langs = [l.tag for l in offered()]
    if pseudo:
        langs.append(PSEUDO_IOS)
    return langs


def resolve(spec: str, platform: str, pseudo: bool = False) -> list[str]:
    """`all`, or a space/comma separated list of tags, checked against what the platform offers."""
    allowed = for_platform(platform, pseudo=True)
    if spec in ("", "all"):
        return for_platform(platform, pseudo)
    langs = [s for s in re.split(r"[\s,]+", spec) if s]
    unknown = [l for l in langs if l not in allowed]
    if unknown:
        raise ValueError(f"languages {unknown} are not offered on {platform} (offered: {' '.join(allowed)})")
    if pseudo:
        if PSEUDO_IOS not in langs:
            langs.append(PSEUDO_IOS)
    return langs


def apple_code(tag: str) -> str:
    for l in offered():
        if l.tag == tag:
            return l.apple_code
    return tag


def ios_language_args(tag: str) -> list[str]:
    """Launch arguments that put the iOS app in one language (or the pseudo-language)."""
    if tag == PSEUDO_IOS:
        return ["-AppleLanguages", "(en)", "-AppleLocale", "en_US"] + IOS_PSEUDO_ARGS
    code = apple_code(tag)
    region = IOS_REGION.get(tag, "US")
    base = code.split("-")[0]
    return ["-AppleLanguages", f"({code})", "-AppleLocale", f"{base}_{region}"]
