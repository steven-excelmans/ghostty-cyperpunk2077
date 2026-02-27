#!/usr/bin/env bash
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
BACKUP_DIR="$HOME/.neon-terminal-backup-$(date +%Y%m%d%H%M%S)"
MARKER="# >>> neon-cyberpunk >>>"
MARKER_END="# <<< neon-cyberpunk <<<"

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
  echo ""

  # 1. Homebrew
  if ! command -v brew &>/dev/null; then
    log "Installing Homebrew..."
    /bin/bash -c "$(curl -fsSL https://raw.githubusercontent.com/Homebrew/install/HEAD/install.sh)"
  else
    ok "Homebrew found"
  fi

  # 2. Dependencies (Ghostty + Nerd Font)
  log "Installing dependencies (Ghostty + JetBrains Mono Nerd Font)..."
  brew bundle --file="$SCRIPT_DIR/Brewfile" --no-lock 2>/dev/null || {
    warn "Some brew packages may already be installed"
  }
  ok "Dependencies installed"

  # 3. Oh My Zsh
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

  # 5. Backup existing configs
  log "Backing up existing configs..."
  mkdir -p "$BACKUP_DIR"
  [ -f "$HOME/.p10k.zsh" ] && cp "$HOME/.p10k.zsh" "$BACKUP_DIR/.p10k.zsh" && ok "  Backed up ~/.p10k.zsh"
  [ -f "$HOME/.zshrc" ] && cp "$HOME/.zshrc" "$BACKUP_DIR/.zshrc" && ok "  Backed up ~/.zshrc"
  if [ -d "$HOME/.config/ghostty" ]; then
    cp -r "$HOME/.config/ghostty" "$BACKUP_DIR/ghostty"
    ok "  Backed up ~/.config/ghostty/"
  fi
  echo "$BACKUP_DIR" > "$HOME/.neon-terminal-latest-backup"
  ok "Backup saved to ${M}$BACKUP_DIR${N}"

  # 6. Ghostty config
  log "Installing Ghostty config..."
  mkdir -p "$HOME/.config/ghostty/themes"
  mkdir -p "$HOME/.config/ghostty/shaders"
  cp "$SCRIPT_DIR/config/ghostty/config" "$HOME/.config/ghostty/config"
  cp "$SCRIPT_DIR/config/ghostty/themes/neon-cyberpunk" "$HOME/.config/ghostty/themes/"
  cp "$SCRIPT_DIR/config/ghostty/shaders/"*.glsl "$HOME/.config/ghostty/shaders/"
  ok "Ghostty config installed"

  # 7. P10k theme (default: V's Terminal)
  log "Installing V's Terminal prompt theme..."
  cp "$SCRIPT_DIR/config/zsh/.p10k-cyberpunk.zsh" "$HOME/.p10k.zsh"
  ok "Prompt theme installed (V's Terminal)"

  # 8. Ensure ZSH_THEME is powerlevel10k
  if [ -f "$HOME/.zshrc" ]; then
    if ! grep -q 'ZSH_THEME="powerlevel10k/powerlevel10k"' "$HOME/.zshrc"; then
      # Try to replace existing ZSH_THEME line
      if grep -q '^ZSH_THEME=' "$HOME/.zshrc"; then
        sed -i '' 's/^ZSH_THEME=.*/ZSH_THEME="powerlevel10k\/powerlevel10k"/' "$HOME/.zshrc"
        ok "Updated ZSH_THEME to powerlevel10k"
      else
        warn "ZSH_THEME not found in .zshrc — add manually: ZSH_THEME=\"powerlevel10k/powerlevel10k\""
      fi
    else
      ok "ZSH_THEME already set to powerlevel10k"
    fi
  fi

  # 9. ZSH plugins (idempotent — only add if marker not present)
  log "Configuring ZSH plugins..."
  if ! grep -q "$MARKER" "$HOME/.zshrc" 2>/dev/null; then
    cat >> "$HOME/.zshrc" << ZSHEOF

$MARKER
# Neon Cyberpunk 2077 Terminal Theme
NEON_DIR="$SCRIPT_DIR"
source "\$NEON_DIR/config/zsh/cyberpunk-startup.zsh"
source "\$NEON_DIR/config/zsh/cyberpunk-aliases.zsh"
# Uncomment for Claude Code status bar (experimental):
# NEON_STATUSBAR=1
# source "\$NEON_DIR/config/zsh/cyberpunk-statusbar.zsh"

