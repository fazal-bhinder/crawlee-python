pip -q install uv; uv sync --all-extras > /tmp/i.log 2>&1
if [ $SHARD = 0 ]; then uv run ruff format --check --diff; uv run ruff check; uv run ty check 2>&1 | tail -20; exit; fi
timeout 150 uv run playwright install --with-deps chromium firefox > /tmp/p.log 2>&1 || tail -5 /tmp/p.log
timeout 150 uv run pytest -q -n 4 tests/integration/crawlers/_playwright/test_playwright_crawler.py -k cookie 2>&1 | tail -3
