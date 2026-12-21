#!/usr/bin/env python3
"""bump_formula.py: point Formula/factpull.rb at the newest factpull sdist on PyPI.

Reads https://pypi.org/pypi/factpull/json, picks the highest version that has
an sdist (pre-releases included, since Factpull is in alpha), and rewrites
the formula's `url` and `sha256` when they differ. Prints the version it set,
or nothing when the formula is already current. Needs `packaging`.
"""
from __future__ import annotations

import json
import re
import sys
import urllib.request
from pathlib import Path

from packaging.version import Version

NAME = "factpull"
FORMULA = Path(__file__).resolve().parents[1] / "Formula" / f"{NAME}.rb"


def newest_sdist(data: dict) -> tuple[str, str, str] | None:
    best = None
    for version, files in data["releases"].items():
        sdists = [f for f in files if f.get("packagetype") == "sdist" and not f.get("yanked")]
        if sdists and (best is None or Version(version) > Version(best[0])):
            best = (version, sdists[0]["url"], sdists[0]["digests"]["sha256"])
    return best


def main() -> int:
    with urllib.request.urlopen(f"https://pypi.org/pypi/{NAME}/json", timeout=30) as resp:
        data = json.load(resp)
    found = newest_sdist(data)
    if found is None:
        print("no sdist on PyPI", file=sys.stderr)
        return 1
    version, url, sha = found
    text = FORMULA.read_text()
    new = re.sub(r'^(\s*url ")[^"]+(")', rf"\g<1>{url}\g<2>", text, count=1, flags=re.M)
    new = re.sub(r'^(\s*sha256 ")[0-9a-f]+(")', rf"\g<1>{sha}\g<2>", new, count=1, flags=re.M)
    if new != text:
        FORMULA.write_text(new)
        print(version)
    return 0


if __name__ == "__main__":
    sys.exit(main())
