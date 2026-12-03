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

echo "== python tools (separate venvs - garak and PyRIT conflict in one venv) =="
# garak and PyRIT 1.2.1 have conflicting dependencies if installed together
# (pip ResolutionImpossible, seen in Codespace 4 Dec 2026). In the VM they
# were verified working in separate venvs, so do the same here.
python3 -m venv ~/.venvs/garak
~/.venvs/garak/bin/pip install -q --upgrade pip
~/.venvs/garak/bin/pip install -q "garak==0.17.1"
python3 -m venv ~/.venvs/pyrit
~/.venvs/pyrit/bin/pip install -q --upgrade pip
~/.venvs/pyrit/bin/pip install -q "pyrit==1.2.1"
python3 -m venv ~/.venvs/bugbounty
~/.venvs/bugbounty/bin/pip install -q --upgrade pip
~/.venvs/bugbounty/bin/pip install -q "semgrep" "requests" "cryptography"
# PentestGPT 1.0.0 is NOT on PyPI (PyPI only has 0.8.0, seen in Codespace
# 4 Dec 2026). Install editable from the repo, same as in the VM
# (verified 2 Dec 2026, commands: pentestgpt-legacy, pentestgpt-agent).
if [ ! -d ~/repos/PentestGPT ]; then
  mkdir -p ~/repos
  git clone -q https://github.com/GreyDGL/PentestGPT.git ~/repos/PentestGPT
fi
~/.venvs/bugbounty/bin/pip install -q -e ~/repos/PentestGPT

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
~/.venvs/garak/bin/python -c "import garak; print('garak ok')"
~/.venvs/pyrit/bin/python -c "import pyrit; print('pyrit ok')"
~/.venvs/garak/bin/garak --version || true
promptfoo --version || true
nuclei -version || true
echo "Add your LLM key: export OPENAI_API_KEY=... (never commit it)"
