# Neon Cyberpunk 2077 — Claude Code Status Bar
# Source this file from .zshrc
# Renders a status line using precmd hook
#
# Enable with: NEON_STATUSBAR=1 (set before sourcing)

_neon_statusbar_precmd() {
  local git_branch git_status state_color

  # Get git info
  git_branch=$(git symbolic-ref --short HEAD 2>/dev/null)
  if [[ -n "$git_branch" ]]; then
    if [[ -f "$(git rev-parse --git-dir 2>/dev/null)/MERGE_HEAD" ]]; then
      state_color="\033[38;2;255;0;60m"
      git_status="MERGING"
    elif [[ -n "$(git status --porcelain 2>/dev/null)" ]]; then
      state_color="\033[38;2;252;240;3m"
      local added=$(git diff --cached --numstat 2>/dev/null | wc -l | tr -d ' ')
      local modified=$(git diff --numstat 2>/dev/null | wc -l | tr -d ' ')
      git_status="+${added} ~${modified}"
    else
      state_color="\033[38;2;0;255;208m"
      git_status="clean"
    fi
  fi

  local cyan="\033[38;2;0;240;255m"
  local muted="\033[38;2;138;138;138m"
  local reset="\033[0m"
  local sep="${muted}❯${reset}"
  local sep_r="${muted}❮${reset}"

  # Build left side
  local dir="${cyan}$(print -P '%~')${reset}"
  local left=" ${dir}"
  if [[ -n "$git_branch" ]]; then
    left="${left} ${sep} ${state_color}${git_branch}${reset} ${sep} ${state_color}${git_status}${reset}"
  fi

  # Build right side (Claude Code info — reads env vars if available)
  local ctx_val="${CLAUDE_CONTEXT_PCT:-"--"}"
  local cost_val="${CLAUDE_COST:-"--"}"
  local model_val="${CLAUDE_MODEL:-"Opus 4.6"}"
  local right="${muted}Ctx: ${ctx_val}%${reset} ${sep_r} ${muted}\$${cost_val}${reset} ${sep_r} ${muted}${model_val}${reset} "

  # Print: dim separator line
  local cols=${COLUMNS:-80}
  printf '\033[38;2;40;40;40m%*s\033[0m\n' "$cols" '' | tr ' ' '─'
  # Print status bar content
  printf '%b%*b%b\n' "$left" "$((cols - 30))" "" "$right"
}

if [[ "$NEON_STATUSBAR" == "1" ]]; then
  autoload -Uz add-zsh-hook
  add-zsh-hook precmd _neon_statusbar_precmd
fi
