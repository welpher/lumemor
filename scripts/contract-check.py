#!/usr/bin/env python3
"""contract-check.py -- the OpenAPI contract and the server agree.

The contract and the handler code state the same three things, and this
check fails when they disagree:

  * a (status, code) pair a handler answers that no response documents;
  * an event the server publishes that the events catalog omits, or a
    catalogued event nothing ever publishes;
  * a media type the code serves that no response declares.

All three are read from the sources themselves -- the yaml on one side,
the Go call sites on the other -- so the check carries no maintenance
list. Prose is deliberately out of scope: descriptions that narrate
behaviour are reviewed, not grepped.

Usage:
    python3 scripts/contract-check.py [repo-root]
"""

from __future__ import annotations

import re
import subprocess
import sys
from pathlib import Path

STATUS = {
    "BadRequest": 400, "Unauthorized": 401, "Forbidden": 403, "NotFound": 404,
    "Conflict": 409, "Gone": 410, "UnprocessableEntity": 422,
    "TooManyRequests": 429, "RequestEntityTooLarge": 413,
    "InternalServerError": 500, "NotImplemented": 501,
    "ServiceUnavailable": 503,
}

PUBLISH_RE = re.compile(r'(?:\.Publish|publish\w*Event)\("([a-z_]+(?:\.[a-z_-]+)+)"')
WRITE_ERROR_RE = re.compile(r"writeError\(w, http\.Status(\w+), apigen\.(\w+)")
MIME_RE = re.compile(r'"(image/(?:avif|webp|jpeg))"')
EVENT_CATALOG_RE = re.compile(r"`([a-z_]+(?:\.[a-z_-]+)+)`")


def go_sources(root: Path) -> list[Path]:
    listed = subprocess.run(
        ["git", "ls-files", "server/internal", "*.go"],
        cwd=root, capture_output=True, text=True, check=True,
    ).stdout.split()
    return [root / f for f in listed if not f.endswith("_test.go")]


def code_facts(root: Path) -> tuple[set[str], set[tuple[int, str]], set[str]]:
    events: set[str] = set()
    pairs: set[tuple[int, str]] = set()
    mimes: set[str] = set()
    for path in go_sources(root):
        if "/gen/" in str(path):
            continue
        text = path.read_text(errors="ignore")
        events |= set(PUBLISH_RE.findall(text))
        for name, code in WRITE_ERROR_RE.findall(text):
            pairs.add((STATUS[name], code))
        mimes |= set(MIME_RE.findall(text))
    return events, pairs, mimes


def yaml_facts(yaml_path: Path) -> tuple[set[str], set[tuple[int, str]], set[str]]:
    text = yaml_path.read_text()
    # The events catalog lives in the getEvents operation's description.
    m = re.search(r"operationId: getEvents.*?(?=operationId:|\Z)", text, re.S)
    events = set(EVENT_CATALOG_RE.findall(m.group(0))) if m else set()
    # Response declarations: each 'NNN': block documents its pairs through
    # example bodies (`code: FOO`) and backticked prose codes.
    pairs: set[tuple[int, str]] = set()
    chunks = re.split(r"(?m)^        '(\d{3})':", text)
    for i in range(1, len(chunks), 2):
        status = int(chunks[i])
        body = chunks[i + 1]
        for code in re.findall(r"code: ([A-Z_]+)", body):
            pairs.add((status, code.replace("_", "")))
        for code in re.findall(r"`([A-Z][A-Z_]{4,})`", body):
            pairs.add((status, code.replace("_", "")))
    mimes = set(re.findall(r"(?m)^ {12,14}([a-z]+/[a-z0-9.+-]+):", text))
    return events, pairs, mimes


def main() -> int:
    root = Path(sys.argv[1]) if len(sys.argv) > 1 else Path(__file__).resolve().parents[1]
    if not (root / "openapi/lumemor.yaml").is_file():
        print(f"contract-check: no openapi/lumemor.yaml under {root}")
        return 1

    code_events, code_pairs, code_mimes = code_facts(root)
    yaml_events, yaml_pairs, yaml_mimes = yaml_facts(root / "openapi/lumemor.yaml")

    findings = [
        *(f"event published by the server but absent from the catalog: {name}"
          for name in sorted(code_events - yaml_events)),
        *(f"event catalogued but never published by the server: {name}"
          for name in sorted(yaml_events - code_events)),
        *(f"handler answers {status} {code} but no response documents that pair"
          for status, code in sorted(code_pairs - yaml_pairs)),
        *(f"code serves {mime} but no response declares that media type"
          for mime in sorted(code_mimes - yaml_mimes)),
    ]
    for line in findings:
        print(line)
    print(f"contract-check: {len(findings)} finding(s)")
    return 1 if findings else 0


if __name__ == "__main__":
    sys.exit(main())
