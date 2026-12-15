# DT Automation Code

Demo of automated code checks on GitHub.

## What runs

On pushes (except automation branches), pull requests and manual runs, the GitHub Actions workflow runs Ruff, Semgrep Community, Gitleaks and Trivy. View results and logs in the Actions tab. The checks job fails on a finding or scanner failure. The GitHub Actions service is proprietary; the scanners are open source.

On a push to main, Ruff also attempts to apply its safe Python fixes and create a pull request. This requires repository Actions settings to grant workflow write permissions and allow GitHub Actions to create pull requests. Review and merge manually. The default GitHub token does not trigger workflows for its generated pull requests; run checks manually on the proposed fix before merging, or configure an appropriate GitHub App token.

The workflow does not run application-specific tests, create GitHub issues, send separate email alerts, or run an AI agent. AI review and general bug fixing require a separately configured model and runner. GitHub-hosted runners cannot reach an office LAN Ollama endpoint by default.

## Test

Push a Python file with an unused import to main. In Actions, open the latest Code review and security run. Ruff should flag the import; the autofix job should propose removing it if repository settings permit. For other languages Semgrep and Trivy coverage depends on their supported rules and detected files; Ruff applies only to Python.

This repository is public. Do not push confidential code or real credentials.
