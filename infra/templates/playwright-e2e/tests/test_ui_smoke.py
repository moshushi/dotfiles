import os
import re

from playwright.sync_api import Page, expect


def test_landing_page_smoke(page: Page) -> None:
    base_url = os.getenv("BASE_URL", "https://example.com")
    page.goto(base_url, wait_until="domcontentloaded")

    expect(page).to_have_title(re.compile(r".+"))
    expect(page.locator("h1").first).to_be_visible()
