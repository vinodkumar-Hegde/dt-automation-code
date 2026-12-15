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
