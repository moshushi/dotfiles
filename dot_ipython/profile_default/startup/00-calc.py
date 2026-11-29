"""
Скретчпад-калькулятор и DevOps/SDET хелперы для IPython.
Автоматически загружается при старте из ~/.ipython/profile_default/startup/00-calc.py.
Подробная интерактивная справка вызывается командой hh() (см. startup/99-help.py).
"""

import base64
import glob
import hashlib  # noqa: F401
import json
import math  # noqa: F401
import os
import re  # noqa: F401
import secrets
import shutil
import subprocess
import sys
import uuid
from datetime import datetime, timedelta, timezone  # noqa: F401
from pathlib import Path  # noqa: F401
from urllib.parse import parse_qs, quote, unquote, urlparse  # noqa: F401

from IPython.core.getipython import get_ipython

# ==============================================================================
# 1. ИНТЕГРАЦИЯ С ПРОЕКТОМ (.venv от uv и .env)
# ==============================================================================
venv_sites = glob.glob(os.path.join(os.getcwd(), ".venv", "lib", "python*", "site-packages"))
if venv_sites:
    site_dir, *_ = venv_sites
    if site_dir not in sys.path:
        sys.path.insert(0, site_dir)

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

# ==============================================================================
# 2. БУФЕР ОБМЕНА WAYLAND (wl-copy / OSC 52) И АВТОКОПИРОВАНИЕ
# ==============================================================================
AUTO_COPY = True
_HAS_WL_COPY = shutil.which("wl-copy") is not None
_HAS_WL_PASTE = shutil.which("wl-paste") is not None


def _to_clipboard(val) -> int:
    """Сериализует значение (dict/list -> JSON, остальное -> str) и отправляет в буфер."""
    text = json.dumps(val, indent=2, ensure_ascii=False) if isinstance(val, (dict, list)) else str(val)
    if _HAS_WL_COPY:
        subprocess.Popen(
            ["wl-copy"],
            stdin=subprocess.PIPE,
            stdout=subprocess.DEVNULL,
            stderr=subprocess.DEVNULL,
            start_new_session=True,
        ).communicate(input=text.encode("utf-8"))
    else:
        b64 = base64.b64encode(text.encode("utf-8")).decode("ascii")
        sys.stdout.write(f"\033]52;c;{b64}\a")
        sys.stdout.flush()
    return len(text)


def cp(val=None) -> None:
    """Копирует переданное значение (или последний результат Out[N]) в буфер обмена.

    Примеры:
      cp()             -> скопировать последний вычисленный результат
      cp({"ok": 1})    -> скопировать словарь как отформатированный JSON
    """
    if val is None:
        ip = get_ipython()
        res = ip.last_execution_result if ip else None
        val = res.result if res is not None else ""
    n = _to_clipboard(val)
    print(f"📋 В буфере ({n} симв.)")


def paste() -> str:
    """Возвращает текстовое содержимое системного буфера обмена Wayland.

    Пример:
      raw = paste()
    """
    if not _HAS_WL_PASTE:
        raise RuntimeError("Утилита wl-paste недоступна в этом окружении")
    return subprocess.run(["wl-paste", "-n"], capture_output=True, text=True).stdout


def autocopy() -> None:
    """Переключает режим автоматического копирования результатов (ВКЛ / ВЫКЛ).

    Пример:
      autocopy()
    """
    global AUTO_COPY
    AUTO_COPY = not AUTO_COPY
    print(f"🔄 Автокопирование результатов: {'ВКЛ' if AUTO_COPY else 'ВЫКЛ'}")


# ==============================================================================
# 3. ХЕЛПЕРЫ ДЛЯ DEVOPS И SDET
# ==============================================================================
def uid() -> str:
    """Генерирует случайный UUID4 в виде строки.

    Пример:
      uid() -> 'f47ac10b-58cc-4372-a567-0e02b2c3d479'
    """
    return str(uuid.uuid4())


