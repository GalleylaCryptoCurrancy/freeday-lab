#!/usr/bin/env bash
# Lone Wolf Bug Bounty - Codespaces setup
# Priority-6 tools first (verified working in the VM on 2 Dec 2026),
# then the fast scanners. Run once on Codespace creation.
# Needs: LLM API key in env (OPENAI_API_KEY / ANTHROPIC_API_KEY) for
# Strix / Shannon / PentestGPT agent mode. garak + PentestGPT legacy
# work offline with a local model (Ollama).
set -e
export DEBIAN_FRONTEND=noninteractive

echo "== system deps =="
sudo apt-get update -qq
sudo apt-get install -y -qq curl git wget unzip jq tmux htop nmap 2>&1 | tail -2

echo "== python tools (venv) =="
python3 -m venv ~/.venvs/bugbounty
~/.venvs/bugbounty/bin/pip install -q --upgrade pip
# garak 0.17.1 + PyRIT 1.2.1 + semgrep (versions verified 2 Dec 2026)
~/.venvs/bugbounty/bin/pip install -q "garak==0.17.1" "pyrit==1.2.1" "semgrep" "requests" "cryptography"
# PentestGPT 1.0.0 (commands: pentestgpt-legacy, pentestgpt-agent)
~/.venvs/bugbounty/bin/pip install -q "pentestgpt==1.0.0"

echo "== node tools =="
npm install -g promptfoo@0.126.0 2>&1 | tail -2

echo "== go tools =="
go install -v github.com/projectdiscovery/nuclei/v3/cmd/nuclei@latest 2>&1 | tail -2

echo "== strix + shannon (docker images, pulled on first use) =="
# Strix 1.8.0 - needs Docker + LLM key, see README
# Shannon 3.7.0 - needs Docker + BYOK, white-box only in OSS
# Pulling here would take a long time on first create; images are
# pulled lazily by their CLIs. Install CLIs instead:
pip install -q --user strix 2>/dev/null || echo "strix pip install skipped - use docker image usestrix/strix"

echo "== ollama (local LLM, optional, small models only) =="
curl -fsSL https://ollama.com/install.sh | sh 2>&1 | tail -2 || echo "ollama install failed - install manually"

echo "== done =="
~/.venvs/bugbounty/bin/python -c "import garak, pyrit; print('garak+pyrit ok')"
~/.venvs/bugbounty/bin/garak --version || true
promptfoo --version || true
nuclei -version || true
echo "Add your LLM key: export OPENAI_API_KEY=... (never commit it)"
