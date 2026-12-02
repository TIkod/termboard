#!/usr/bin/env bash
# termboard installer
#   from a clone:   ./install.sh
#   one-liner:      curl -fsSL https://raw.githubusercontent.com/TIkod/termboard/main/install.sh | bash
set -eu

REPO="${TERMBOARD_REPO:-TIkod/termboard}"
BRANCH="${TERMBOARD_BRANCH:-main}"
BIN_DIR="${TERMBOARD_BIN:-$HOME/.local/bin}"
CONF_DIR="${XDG_CONFIG_HOME:-$HOME/.config}/termboard"

if [ -t 1 ]; then _b=$'\033[1;38;5;75m' _r=$'\033[1;31m' _0=$'\033[0m'; else _b="" _r="" _0=""; fi
say() { printf '  %s›%s %s\n' "$_b" "$_0" "$*"; }
die() { printf '  %s✗%s %s\n' "$_r" "$_0" "$*" >&2; exit 1; }

# Local mode when run from a checkout, otherwise download from GitHub.
SRC=""
if [ -n "${BASH_SOURCE[0]:-}" ] && [ -f "${BASH_SOURCE[0]}" ]; then
  SRC="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
  [ -f "$SRC/termboard" ] || SRC=""
fi
fetch() {
  if [ -n "$SRC" ]; then cat "$SRC/$1"
  elif command -v curl >/dev/null 2>&1; then curl -fsSL "https://raw.githubusercontent.com/$REPO/$BRANCH/$1"
  elif command -v wget >/dev/null 2>&1; then wget -qO- "https://raw.githubusercontent.com/$REPO/$BRANCH/$1"
  else die "curl or wget is required"; fi
}

echo
say "Installing termboard"
mkdir -p "$BIN_DIR" "$CONF_DIR"

tmp="$(mktemp)"
fetch termboard > "$tmp" || die "could not download termboard"
head -1 "$tmp" | grep -q '^#!/usr/bin/env bash' || die "downloaded file does not look like termboard"
mv "$tmp" "$BIN_DIR/termboard"
chmod +x "$BIN_DIR/termboard"
say "script  → $BIN_DIR/termboard"

if [ -f "$CONF_DIR/config.sh" ]; then
  say "config  → $CONF_DIR/config.sh (kept your existing one)"
else
  fetch config.example.sh > "$CONF_DIR/config.sh" || die "could not download config"
  # Start with the user's login as the logo text.
  name="$(id -un | tr '[:lower:]' '[:upper:]' | tr -cd 'A-Z0-9-_.')"
  [ -n "$name" ] && sed "s/^LOGO_TEXT=\"HELLO\"/LOGO_TEXT=\"$name\"/" "$CONF_DIR/config.sh" > "$CONF_DIR/config.sh.tmp" \
    && mv "$CONF_DIR/config.sh.tmp" "$CONF_DIR/config.sh"
  say "config  → $CONF_DIR/config.sh"
fi

# Shell integration between markers, so re-installs and uninstall are clean.
hook() {   # hook <rc file> <shell>
  local rc="$1" sh="$2" bin
  bin="$BIN_DIR/termboard"
  case "$bin" in "$HOME"/*) bin="\$HOME${bin#"$HOME"}" ;; esac
  if [ -f "$rc" ] && grep -qF "# >>> termboard >>>" "$rc"; then
    say "$sh     → already set up in $rc"
    return
  fi
  {
    echo ""
    echo "# >>> termboard >>>"
    echo "[ -x \"$bin\" ] && eval \"\$(\"$bin\" init $sh)\""
    echo "# <<< termboard <<<"
  } >> "$rc"
  say "$sh     → $rc"
}

hooked=0
[ -f "$HOME/.bashrc" ] && { hook "$HOME/.bashrc" bash; hooked=1; }
[ -f "$HOME/.zshrc" ]  && { hook "$HOME/.zshrc" zsh; hooked=1; }
if [ "$hooked" -eq 0 ]; then
  case "${SHELL:-}" in
    */zsh) hook "$HOME/.zshrc" zsh ;;
    *)     hook "$HOME/.bashrc" bash ;;
  esac
fi
# macOS Terminal and Git Bash on Windows open login shells that read
# ~/.bash_profile; make sure it reaches termboard too.
case "$(uname -s)" in
  Darwin|MINGW*|MSYS*|CYGWIN*)
    if [ -f "$HOME/.bash_profile" ] && ! grep -q 'bashrc' "$HOME/.bash_profile"; then
      hook "$HOME/.bash_profile" bash
    fi ;;
esac

echo
say "Done! Open a new terminal, or run:  exec \$SHELL"
say "Customize:  termboard edit      Help:  termboard help"
case ":$PATH:" in
  *":$BIN_DIR:"*) ;;
  *) say "Tip: add $BIN_DIR to PATH to run 'termboard' directly." ;;
esac
echo