def pw(n: int = 24) -> str:
    """Генерирует криптостойкий URL-safe пароль/токен.

    Примеры:
      pw()    -> токен на 24 байта (~32 символа)
      pw(32)  -> токен на 32 байта (~43 символа)
    """
    return secrets.token_urlsafe(n)


def now() -> str:
    """Возвращает текущее время в UTC в формате ISO-8601.

    Пример:
      now() -> '2026-11-29T19:20:00.123456+00:00'
    """
    return datetime.now(timezone.utc).isoformat()


def ts() -> int:
    """Возвращает текущий Unix timestamp в секундах.

    Пример:
      ts() -> 1795980000
    """
    return int(datetime.now(timezone.utc).timestamp())


def from_ts(val: int | float) -> str:
    """Переводит Unix timestamp (автоматически определяет сек или мс) в UTC и Local время.

    Примеры:
      from_ts(1795980000)
      from_ts(1795980000123)
    """
    sec = val / 1000.0 if val > 10**11 else float(val)
    dt_utc = datetime.fromtimestamp(sec, tz=timezone.utc)
    dt_loc = dt_utc.astimezone()
    return f"UTC: {dt_utc.strftime('%Y-%m-%d %H:%M:%S')} | Local: {dt_loc.strftime('%Y-%m-%d %H:%M:%S %Z')}"


def j(raw: str | None = None):
    """Парсит JSON из строки или из буфера обмена, красиво печатает и возвращает объект.

    Примеры:
      j()            -> разобрать JSON из буфера обмена
      j('{"a": 1}')  -> разобрать переданную JSON-строку
    """
    data = json.loads(paste() if raw is None else raw)
    print(json.dumps(data, indent=2, ensure_ascii=False))
    return data


def b64e(s: str | bytes) -> str:
    """Кодирует строку или байты в Base64.

    Пример:
      b64e("admin:secret") -> 'YWRtaW46c2VjcmV0'
    """
    raw = s.encode("utf-8") if isinstance(s, str) else s
    return base64.b64encode(raw).decode("utf-8")


def b64d(s: str) -> str:
    """Декодирует Base64-строку с автоматическим выравниванием символов '='.

    Пример:
      b64d("YWRtaW46c2VjcmV0") -> 'admin:secret'
    """
    pad = s + "=" * (-len(s) % 4)
    return base64.b64decode(pad).decode("utf-8", errors="replace")


def jwt(token: str | None = None) -> dict:
    """Декодирует payload JWT-токена (из аргумента или из буфера обмена) в JSON.

    Примеры:
      jwt()               -> разобрать JWT из буфера обмена
      jwt("eyJhbGci...")  -> разобрать переданный токен
    """
    raw = paste() if token is None else token
    parts = raw.strip().split(".")
    if len(parts) < 2:
        raise ValueError("Некорректный формат JWT (ожидается минимум 2 сегмента через точку)")
    _, payload_b64, *_ = parts
    pad = payload_b64 + "=" * (-len(payload_b64) % 4)
    payload = json.loads(base64.urlsafe_b64decode(pad).decode("utf-8"))
    print(json.dumps(payload, indent=2, ensure_ascii=False))
    return payload


def _auto_copy_hook(result) -> None:
    """Копирует результат вычисления (числа, строки, словари, списки) в буфер,
    игнорируя технические repr-объекты (модули, функции, классы) и bool."""
    if not AUTO_COPY or result.error_in_exec is not None or result.result is None:
        return
    val = result.result
    if isinstance(val, bool):
        return
    if isinstance(val, (int, float, str, dict, list, tuple)):
        _to_clipboard(val)


# Список экспортируемых хелперов (используется в 99-help.py для генерации справки)
CALC_HELPERS = [cp, paste, autocopy, uid, pw, now, ts, from_ts, j, b64e, b64d, jwt]

_ip = get_ipython()
if _ip is not None:
    existing = [cb.__name__ for cb in _ip.events.callbacks.get("post_run_cell", [])]
    if "_auto_copy_hook" not in existing:
        _ip.events.register("post_run_cell", _auto_copy_hook)
