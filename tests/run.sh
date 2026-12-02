#!/usr/bin/env bash
# Smoke tests for termboard.   Usage: tests/run.sh [bash-binary]
# Runs everything in a throwaway HOME, never touches your real config or lists.
# shellcheck disable=SC2016  # single-quoted snippets run in a child shell on purpose
set -u

BASH_BIN="${1:-bash}"
ROOT="$(cd "$(dirname "$0")/.." && pwd)"
T="$(mktemp -d)"
trap 'rm -rf "$T"' EXIT

export HOME="$T/home" TERMBOARD_CONFIG="$T/config.sh" TERMBOARD_DATA="$T/data" COLUMNS=120 NO_COLOR=1
mkdir -p "$HOME"
unset XDG_CONFIG_HOME XDG_DATA_HOME

tb() { "$BASH_BIN" "$ROOT/termboard" "$@"; }
strip() { sed $'s/\033\\[[0-9;]*m//g'; }

pass=0 fail=0
check() {   # check <name> <expected substring> <actual output>
  if printf '%s' "$3" | grep -qF -- "$2"; then
    pass=$((pass + 1)); echo "ok    $1"
  else
    fail=$((fail + 1)); echo "FAIL  $1"; echo "      expected to contain: $2"
    printf '%s\n' "$3" | sed 's/^/      | /' | head -15
  fi
}

echo "termboard tests with: $("$BASH_BIN" -c 'echo "bash $BASH_VERSION"')"

# ── logo ──
printf 'LOGO_TEXT="Ab1"\nLOGO_STYLE=solid\n' > "$TERMBOARD_CONFIG"
check "built-in font"        " █████╗ ██████╗  ██╗" "$(tb logo)"
check "lowercase → upper"    "███████║██████╔╝╚██║" "$(tb logo)"
printf 'LOGO_FONT=none\n' > "$TERMBOARD_CONFIG"
check "no logo"              "empty" "$([ -z "$(tb logo)" ] && echo empty)"
printf ' /\\_/\\\n( o.o )\n' > "$T/cat.txt"
printf 'LOGO_FONT=file:%s\n' "$T/cat.txt" > "$TERMBOARD_CONFIG"
check "logo from file"       "( o.o )" "$(tb logo)"

# ── colors ──
printf 'LOGO_TEXT=TICODE\nLOGO_STYLE=split\nLOGO_SPLIT=2\nLOGO_COLORS=("#e61e2d" "#1e6eff")\n' > "$TERMBOARD_CONFIG"
out="$(NO_COLOR='' COLORTERM=truecolor tb logo | head -1)"
check "split: 1st color"     $'\033[1;38;2;230;30;45m' "$out"
check "split: 2nd color"     $'\033[1;38;2;30;110;255m' "$out"
out="$(NO_COLOR='' COLORTERM='' TERM_PROGRAM='' WT_SESSION='' tb logo | head -1)"
check "256-color fallback"   $'\033[1;38;5;' "$out"
out="$(NO_COLOR='' COLORTERM='' TERM_PROGRAM='' WT_SESSION=1 tb logo | head -1)"
check "Windows Terminal"     $'\033[1;38;2;230;30;45m' "$out"
check "NO_COLOR"             "████████╗██╗ ██████╗" "$(tb logo | head -1)"

# ── greeting ──
printf 'USER_NAME="Alex"\nGREETING_MORNING="Hi {name}"\nGREETING_AFTERNOON="Hi {name}"\nGREETING_EVENING="Hi {name}"\nGREETING_NIGHT="Hi {name}"\nINFO_LINE="[{time}]"\nTIME_FORMAT="%%Y"\n' > "$TERMBOARD_CONFIG"
out="$(tb greeting)"
check "greeting name"        "Hi Alex" "$out"
check "info line"            "[$(date +%Y)]" "$out"

