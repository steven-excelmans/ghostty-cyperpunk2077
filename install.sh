#!/usr/bin/env bash
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
BACKUP_DIR="$HOME/.neon-terminal-backup-$(date +%Y%m%d%H%M%S)"

# ── Colors ──────────────────────────────────────────────────────
C='\033[38;2;0;240;255m'    # cyan
Y='\033[38;2;252;240;3m'    # yellow
G='\033[38;2;0;255;208m'    # green
R='\033[38;2;255;0;60m'     # red
M='\033[38;2;138;138;138m'  # muted
N='\033[0m'                 # reset

log()  { echo -e "${C}[neon]${N} $1"; }
ok()   { echo -e "${G}[  ok]${N} $1"; }
warn() { echo -e "${Y}[warn]${N} $1"; }
err()  { echo -e "${R}[ err]${N} $1"; exit 1; }

# ── Install ─────────────────────────────────────────────────────
install() {
  echo ""
  echo -e "${Y}"
  cat << 'LOGO'
 ██████╗██╗   ██╗██████╗ ███████╗██████╗
██╔════╝╚██╗ ██╔╝██╔══██╗██╔════╝██╔══██╗
██║      ╚████╔╝ ██████╔╝█████╗  ██████╔╝
██║       ╚██╔╝  ██╔══██╗██╔══╝  ██╔══██╗
╚██████╗   ██║   ██████╔╝███████╗██║  ██║
 ╚═════╝   ╚═╝   ╚═════╝ ╚══════╝╚═╝  ╚═╝
LOGO
  echo -e "${N}"
  log "Installing Neon Cyberpunk 2077 Terminal Theme..."
  log "${M}Ghostty-only — your iTerm2/Terminal setup stays untouched${N}"
  echo ""

  # 1. Homebrew
  if ! command -v brew &>/dev/null; then
    log "Installing Homebrew..."
    /bin/bash -c "$(curl -fsSL https://raw.githubusercontent.com/Homebrew/install/HEAD/install.sh)"
  else
    ok "Homebrew found"
  fi

  # 2. Dependencies (Ghostty + Nerd Font)
  log "Installing dependencies..."
  local brew_failed=0
  brew install --cask ghostty 2>/dev/null && ok "Ghostty installed" || {
    if [ -d "/Applications/Ghostty.app" ]; then
      ok "Ghostty already installed"
    else
      warn "Ghostty install needs sudo — run manually: ${Y}brew install --cask ghostty${N}"
      brew_failed=1
    fi
  }
  brew install --cask font-jetbrains-mono-nerd-font 2>/dev/null && ok "JetBrains Mono Nerd Font installed" || {
    if fc-list 2>/dev/null | grep -qi "JetBrainsMono Nerd" || ls ~/Library/Fonts/*JetBrains*Nerd* &>/dev/null 2>&1; then
      ok "JetBrains Mono Nerd Font already installed"
    else
      warn "Font install may need sudo — run manually: ${Y}brew install --cask font-jetbrains-mono-nerd-font${N}"
      brew_failed=1
    fi
  }

  # 3. Oh My Zsh (needed for p10k)
  if [ ! -d "$HOME/.oh-my-zsh" ]; then
    log "Installing Oh My Zsh..."
    sh -c "$(curl -fsSL https://raw.github.com/ohmyzsh/ohmyzsh/master/tools/install.sh)" "" --unattended
  else
    ok "Oh My Zsh found"
  fi

  # 4. Powerlevel10k
  local p10k_dir="${ZSH_CUSTOM:-$HOME/.oh-my-zsh/custom}/themes/powerlevel10k"
  if [ ! -d "$p10k_dir" ]; then
    log "Installing Powerlevel10k..."
    git clone --depth=1 https://github.com/romkatv/powerlevel10k.git "$p10k_dir"
  else
    ok "Powerlevel10k found"
  fi

  # 5. Backup existing Ghostty config (only Ghostty — we don't touch anything else)
  if [ -d "$HOME/.config/ghostty" ]; then
    log "Backing up existing Ghostty config..."
    mkdir -p "$BACKUP_DIR"
    cp -r "$HOME/.config/ghostty" "$BACKUP_DIR/ghostty"
    echo "$BACKUP_DIR" > "$HOME/.neon-terminal-latest-backup"
    ok "Backup saved to ${M}$BACKUP_DIR${N}"
  fi

  # 6. Install Ghostty config + theme + shaders
  log "Installing Ghostty config..."
  mkdir -p "$HOME/.config/ghostty/themes"
  mkdir -p "$HOME/.config/ghostty/shaders"
  cp "$SCRIPT_DIR/config/ghostty/themes/neon-cyberpunk" "$HOME/.config/ghostty/themes/"
  cp "$SCRIPT_DIR/config/ghostty/shaders/"*.glsl "$HOME/.config/ghostty/shaders/"
  ok "Theme + shaders installed"

  # 7. Write Ghostty config with ZDOTDIR command
  # This is the key: Ghostty launches zsh with ZDOTDIR pointing to our config.
  # This means ONLY Ghostty gets the cyberpunk theme. iTerm2/Terminal are unaffected.
  local zdotdir="$SCRIPT_DIR/config/zsh/zdotdir"
  cat > "$HOME/.config/ghostty/config" << GHOSTTYEOF
# Neon Cyberpunk 2077 — Ghostty Configuration
# Cyberpunk theme is isolated to Ghostty via ZDOTDIR.
# Your ~/.zshrc and ~/.p10k.zsh are NOT modified.

# Launch zsh with cyberpunk ZDOTDIR (Ghostty-only isolation)
command = /bin/zsh -c "ZDOTDIR='${zdotdir}' exec /bin/zsh --login"

# Theme
theme = neon-cyberpunk

# Font
font-family = "JetBrainsMono Nerd Font"
font-size = 14
font-thicken = true

# Window
window-decoration = none
window-padding-x = 12
window-padding-y = 8
window-padding-color = extend

# Background
background-opacity = 0.95
background-blur = 20

# Cursor
cursor-style = block
cursor-style-blink = true

# Bloom shader (neon glow on bright text)
custom-shader = shaders/bloom.glsl
custom-shader-animation = true

# Uncomment below for CRT scanlines + sweep (stacks with bloom)
# custom-shader = shaders/scanlines.glsl
GHOSTTYEOF
  ok "Ghostty config installed with ZDOTDIR isolation"

  # Done!
  echo ""
  echo -e "${G}━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━${N}"
  ok "Installation complete!"
  echo -e "${G}━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━${N}"
  echo ""
  log "Open ${Y}Ghostty${N} to see your cyberpunk terminal"
  log "Your ${M}iTerm2/Terminal setup is unchanged${N}"
  echo ""
  log "In Ghostty:"
  log "  ${Y}neon-variant v${N}  V's Terminal (default)"
  log "  ${Y}neon-variant a${N}  Arasaka Corp"
  log "  ${Y}neon-scanlines${N}  Toggle CRT effect"
  echo ""
  log "Uninstall: ${M}$SCRIPT_DIR/install.sh uninstall${N}"

  if [ "$brew_failed" -eq 1 ]; then
    echo ""
    warn "Some brew packages need manual install (sudo required):"
    warn "  ${Y}brew install --cask ghostty${N}"
    warn "  ${Y}brew install --cask font-jetbrains-mono-nerd-font${N}"
  fi
  echo ""
}

# ── Uninstall ───────────────────────────────────────────────────
uninstall() {
  log "Uninstalling Neon Cyberpunk 2077..."
  echo ""

  # Restore Ghostty config from backup
  local latest_backup=""
  if [ -f "$HOME/.neon-terminal-latest-backup" ]; then
    latest_backup=$(cat "$HOME/.neon-terminal-latest-backup")
  fi

  if [ -n "$latest_backup" ] && [ -d "$latest_backup/ghostty" ]; then
    log "Restoring Ghostty config from backup..."
    rm -rf "$HOME/.config/ghostty"
    cp -r "$latest_backup/ghostty" "$HOME/.config/ghostty"
    ok "Restored ~/.config/ghostty/"
  else
    warn "No backup found — removing neon configs only"
    rm -f "$HOME/.config/ghostty/config"
    rm -f "$HOME/.config/ghostty/themes/neon-cyberpunk"
    rm -f "$HOME/.config/ghostty/shaders/bloom.glsl"
    rm -f "$HOME/.config/ghostty/shaders/scanlines.glsl"
  fi

  # Clean up variant state
  rm -f "$SCRIPT_DIR/.active-variant"
  rm -f "$HOME/.neon-terminal-latest-backup"

  echo ""
  ok "Uninstall complete. Restart Ghostty."
  log "${M}Your iTerm2/Terminal was never modified.${N}"
}

# ── Main ────────────────────────────────────────────────────────
case "${1:-install}" in
  install)   install ;;
  uninstall) uninstall ;;
  *)
    echo -e "${C}Neon Cyberpunk 2077 Terminal Theme${N}"
    echo ""
    echo "Usage: $0 [install|uninstall]"
    echo ""
    echo "  install    Install theme for Ghostty only (default)"
    echo "  uninstall  Remove theme and restore Ghostty backup"
    ;;
esac
