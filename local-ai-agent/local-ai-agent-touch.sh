#!/usr/bin/env bash
set -euo pipefail

TITLE="Local AI Agent"
CLI="$HOME/local-ai-agent/local-ai-agent.sh"
INSTALLER="$HOME/local-ai-agent/install-local-ai.sh"
MODEL="${LOCAL_AI_MODEL:-qwen2.5-coder:14b}"

term() {
  gnome-terminal --title="$1" -- bash -lc "$2; echo; read -r -p 'Press Enter to close...'"
}

ask() {
  zenity --entry --title="$TITLE" --text="$1" --entry-text="$2" --width=560
}

while true; do
  choice=$(zenity --list --title="$TITLE" --width=760 --height=520 \
    --column="Mode" --column="Description" \
    "Chat" "Terminal chat with local Ollama model" \
    "Edit Files" "Open Aider to create/edit files in a chosen folder" \
    "Command Helper" "Suggest one command and ask before running it" \
    "Explain Logs" "Summarize a log or text file" \
    "Install/Update" "Install Ollama, Aider, and local models" \
    "Model List" "Show installed Ollama models" \
    "Terminal Menu" "Open full keyboard menu") || exit 0

  case "$choice" in
    Chat)
      term "$TITLE Chat" "ollama run '$MODEL'"
      ;;
    "Edit Files")
      dir=$(ask "Folder/project to edit:" "$HOME") || continue
      term "$TITLE Edit Files" "cd '$dir' && export OLLAMA_API_BASE=http://127.0.0.1:11434 && export PATH=\$HOME/.local/bin:\$PATH && aider --model 'ollama_chat/$MODEL'"
      ;;
    "Command Helper")
      term "$TITLE Command Helper" "$CLI"
      ;;
    "Explain Logs")
      file=$(ask "Log/file to explain:" "$HOME/") || continue
      term "$TITLE Explain Logs" "tail -n 300 '$file' | ollama run '$MODEL' 'Explain this log. Identify likely cause and next diagnostic commands. Keep it practical and concise.'"
      ;;
    "Install/Update")
      term "$TITLE Installer" "$INSTALLER"
      ;;
    "Model List")
      term "$TITLE Models" "ollama list"
      ;;
    "Terminal Menu")
      gnome-terminal --title="$TITLE" -- "$CLI"
      ;;
  esac
done
