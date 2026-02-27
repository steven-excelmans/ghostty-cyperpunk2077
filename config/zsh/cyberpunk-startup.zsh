# Neon Cyberpunk 2077 — Terminal Startup Screen
# Source this file from .zshrc

# Only show on interactive shells, not in scripts or subshells
if [[ -o interactive ]] && [[ -z "$NEON_STARTUP_SHOWN" ]]; then
  export NEON_STARTUP_SHOWN=1

  print -P "%F{226}"
  cat << 'LOGO'
 ██████╗██╗   ██╗██████╗ ███████╗██████╗
██╔════╝╚██╗ ██╔╝██╔══██╗██╔════╝██╔══██╗
██║      ╚████╔╝ ██████╔╝█████╗  ██████╔╝
██║       ╚██╔╝  ██╔══██╗██╔══╝  ██╔══██╗
╚██████╗   ██║   ██████╔╝███████╗██║  ██║
 ╚═════╝   ╚═╝   ╚═════╝ ╚══════╝╚═╝  ╚═╝
LOGO
  print -P "%f"
  print ""
  print -P "%F{245}System initialized. Welcome, %n.%f"
  print -P "%F{245}$(date '+%Y-%m-%d %H:%M') // $(zsh --version | cut -d' ' -f1-2) // node $(node -v 2>/dev/null || echo 'n/a')%f"
  print ""
fi
