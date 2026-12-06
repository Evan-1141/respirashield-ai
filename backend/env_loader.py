"""Minimal .env loader (standard library only).

Loads `backend/.env` and then the project-root `.env` into os.environ.
Variables already set in the real environment are never overridden.
Import this module before any module that reads configuration via os.getenv.
"""

import os
from pathlib import Path

_BACKEND_DIR = Path(__file__).resolve().parent
_CANDIDATES = (_BACKEND_DIR / '.env', _BACKEND_DIR.parent / '.env')


def _parse_line(line: str):
    line = line.strip()
    if not line or line.startswith('#') or '=' not in line:
        return None
    if line.startswith('export '):
        line = line[len('export '):]
    key, value = line.split('=', 1)
    key, value = key.strip(), value.strip()
    if len(value) >= 2 and value[0] == value[-1] and value[0] in ('"', "'"):
        value = value[1:-1]
    elif ' #' in value:
        value = value.split(' #', 1)[0].rstrip()
    return (key, value) if key else None


def load_env() -> None:
    for path in _CANDIDATES:
        if not path.is_file():
            continue
        for raw in path.read_text(encoding='utf-8-sig').splitlines():
            parsed = _parse_line(raw)
            if parsed:
                os.environ.setdefault(*parsed)


load_env()
