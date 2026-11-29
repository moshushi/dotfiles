"""
Генераторы идентификаторов и криптостойких токенов для тестов и конфигов.
"""

import secrets
import uuid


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


globals().setdefault("CALC_HELPERS", []).extend([uid, pw])