# Toggle between prompt variants:
neon-variant() {
  case "\${1:-}" in
    v|vterminal)
      cp "\$NEON_DIR/config/zsh/.p10k-cyberpunk.zsh" ~/.p10k.zsh
      source ~/.p10k.zsh
      echo -e "${G}Switched to V's Terminal${N}"
      ;;
    a|arasaka)
      cp "\$NEON_DIR/config/zsh/.p10k-cyberpunk-arasaka.zsh" ~/.p10k.zsh
      source ~/.p10k.zsh
      echo -e "${G}Switched to Arasaka Corp${N}"
      ;;
    *)
      echo "Usage: neon-variant [v|a]"
      echo "  v  V's Terminal (single-line, // separators)"
      echo "  a  Arasaka Corp (two-line, │ separators)"
      ;;
  esac
}

# Toggle scanlines shader on/off
neon-scanlines() {
  local config="\$HOME/.config/ghostty/config"
  if grep -q "^# custom-shader = shaders/scanlines.glsl" "\$config"; then
    sed -i '' 's/^# custom-shader = shaders\/scanlines.glsl/custom-shader = shaders\/scanlines.glsl/' "\$config"
    echo -e "${G}Scanlines enabled${N} — restart Ghostty to apply"
  elif grep -q "^custom-shader = shaders/scanlines.glsl" "\$config"; then
    sed -i '' 's/^custom-shader = shaders\/scanlines.glsl/# custom-shader = shaders\/scanlines.glsl/' "\$config"
    echo -e "${Y}Scanlines disabled${N} — restart Ghostty to apply"
  else
    echo "custom-shader = shaders/scanlines.glsl" >> "\$config"
    echo -e "${G}Scanlines added and enabled${N} — restart Ghostty to apply"
  fi
}
$MARKER_END
ZSHEOF
    ok "ZSH plugins configured"
  else
    ok "ZSH plugins already configured (skipped)"
  fi

  echo ""
  echo -e "${G}━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━${N}"
  ok "Installation complete!"
  echo -e "${G}━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━${N}"
  echo ""
  log "Backup:     ${M}$BACKUP_DIR${N}"
  log "Terminal:   Open ${Y}Ghostty${N} to see your new look"
  log "Variants:   ${Y}neon-variant v${N} or ${Y}neon-variant a${N}"
  log "Scanlines:  ${Y}neon-scanlines${N} to toggle"
  log "Uninstall:  ${M}$SCRIPT_DIR/install.sh uninstall${N}"
  echo ""
}

# ── Uninstall ───────────────────────────────────────────────────
uninstall() {
  log "Uninstalling Neon Cyberpunk 2077..."
  echo ""

  # Restore from latest backup
  local latest_backup=""
  if [ -f "$HOME/.neon-terminal-latest-backup" ]; then
    latest_backup=$(cat "$HOME/.neon-terminal-latest-backup")
  fi

  if [ -n "$latest_backup" ] && [ -d "$latest_backup" ]; then
    log "Restoring from backup: ${M}$latest_backup${N}"
    [ -f "$latest_backup/.p10k.zsh" ] && cp "$latest_backup/.p10k.zsh" "$HOME/.p10k.zsh" && ok "Restored ~/.p10k.zsh"
    [ -f "$latest_backup/.zshrc" ] && cp "$latest_backup/.zshrc" "$HOME/.zshrc" && ok "Restored ~/.zshrc"
    if [ -d "$latest_backup/ghostty" ]; then
      rm -rf "$HOME/.config/ghostty"
      cp -r "$latest_backup/ghostty" "$HOME/.config/ghostty"
      ok "Restored ~/.config/ghostty/"
    fi
  else
    warn "No backup found — removing neon configs only"
    rm -f "$HOME/.config/ghostty/themes/neon-cyberpunk"
    rm -f "$HOME/.config/ghostty/shaders/bloom.glsl"
    rm -f "$HOME/.config/ghostty/shaders/scanlines.glsl"

    # Remove neon block from .zshrc
    if [ -f "$HOME/.zshrc" ] && grep -q "$MARKER" "$HOME/.zshrc"; then
      sed -i '' "/$MARKER/,/$MARKER_END/d" "$HOME/.zshrc"
      ok "Removed neon-cyberpunk block from .zshrc"
    fi
  fi

  rm -f "$HOME/.neon-terminal-latest-backup"
  echo ""
  ok "Uninstall complete. Restart your terminal."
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
    echo "  install    Install theme (default)"
    echo "  uninstall  Remove theme and restore backup"
    ;;
esac
