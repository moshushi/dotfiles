"""
Парсеры JSON, Base64 и JWT-токенов (умеют читать напрямую из буфера обмена через paste()).
"""

import base64
import json


def j(raw: str | None = None):
    """Парсит JSON из строки или из буфера обмена, красиво печатает и возвращает объект.

    Примеры:
      j()            -> разобрать JSON из буфера обмена
      j('{"a": 1}')  -> разобрать переданную JSON-строку
    """
    source = paste() if raw is None else raw  # noqa: F821
    data = json.loads(source)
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
    raw = paste() if token is None else token  # noqa: F821
    parts = raw.strip().split(".")
    if len(parts) < 2:
        raise ValueError("Некорректный формат JWT (ожидается минимум 2 сегмента через точку)")
    _, payload_b64, *_ = parts
    pad = payload_b64 + "=" * (-len(payload_b64) % 4)
    payload = json.loads(base64.urlsafe_b64decode(pad).decode("utf-8"))
    print(json.dumps(payload, indent=2, ensure_ascii=False))
    return payload


globals().setdefault("CALC_HELPERS", []).extend([j, b64e, b64d, jwt])
