#!/usr/bin/env bash
set -euo pipefail

MODEL="${LOCAL_AI_MODEL:-qwen2.5-coder:14b}"
export OLLAMA_API_BASE="${OLLAMA_API_BASE:-http://127.0.0.1:11434}"
export PATH="$HOME/.local/bin:$PATH"

pause() {
  echo
  read -r -p "Press Enter to return..."
}

need() {
  command -v "$1" >/dev/null 2>&1
}

term_run() {
  local title="$1"
  shift
  gnome-terminal --title="$title" -- bash -lc "$*; echo; read -r -p 'Press Enter to close...'"
}

ensure_ollama() {
  if ! need ollama; then
    echo "Ollama is not installed. Run Install Local AI first."
    pause
    return 1
  fi
  if ! curl -fsS "$OLLAMA_API_BASE/api/tags" >/dev/null 2>&1; then
    echo "Ollama server is not responding. Trying to start it..."
    if command -v systemctl >/dev/null 2>&1; then
      sudo systemctl start ollama || true
      sleep 2
    fi
  fi
}

install_ai() {
  "$HOME/local-ai-agent/install-local-ai.sh"
  pause
}

chat_terminal() {
  ensure_ollama || return
  ollama run "$MODEL"
}

edit_files() {
  ensure_ollama || return
  if ! need aider; then
    echo "Aider is not installed. Run Install Local AI first."
    pause
    return
  fi
  local dir
  read -r -e -p "Directory/project to edit: " -i "$HOME" dir
  if [ ! -d "$dir" ]; then
    echo "Not a directory: $dir"
    pause
    return
  fi
  cd "$dir"
  echo
  echo "Aider will edit files inside: $dir"
  echo "Model: ollama_chat/$MODEL"
  echo
  echo "Inside aider:"
  echo "  /add FILE      add a file"
  echo "  /drop FILE     remove file from context"
  echo "  /undo          undo last AI change"
  echo "  /help          help"
  echo
  aider --model "ollama_chat/$MODEL"
}

command_helper() {
  ensure_ollama || return
  local goal prompt cmd
  echo "Describe what you want to do. The AI will suggest ONE shell command."
  read -r -p "Goal: " goal
  prompt="You are a Linux field technician assistant. Suggest exactly one safe shell command for this goal. Do not include markdown. Do not use destructive commands. Ask for sudo only if necessary. Goal: $goal"
  cmd="$(ollama run "$MODEL" "$prompt" | sed -n '1p')"
  echo
  echo "Suggested command:"
  echo "  $cmd"
  echo
  read -r -p "Run it? [y/N] " ans
  case "$ans" in
    y|Y|yes|YES) bash -lc "$cmd" ;;
    *) echo "Not run." ;;
  esac
  pause
}

explain_logs() {
  ensure_ollama || return
  local file
  read -r -e -p "Log/file to explain: " -i "$HOME/" file
  if [ ! -f "$file" ]; then
    echo "Not a file: $file"
    pause
    return
  fi
  local tmp
  tmp="$(mktemp)"
  tail -n 300 "$file" > "$tmp"
  ollama run "$MODEL" "Explain this log. Identify likely cause and next diagnostic commands. Keep it practical and concise: $(cat "$tmp")"
  rm -f "$tmp"
  pause
}

model_menu() {
  echo "Installed Ollama models:"
  ollama list || true
  echo
  read -r -p "Model to use [$MODEL]: " new_model
  if [ -n "$new_model" ]; then
    export LOCAL_AI_MODEL="$new_model"
    MODEL="$new_model"
  fi
}

main_menu() {
  while true; do
    clear
    cat <<EOF
Local AI Agent
==============
Model: $MODEL

1) Chat in terminal
2) Edit/create files in a folder with Aider
3) Command helper, asks before running
4) Explain logs/files
5) Change model
6) Install/update local AI
7) Ollama model list
Q) Quit

EOF
    read -r -p "Choose: " choice
    case "$choice" in
      1) chat_terminal ;;
      2) edit_files ;;
      3) command_helper ;;
      4) explain_logs ;;
      5) model_menu ;;
      6) install_ai ;;
      7) ollama list; pause ;;
      q|Q) exit 0 ;;
    esac
  done
}

main_menu
