FROM terminal-ide-base:latest

ENV PLAYWRIGHT_BROWSERS_PATH=/ms-playwright

# Устанавливаем системные зависимости и браузеры Chromium/Firefox через uvx playwright
RUN uvx --from playwright playwright install-deps chromium firefox && \
    uvx --from playwright playwright install chromium firefox && \
    rm -rf /var/lib/apt/lists/*

