#!/bin/sh
# Run a local Ollama-backed repair of failing checks. Review changes before committing.
set -eu
root=$(git rev-parse --show-toplevel)
cd "$root"
if [ ! -x .venv-aider/bin/aider ]; then
  echo "Install Aider first; see Local AI bug fixing in README.md." >&2
  exit 1
fi
if [ ! -x .venv/bin/python ]; then
  echo "Install the local test environment first; see README.md." >&2
  exit 1
fi
export OLLAMA_API_BASE="${OLLAMA_API_BASE:-http://127.0.0.1:11434}"
model="${LOCAL_AI_MODEL:-qwen2.5-coder:7b}"
echo "Using Ollama at $OLLAMA_API_BASE with $model"
echo "Aider will run the configured checks and may edit files. Review changes in GitHub Desktop."
exec .venv-aider/bin/aider \
  --model "ollama_chat/$model" \
  --no-auto-commits \
  --no-dirty-commits \
  --no-check-update \
  --no-analytics \
  --test-cmd '.venv/bin/python -m ruff check . && .venv/bin/python -m pytest -q tests' \
  --test
