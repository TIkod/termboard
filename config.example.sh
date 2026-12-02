# shellcheck shell=bash disable=SC2034
# ┌──────────────────────────────────────────────────────────────────┐
# │  termboard config                                                │
# │  Location: ~/.config/termboard/config.sh  (termboard edit)      │
# │  Changes apply in a new terminal (or run: exec $SHELL).          │
# └──────────────────────────────────────────────────────────────────┘
# This file is plain bash. Remove the leading "# " to change a value.

# ── Logo ──────────────────────────────────────────────────────────────
LOGO_TEXT="HELLO"                    # A-Z, 0-9 and  - _ . : ! ? / +
# LOGO_FONT="shadow"                 # shadow           — built-in block font
                                     # figlet:<font>    — any figlet font, e.g. figlet:slant
                                     # file:~/logo.txt  — your own ASCII art
                                     # none             — no logo

LOGO_STYLE="gradient"                # solid | split | gradient
LOGO_COLORS=("#00c8ff" "#b400ff")    # solid: 1st color · split: 2 colors · gradient: 2+ stops
# LOGO_SPLIT=2                       # split: how many letters get the 1st color
# LOGO_ALIGN="left"                  # left | center
# LOGO_INDENT=0
# LOGO_BOLD=true

# Examples:
#   LOGO_TEXT="ACME"; LOGO_STYLE="split"; LOGO_SPLIT=2; LOGO_COLORS=("#e61e2d" "#1e6eff")
#   LOGO_TEXT="DEV";  LOGO_STYLE="gradient"; LOGO_COLORS=("#ff6b6b" "#feca57" "#48dbfb")
#   LOGO_TEXT="ZEN";  LOGO_STYLE="solid"; LOGO_COLORS=("#3fb950")

# ── What to show when a terminal opens ────────────────────────────────
# SHOW_ON_START=true
# SHOW_LOGO=true
# SHOW_GREETING=true
# SHOW_BOARD=true

# ── Greeting ──────────────────────────────────────────────────────────
# USER_NAME="Alex"                   # default: your login, capitalized
# GREETING_MORNING="Good morning, {name}!"       # 05:00–11:59
# GREETING_AFTERNOON="Good afternoon, {name}!"   # 12:00–17:59
# GREETING_EVENING="Good evening, {name}!"       # 18:00–22:59
# GREETING_NIGHT="Good night, {name}!"           # 23:00–04:59
# INFO_LINE="{user}@{host} · {date} · {time}"    # set to "" to hide
# INFO_USER=""                       # what {user} shows (default: your login)
# INFO_HOST=""                       # what {host} shows (default: hostname)
# DATE_FORMAT="%A, %B %e, %Y"        # see: man strftime
# TIME_FORMAT="%H:%M"
# DATE_LOCALE="C"                    # e.g. "de_DE.UTF-8" for German day/month names
# BULLET="›"

# ── Colors ────────────────────────────────────────────────────────────
# ACCENT_COLORS=("#ff5562" "#5b93ff")   # {user} and {host}, bullets
# TEXT_COLOR="#e6edf3"
# MUTED_COLOR="#8b949e"
# TRUECOLOR="auto"                   # auto | true | false (256-color fallback)
# Colors are turned off when NO_COLOR is set (https://no-color.org).

# ── Commands ──────────────────────────────────────────────────────────
# Names of the shell commands. Letters, digits, "_" and "-" only;
# names of system commands (rm, ls, cd, ...) are refused on purpose.
# CMD_ADD="add"                      # add "text"        add plan "text"
# CMD_DEL="del"                      # del 2             del plan 1 3
# CMD_SHOW="board"                   # show the board
# Example: CMD_ADD="todo"; CMD_DEL="done"; CMD_SHOW="todos"

# ── Board sections ────────────────────────────────────────────────────
# "id|Title|#color" — the id is the word you type after the command
# (add plan ..., del learn 2). The first section is the default one.
# Lists are stored in ~/.local/share/termboard/<id>.txt
SECTIONS=(
  "task|Tasks|#ff5562"
  "plan|Plans|#5b93ff"
  "learn|Learning|#3fb950"
)
# BOARD_EMPTY_TEXT="nothing here"
# BOARD_MAX_COL_WIDTH=44
# BOARD_MIN_COL_WIDTH=22             # narrower than this → sections stack vertically
# BOARD_AFTER_CHANGE=true            # show the board after add / del

# ── Messages (translate them if you like) ─────────────────────────────
# MSG_ADDED="Added to {section}: {text}"
# MSG_REMOVED="Removed from {section}: {text}"
# MSG_NOT_FOUND="{section} has no item #{n} (total: {total})"
# Russian example:
#   BOARD_EMPTY_TEXT="пусто"
#   MSG_ADDED="Добавлено в {section}: {text}"
#   MSG_REMOVED="Удалено из {section}: {text}"
#   MSG_NOT_FOUND="В разделе {section} нет пункта №{n} (всего: {total})"
