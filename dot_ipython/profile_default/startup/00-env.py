"""
Базовая инициализация IPython:
  - импорт часто используемых модулей стандартной библиотеки;
  - автоподхват `.venv` (uv) и `.env` из текущей папки проекта;
  - создание реестра `CALC_HELPERS` для автогенерации справки в `99-help.py`.
"""

import base64  # noqa: F401
import glob
import hashlib  # noqa: F401
import json  # noqa: F401
import math  # noqa: F401
import os
import re  # noqa: F401
import secrets  # noqa: F401
import shutil  # noqa: F401
import subprocess  # noqa: F401
import sys
import uuid  # noqa: F401
from datetime import datetime, timedelta, timezone  # noqa: F401
from pathlib import Path  # noqa: F401
from urllib.parse import parse_qs, quote, unquote, urlparse  # noqa: F401

# Общий список хелперов (каждый модуль 01..04 добавляет сюда свои функции)
CALC_HELPERS: list = []

# 1. Подхват локального виртуального окружения (.venv от uv)
venv_sites = glob.glob(os.path.join(os.getcwd(), ".venv", "lib", "python*", "site-packages"))
if venv_sites:
    site_dir, *_ = venv_sites
    if site_dir not in sys.path:
        sys.path.insert(0, site_dir)

# 2. Подхват переменных окружения из .env текущей директории
env_file = os.path.join(os.getcwd(), ".env")
if os.path.isfile(env_file):
    with open(env_file, encoding="utf-8") as f:
        for raw_line in f:
            line = raw_line.strip()
            if not line or line.startswith("#"):
                continue
            if line.startswith("export "):
                line = line[7:].strip()
            if "=" in line:
                k, v = line.split("=", 1)
                v = v.strip()
                if (v.startswith('"') and v.endswith('"')) or (v.startswith("'") and v.endswith("'")):
                    v = v[1:-1]
                elif " #" in v:
                    v, _ = v.split(" #", 1)
                    v = v.strip()
                os.environ.setdefault(k.strip(), v)
