# Neon Cyberpunk 2077 — Ghostty-only .zshrc
# This file is loaded INSTEAD of ~/.zshrc when Ghostty sets ZDOTDIR.
# It sources the user's original config, then layers the cyberpunk theme on top.
# Your ~/.zshrc and ~/.p10k.zsh are NEVER modified.

# ── Resolve neon-terminal root directory ────────────────────────
# ZDOTDIR points to config/zsh/zdotdir, so go up 3 levels
NEON_DIR="${ZDOTDIR%/config/zsh/zdotdir}"

# ── Reset ZDOTDIR so nested shells use normal config ────────────
unset ZDOTDIR

# ── Source user's original .zshrc ───────────────────────────────
# This loads Oh My Zsh, Powerlevel10k, all plugins, aliases, PATH, etc.
# The original ~/.p10k.zsh gets sourced too — we override it after.
if [[ -f "$HOME/.zshrc" ]]; then
  source "$HOME/.zshrc"
fi

# ── Override p10k with Cyberpunk theme ──────────────────────────
# Read which variant is active (default: V's Terminal)
local _neon_variant="v"
[[ -f "$NEON_DIR/.active-variant" ]] && _neon_variant=$(cat "$NEON_DIR/.active-variant")

case "$_neon_variant" in
  a) source "$NEON_DIR/config/zsh/.p10k-cyberpunk-arasaka.zsh" ;;
  *) source "$NEON_DIR/config/zsh/.p10k-cyberpunk.zsh" ;;
esac

# ── Cyberpunk extras ────────────────────────────────────────────
source "$NEON_DIR/config/zsh/cyberpunk-startup.zsh"
source "$NEON_DIR/config/zsh/cyberpunk-aliases.zsh"

# Uncomment for Claude Code status bar (experimental):
# NEON_STATUSBAR=1
# source "$NEON_DIR/config/zsh/cyberpunk-statusbar.zsh"

# ── Variant switcher ───────────────────────────────────────────
neon-variant() {
  case "${1:-}" in
    v|vterminal)
      echo "v" > "$NEON_DIR/.active-variant"
      source "$NEON_DIR/config/zsh/.p10k-cyberpunk.zsh"
      print -P "%F{49}Switched to V's Terminal%f"
      ;;
    a|arasaka)
      echo "a" > "$NEON_DIR/.active-variant"
      source "$NEON_DIR/config/zsh/.p10k-cyberpunk-arasaka.zsh"
      print -P "%F{49}Switched to Arasaka Corp%f"
      ;;
    *)
      echo "Usage: neon-variant [v|a]"
      echo "  v  V's Terminal (single-line, // separators)"
      echo "  a  Arasaka Corp (two-line, │ separators)"
      ;;
  esac
}

# ── Scanlines toggle ───────────────────────────────────────────
neon-scanlines() {
  local config="$HOME/.config/ghostty/config"
  if grep -q "^# custom-shader = shaders/scanlines.glsl" "$config"; then
    sed -i '' 's/^# custom-shader = shaders\/scanlines.glsl/custom-shader = shaders\/scanlines.glsl/' "$config"
    print -P "%F{49}Scanlines enabled%f — restart Ghostty to apply"
  elif grep -q "^custom-shader = shaders/scanlines.glsl" "$config"; then
    sed -i '' 's/^custom-shader = shaders\/scanlines.glsl/# custom-shader = shaders\/scanlines.glsl/' "$config"
    print -P "%F{226}Scanlines disabled%f — restart Ghostty to apply"
  else
    echo "custom-shader = shaders/scanlines.glsl" >> "$config"
    print -P "%F{49}Scanlines added and enabled%f — restart Ghostty to apply"
  fi
}
