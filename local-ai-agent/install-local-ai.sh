#!/usr/bin/env bash
set -euo pipefail

MODEL_PRIMARY="${MODEL_PRIMARY:-qwen2.5-coder:14b}"
MODEL_SECONDARY="${MODEL_SECONDARY:-gpt-oss:20b}"

echo "== Local AI Agent installer =="
echo
echo "This installs:"
echo "  - Ollama local model runtime"
echo "  - Aider terminal file-editing agent"
echo "  - Primary model:   $MODEL_PRIMARY"
echo "  - Optional model:  $MODEL_SECONDARY"
echo

read -r -p "Continue? [y/N] " ans
case "$ans" in
  y|Y|yes|YES) ;;
  *) echo "Cancelled."; exit 0 ;;
esac

echo
echo "Installing base packages..."
sudo apt-get update
sudo apt-get install -y curl ca-certificates python3 python3-pip pipx git gnome-terminal zenity

echo
echo "Installing Ollama if needed..."
if ! command -v ollama >/dev/null 2>&1; then
  curl -fsSL https://ollama.com/install.sh | sh
else
  echo "Ollama already installed: $(command -v ollama)"
fi

echo
echo "Starting/enabling Ollama service if available..."
if command -v systemctl >/dev/null 2>&1; then
  sudo systemctl enable --now ollama || true
fi

echo
echo "Installing Aider with pipx if needed..."
pipx ensurepath || true
if ! command -v aider >/dev/null 2>&1; then
  pipx install aider-chat
else
  echo "Aider already installed: $(command -v aider)"
fi

export PATH="$HOME/.local/bin:$PATH"
export OLLAMA_API_BASE="${OLLAMA_API_BASE:-http://127.0.0.1:11434}"

echo
echo "Pulling primary model: $MODEL_PRIMARY"
ollama pull "$MODEL_PRIMARY"

echo
read -r -p "Also pull $MODEL_SECONDARY? It may be slower/larger. [y/N] " pull_secondary
case "$pull_secondary" in
  y|Y|yes|YES) ollama pull "$MODEL_SECONDARY" ;;
esac

echo
echo "Installed models:"
ollama list || true

echo
echo "Done. Launch 'Local AI Agent' from the app menu or run:"
echo "  $HOME/local-ai-agent/local-ai-agent.sh"
