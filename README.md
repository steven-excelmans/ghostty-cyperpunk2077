# Neon Cyberpunk 2077 Terminal Theme

A Cyberpunk 2077-inspired terminal theme for **Ghostty** on macOS with neon bloom shaders, custom prompt variants, and one-command install.

**Ghostty-only** — your iTerm2, Terminal.app, and `~/.zshrc` are never modified. The theme is isolated to Ghostty via `ZDOTDIR`.

<!-- TODO: Add screenshot -->

## Quick Install

```bash
git clone https://github.com/steven-excelmans/ghostty-cyperpunk2077.git
cd ghostty-cyperpunk2077
./install.sh
```

Then open **Ghostty** to see your new terminal.

## What's Included

- **Ghostty terminal config** — CP2077 color palette, no window decorations, background blur
- **Bloom shader** — GLSL neon glow effect on bright text (golden spiral sampling)
- **CRT scanlines shader** — Optional subtle scanline overlay with animated sweep
- **V's Terminal prompt** — Single-line, `//` separators, minimal and clean
- **Arasaka Corp prompt** — Two-line, `│` separators, box-drawing connectors, info-dense
- **Startup screen** — ASCII "CYBER" logo with welcome message
- **Claude Code status bar** — Git info + Claude context (experimental, opt-in)
- **Log highlighting** — `neon-log` function for colored ERROR/WARN/INFO/DEBUG/TRACE

## Prompt Variants

### V's Terminal (default)
```
~/projects/neon-api // main // clean
$
```
Single-line, minimal. Cyan paths, green/yellow/red git state.

### Arasaka Corp
```
╭─ ~/projects/neon-api │ main │ clean ─────────── 09:41 ─╮
╰─ ❯
```
Two-line with box-drawing frame. More info-dense, corporate feel.

Switch anytime:
```bash
neon-variant v    # V's Terminal
neon-variant a    # Arasaka Corp
```

## Configuration

### Toggle scanlines
```bash
neon-scanlines    # toggles on/off, restart Ghostty to apply
```

### Enable Claude Code status bar
Edit `config/zsh/zdotdir/.zshrc` in the repo and uncomment the status bar lines:
```bash
NEON_STATUSBAR=1
source "$NEON_DIR/config/zsh/cyberpunk-statusbar.zsh"
```

### Adjust bloom intensity
Edit `~/.config/ghostty/shaders/bloom.glsl` — change `0.2` in the last `color +=` line (lower = subtler, higher = stronger).

### Disable bloom entirely
Remove the `custom-shader` line from `~/.config/ghostty/config`.

## Color Palette

| Token     | Hex       | Usage              |
|-----------|-----------|--------------------|
| Accent    | `#FCF003` | Neon yellow        |
| Secondary | `#00F0FF` | Cyan               |
| Success   | `#00FFD0` | Teal green         |
| Danger    | `#FF003C` | Hot red            |
| Warning   | `#FF6B00` | Orange             |
| Text      | `#EDEDED` | Primary foreground |
| Muted     | `#8A8A8A` | Dim text           |
| Background| `#0C0C0C` | Terminal bg        |

## Uninstall

```bash
./install.sh uninstall
```

Restores your original `~/.config/ghostty/` from the backup created during install. Your `~/.zshrc` and `~/.p10k.zsh` are never touched.

## Requirements

- macOS
- [Homebrew](https://brew.sh) (installed automatically if missing)
- [Ghostty](https://ghostty.org) (installed via brew)
- [JetBrains Mono Nerd Font](https://www.nerdfonts.com) (installed via brew)
- Oh My Zsh + Powerlevel10k (installed if missing)

## Credits

- Bloom shader by [qwerasd205](https://gist.github.com/qwerasd205/c3da6c610c8ffe17d6d2d3cc7068f17f)
- Shaders from [0xhckr/ghostty-shaders](https://github.com/0xhckr/ghostty-shaders)
- Prompt framework: [romkatv/powerlevel10k](https://github.com/romkatv/powerlevel10k)
- Color palette inspired by Cyberpunk 2077 by CD Projekt Red

## License

MIT
