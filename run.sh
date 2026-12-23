pip install -q uv
uv sync --all-extras -q
uv run ruff format --check; uv run ruff check; uv run ty check
uv run pytest tests/unit/storages -q -n 4 2>&1 | tail -20
