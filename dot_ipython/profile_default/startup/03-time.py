"""
Утилиты для работы со временем, ISO-датами и Unix-таймстампами (секунды / миллисекунды).
"""

from datetime import datetime, timezone


def now() -> str:
    """Возвращает текущее время в UTC в формате ISO-8601.

    Пример:
      now() -> '2026-11-29T19:40:00.123456+00:00'
    """
    return datetime.now(timezone.utc).isoformat()


def ts() -> int:
    """Возвращает текущий Unix timestamp в секундах.

    Пример:
      ts() -> 1795981200
    """
    return int(datetime.now(timezone.utc).timestamp())


def from_ts(val: int | float) -> str:
    """Переводит Unix timestamp (автоматически определяет сек или мс) в UTC и Local время.

    Примеры:
      from_ts(1795981200)
      from_ts(1795981200123)
    """
    sec = val / 1000.0 if val > 10**11 else float(val)
    dt_utc = datetime.fromtimestamp(sec, tz=timezone.utc)
    dt_loc = dt_utc.astimezone()
    return f"UTC: {dt_utc.strftime('%Y-%m-%d %H:%M:%S')} | Local: {dt_loc.strftime('%Y-%m-%d %H:%M:%S %Z')}"


globals().setdefault("CALC_HELPERS", []).extend([now, ts, from_ts])