# ── board: add / del ──
: > "$TERMBOARD_CONFIG"
check "add default section"  "Added to Tasks: Ship it" "$(tb add "Ship it")"
check "add to section"       "Added to Plans: Big plan" "$(tb add plan "Big plan")"
check "plural section name"  "Added to Learning: Rust" "$(tb add learns Rust)"
check "one word = text"      "Added to Tasks: plan" "$(tb add plan)"
tb add "Third" >/dev/null
check "board lists items"    "│  3. Third" "$(tb board)"
check "board columns"        "┌─ Plans (1)" "$(tb board)"
out="$(tb del 9 2>&1)"; code=$?
check "del out of range"     "Tasks has no item #9 (total: 3)" "$out"
check "del exit code"        "1" "$code"
check "del not a number"     "has no item #x" "$(tb del x 2>&1)"
out="$(tb del 1 3)"
check "del several"          "Removed from Tasks: Ship it" "$out"
check "del several (2nd)"    "Removed from Tasks: Third" "$out"
check "list after delete"    "plan" "$(cat "$TERMBOARD_DATA/task.txt")"
check "del in section"       "Removed from Plans: Big plan" "$(tb del plan 1)"
check "empty section text"   "nothing here" "$(tb board)"
check "narrow → stacked"     "┌─ Learning (1)" "$(COLUMNS=40 tb board)"

printf 'MSG_ADDED="Добавлено в {section}: {text}"\nMSG_NOT_FOUND="Нет №{n} из {total}"\nBOARD_EMPTY_TEXT="пусто"\n' > "$TERMBOARD_CONFIG"
check "translated add"       "Добавлено в Tasks: тест" "$(tb add "тест")"
check "translated not found" "Нет №9 из 2" "$(tb del 9 2>&1)"
check "translated empty"     "пусто" "$(tb board)"

# ── custom sections & commands ──
printf 'SECTIONS=("bug|Bugs|#ff0000" "idea|Ideas|#00ff00")\nCMD_ADD=todo\nCMD_DEL=rm\nCMD_SHOW=my/board\n' > "$TERMBOARD_CONFIG"
check "custom default sect." "Added to Bugs: Crash" "$(tb add Crash)"
check "custom section"       "Added to Ideas: Dark mode" "$(tb add idea "Dark mode")"
out="$(tb init bash 2>&1)"
check "init: custom name"    "function todo {" "$out"
check "init: refuses rm"     "skipping command name 'rm'" "$out"
check "init: refuses slash"  "skipping command name 'my/board'" "$out"
check "init: bash startup"   '[[ $- == *i* ]]' "$out"
check "init: zsh startup"    "[[ -o interactive ]]" "$(tb init zsh 2>/dev/null)"

# ── shell integration ──
out="$("$BASH_BIN" -c 'eval "$("$0" "$1" init bash 2>/dev/null)"; todo "via function"' "$BASH_BIN" "$ROOT/termboard")"
check "bash function works"  "Added to Bugs: via function" "$out"
if command -v zsh >/dev/null 2>&1; then
  out="$(zsh -fc 'eval "$("$1" "$2" init zsh 2>/dev/null)"; alias todo=ls; eval "$("$1" "$2" init zsh 2>/dev/null)"; todo "via zsh"' zsh "$BASH_BIN" "$ROOT/termboard")"
  check "zsh function works"   "Added to Bugs: via zsh" "$out"
else
  echo "skip  zsh not installed"
fi

# ── install / uninstall ──
echo "# my rc" > "$HOME/.bashrc"
out="$(TERMBOARD_BIN="$HOME/bin" SHELL=/bin/bash "$BASH_BIN" "$ROOT/install.sh" 2>&1)"
check "install: script"      "script  →" "$out"
check "install: rc hook"     "# >>> termboard >>>" "$(cat "$HOME/.bashrc")"
"$BASH_BIN" "$ROOT/install.sh" >/dev/null 2>&1
check "install: idempotent"  "1" "$(grep -c '>>> termboard >>>' "$HOME/.bashrc")"
"$BASH_BIN" "$HOME/bin/termboard" uninstall >/dev/null
check "uninstall: rc clean"  "0" "$(grep -c 'termboard' "$HOME/.bashrc")"
check "uninstall: keeps rc"  "# my rc" "$(cat "$HOME/.bashrc")"
check "uninstall: binary"    "gone" "$([ -e "$HOME/bin/termboard" ] && echo present || echo gone)"

echo
echo "passed: $pass   failed: $fail"
[ "$fail" -eq 0 ]
