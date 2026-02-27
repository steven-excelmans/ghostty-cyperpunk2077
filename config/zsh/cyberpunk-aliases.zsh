# Neon Cyberpunk 2077 — Log Highlighting & Aliases
# Source this file from .zshrc

# Colorize log output: pipe any log through `neon-log`
# Usage: tail -f app.log | neon-log
neon-log() {
  sed -E \
    -e "s/(ERROR|FATAL)/$(printf '\033[38;2;255;0;60m')&$(printf '\033[0m')/g" \
    -e "s/WARN/$(printf '\033[38;2;255;107;0m')&$(printf '\033[0m')/g" \
    -e "s/INFO/$(printf '\033[38;2;0;240;255m')&$(printf '\033[0m')/g" \
    -e "s/DEBUG/$(printf '\033[38;2;138;138;138m')&$(printf '\033[0m')/g" \
    -e "s/TRACE/$(printf '\033[2m')&$(printf '\033[0m')/g"
}

# Docker compose logs with color
alias dcl='docker compose logs -f --tail=50 2>&1 | neon-log'

# Quick git status
alias gs='git status -sb'
alias gl='git log --oneline --graph --decorate -15'
