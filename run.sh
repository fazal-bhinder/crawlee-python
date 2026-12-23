pip install -q uv
uv sync --all-extras -q
if [ $SHARD = 0 ]; then uv run ruff format --check --diff || true; uv run ruff check || true; uv run ty check || true; uv run pytest tests/unit/request_loaders -q -n 4 2>&1 | tail -40; timeout 60 uv run python docs/03_concepts/code_examples/request_loaders/rl_from_url_example.py | head -3 || true
else uv run playwright install --with-deps >/dev/null 2>&1; uv run pytest tests/unit --ignore tests/unit/request_loaders -q -n 4 2>&1 | tail -15; fi
