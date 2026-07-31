#!/usr/bin/env bash
set -euo pipefail

if [[ -f backend/pyproject.toml ]]; then
  (
    cd backend
    if command -v uv >/dev/null 2>&1 && [[ -f uv.lock ]]; then
      uv sync --frozen
      uv run ruff check .
      uv run ruff format --check .
      uv run mypy src
      uv run pytest
    elif [[ -x .venv/bin/python ]]; then
      .venv/bin/python -m ruff check .
      .venv/bin/python -m ruff format --check .
      .venv/bin/python -m mypy src
      .venv/bin/python -m pytest
    else
      python3.12 -m pip install -e '.[dev]'
      python3.12 -m ruff check .
      python3.12 -m ruff format --check .
      python3.12 -m mypy src
      python3.12 -m pytest
    fi
  )
fi

if [[ -f frontend/package.json ]]; then
  (
    cd frontend
    npm ci
    npm run lint
    npm run typecheck --if-present
    npm test --if-present -- --runInBand
    npm run build
  )
fi

if [[ -f docker-compose.yml || -f compose.yml ]]; then
  docker compose config >/dev/null
fi
