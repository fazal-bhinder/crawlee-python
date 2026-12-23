pip install -q uv
uv sync --all-extras -q
if [ $SHARD = 1 ]; then uv run ruff format --check; uv run ruff check; uv run ty check; fi
uv run playwright install --with-deps chromium firefox >/dev/null 2>&1
if [ $SHARD = 0 ]; then git fetch -q --depth 2 origin cookie-header; git checkout -q FETCH_HEAD~1 -- src; git diff --cached --stat; fi
uv run pytest tests/integration/crawlers/_playwright -n 4 -q -k cookie 2>&1 | grep -v "^  \|DEBUG\|INFO" | tail -40 || true
