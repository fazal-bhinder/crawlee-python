pip -q install uv; uv sync --all-extras > /tmp/i.log 2>&1
case $SHARD in
0) r=0; uv run ruff format --check --diff || r=1; uv run ruff check || r=1; uv run ty check 2>&1 | tail -30; exit $r;;
1) uv run pytest -q -n 4 tests/unit/request_loaders 2>&1 | tail -30;;
2) git checkout -q HEAD~1 -- src; uv run pytest -q tests/unit/request_loaders/test_requests_from_url.py 2>&1 | grep -E "^FAILED|passed|failed" | cut -c1-200;;
esac
