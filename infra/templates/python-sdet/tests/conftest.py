from collections.abc import Generator

import httpx
import pytest
from pydantic_settings import BaseSettings, SettingsConfigDict


class Settings(BaseSettings):
    model_config = SettingsConfigDict(env_file=".env", env_file_encoding="utf-8", extra="ignore")

    api_base_url: str = "https://httpbin.org"
    api_token: str = ""
    request_timeout: float = 10.0


@pytest.fixture(scope="session")
def settings() -> Settings:
    return Settings()


@pytest.fixture(scope="session")
def api_client(settings: Settings) -> Generator[httpx.Client, None, None]:
    headers = {"Accept": "application/json"}
    if settings.api_token:
        headers["Authorization"] = f"Bearer {settings.api_token}"

    with httpx.Client(
        base_url=settings.api_base_url,
        headers=headers,
        timeout=settings.request_timeout,
    ) as client:
        yield client
