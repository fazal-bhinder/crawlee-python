pip -q install uv; uv sync --all-extras > /tmp/i.log 2>&1
if [ $SHARD = 0 ]; then r=0; uv run ruff format --check --diff || r=1; uv run ruff check || r=1; uv run ty check 2>&1 | tail -30; exit $r; fi
[ $SHARD = 1 ] && { uv run pytest -q -n 4 tests/unit/crawlers tests/unit/sessions 2>&1 | tail -12; exit; }
timeout 200 uv run playwright install --with-deps chromium firefox > /tmp/p.log 2>&1 || tail -5 /tmp/p.log
T=tests/integration/crawlers/_playwright/test_playwright_crawler.py
if [ $SHARD = 2 ]; then git checkout -q HEAD~1 -- src; echo OLD CODE; uv run pytest -q -n 2 $T -k cookie_header 2>&1 | grep -E "^FAILED|passed|failed" | cut -c1-250 || true; exit; fi
if [ $SHARD = 3 ]; then for i in 1 2 3; do uv run pytest -q -n 4 $T -k cookie 2>&1 | grep -E "^(FAILED|ERROR|E  )|passed|failed" | cut -c1-300; done; exit; fi
uv run --with pytest-split pytest -q -n 4 --splits 3 --group $((SHARD-3)) tests/integration/crawlers/_playwright tests/integration/crawlers/_adaptive_playwright tests/integration/crawlers/_http/test_http_crawler.py tests/integration/http_clients/test_httpx.py 2>&1 | grep -E "^(FAILED|ERROR)|passed|failed" | cut -c1-250 | tail -30
