# DT Automation Code

Demo of automated code checks on GitHub.

## What runs

On pushes (except automation branches), pull requests and manual runs, the GitHub Actions workflow runs Ruff, Semgrep Community, Gitleaks and Trivy. View results and logs in the Actions tab. The checks job fails on a finding or scanner failure. The GitHub Actions service is proprietary; the scanners are open source.

On a push to main, Ruff also attempts to apply its safe Python fixes and create a pull request. This requires repository Actions settings to grant workflow write permissions and allow GitHub Actions to create pull requests. Review and merge manually. The default GitHub token does not trigger workflows for its generated pull requests; run checks manually on the proposed fix before merging, or configure an appropriate GitHub App token.

The scanner workflow does not run application-specific tests, create GitHub issues, or send separate email alerts. See the separate AI workflow below.

## Test

Push a Python file with an unused import to main. In Actions, open the latest Code review and security run. Ruff should flag the import; the autofix job should propose removing it if repository settings permit. For other languages Semgrep and Trivy coverage depends on their supported rules and detected files; Ruff applies only to Python.

This repository is public. Do not push confidential code or real credentials.

## AI review demo (OpenHands + OpenRouter)

1. Create an OpenRouter account and API key at https://openrouter.ai/settings/keys.
2. In GitHub, open Settings → Secrets and variables → Actions → New repository secret. Name it `OPENROUTER_API_KEY` and paste the key there. Never commit it or paste it in an issue.
3. Open Actions → AI review and proposed patch → Run workflow, or push application code to main.
4. Open the job logs for agent findings and download the `ai-proposed-fix` artifact. An empty patch means no tracked-file changes were made. New untracked files are not included.

The configured model is `qwen/qwen3-coder:free` via OpenRouter. Free capacity and model availability can change and requests can be rate-limited. Code and prompts are transmitted to OpenRouter and its upstream model provider. This workflow uses GitHub-hosted compute and is not fully self-hosted.

The AI workflow is a demo: it has not been validated with a real key. It can propose changes in a patch, but it does not create a pull request, guarantee test execution, or automatically merge changes. Review patches and run project-specific tests manually. GitHub's job token has read-only permissions, and repository checkout credentials are not persisted. Only run this on trusted code: an agent with shell access can read the model API key during execution.

## Local checks before push (GitHub Desktop)

These checks use the code in the commits being pushed, not uncommitted files. They run Ruff and tests in `tests/`. If no tests directory exists they report that no application tests ran. The cloud workflow runs additional Semgrep, Gitleaks and Trivy scans.

For macOS, clone this repository using GitHub Desktop. In GitHub Desktop, choose Repository → Open in Terminal, then run once:

```bash
python3 -m venv .venv
.venv/bin/python -m pip install -r requirements-local.txt
chmod +x .githooks/pre-push
git config --local core.hooksPath .githooks
```

Setting `core.hooksPath` replaces any other hooks path configured for this repository. Hooks are local to your clone and must be installed separately by each developer.

In GitHub Desktop, commit your changes and click Push origin. Git runs Ruff and pytest on a temporary copy of each commit being pushed. If a check fails, the push is blocked and its output appears in GitHub Desktop. Fix the problem, make a new commit, and push again. GitHub Desktop does not re-run tests automatically after a failure; retry the push.

To apply supported safe Python lint fixes locally before committing:

```bash
.venv/bin/python -m ruff check . --fix
.venv/bin/python -m pytest -q tests
```

Review the edits in GitHub Desktop before committing. Ruff does not fix arbitrary logic bugs. See the local AI section below for an optional repair tool.

For Windows Git Bash use `python -m venv .venv` and `.venv/Scripts/python.exe` in place of `.venv/bin/python`; use the same chmod and git config commands. Hooks can be bypassed with Git's no-verify option, so enforce required cloud checks on protected branches for team usage.

## Local AI bug fixing with Ollama

Run these commands on macOS after installing Ollama and the local checks above:

```bash
ollama pull qwen2.5-coder:7b
python3 -m venv .venv-aider
.venv-aider/bin/python -m pip install aider-chat
bash automation/local-ai-fix.sh
```

Aider runs Ruff and pytest, sends failures and relevant code to the selected local model, and can edit files to attempt a fix. It does not automatically commit or push. Review its edits and rerun the checks before committing in GitHub Desktop. This command is manual, not part of the pre-push hook. Its fixes are not guaranteed, and existing tests determine what failures are visible.

Ollama must be running at http://127.0.0.1:11434. To use another already-pulled model set `LOCAL_AI_MODEL`; for example `LOCAL_AI_MODEL=qwen2.5:14b bash automation/local-ai-fix.sh`. For an Ollama server on your trusted LAN, set `OLLAMA_API_BASE` to its address. Do not expose an unauthenticated Ollama port to the public internet.

The cloud AI workflow remains separate and still requires its own key; it is not needed for local repair.

### Use vLLM instead of Ollama

A running vLLM OpenAI-compatible server can be used with the same local repair command:

```bash
export LOCAL_AI_BACKEND=vllm
export VLLM_API_BASE=http://SERVER_IP:PORT/v1
export LOCAL_AI_MODEL='MODEL_ID_FROM_V1_MODELS'
# Set VLLM_API_KEY only if the server requires authentication.
bash automation/local-ai-fix.sh
```

Replace the example endpoint with the actual host and port. Query `/v1/models` to find the exact model ID. This sends repository content to the configured server. Do not commit API keys. Test the connection and review all AI edits; vLLM model capability and context limits determine results.
