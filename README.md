<div align="center">

# termboard

**English** · [Русский](README.ru.md)

**Your brand in the terminal.**
A big logo, a greeting with date & time, and a tiny board for tasks, plans and anything else,
shown every time you open a terminal and managed with two short commands.

[![ci](https://github.com/TIkod/termboard/actions/workflows/ci.yml/badge.svg)](https://github.com/TIkod/termboard/actions/workflows/ci.yml)
![bash](https://img.shields.io/badge/bash-3.2%2B-1e6eff?style=flat-square&labelColor=0d1117)
![zsh](https://img.shields.io/badge/zsh-supported-1e6eff?style=flat-square&labelColor=0d1117)
![deps](https://img.shields.io/badge/dependencies-none-3fb950?style=flat-square&labelColor=0d1117)
![license](https://img.shields.io/badge/license-MIT-8b949e?style=flat-square&labelColor=0d1117)

<img src="docs/demo.png" alt="termboard: gradient logo, greeting with date and time, and a board with Tasks, Plans and Learning" width="820">

</div>

## Features

- **Your own logo.** Any text in a built-in block font, a [figlet](http://www.figlet.org/) font, or your own ASCII art from a file.
- **Your colors.** One solid color, a two-color split (great for brand names) or a gradient through any number of colors.
- **Greeting.** "Good morning / afternoon / evening / night" with your name, date and time. Every text can be translated.
- **Board.** As many sections as you like (Tasks, Plans, Learning, Bugs, Ideas…), side by side or stacked on narrow windows.
- **Two commands.** `add "text"` and `del 2`, and you can rename them.
- **One file to configure.** Plain bash, every option is documented inside.
- **No dependencies.** A single bash script. Works on Linux, macOS (bash 3.2+) and Windows (Git Bash, WSL), with bash and zsh. Respects [`NO_COLOR`](https://no-color.org) and falls back to 256 colors when truecolor isn't available.

## Install

```bash
curl -fsSL https://raw.githubusercontent.com/TIkod/termboard/main/install.sh | bash
```

or from a clone:

```bash
git clone https://github.com/TIkod/termboard.git
cd termboard && ./install.sh
```

The installer:

1. copies `termboard` to `~/.local/bin/`;
2. creates `~/.config/termboard/config.sh`, with your login as the logo text (an existing config is kept);
3. adds one line to `~/.bashrc` and/or `~/.zshrc`, between `# >>> termboard >>>` markers.

Open a new terminal, and that's it.

### Windows

termboard runs in **Git Bash** (comes with [Git for Windows](https://git-scm.com/download/win)) and in **WSL**.
Open Git Bash and run the same `curl … | bash` command; in WSL, it's just Linux.
In [Windows Terminal](https://aka.ms/terminal) you get full 24-bit colors.
PowerShell and cmd aren't supported yet.

## Usage

```bash
add "Review PR #42"              # → Tasks (the first section is the default)
add plan "Launch v2 landing"     # → Plans
add learn "Rust ownership"       # → Learning
del 2                            # remove task #2
del plan 1 3                     # remove plans #1 and #3
board                            # show the board
```

Items are renumbered after a deletion. To add a task whose text starts with a section name, quote it:
`add "plan the trip"` adds a task, while `add plan the trip` adds a plan.

The `termboard` command is also available directly:

```
termboard                      logo + greeting + board
termboard logo | greeting | board
termboard add [section] TEXT   add an item
termboard del [section] N...   remove items by number
termboard edit [section]       open the config (or a section's list) in $EDITOR
termboard paths                show config and data locations
termboard uninstall [--purge]  remove termboard
```

## Configuration

Run `termboard edit` or open `~/.config/termboard/config.sh`. Changes apply in a new terminal, or run `exec $SHELL`.

### Logo

```bash
LOGO_TEXT="ACME"
LOGO_STYLE="split"                    # solid | split | gradient
LOGO_SPLIT=2                          # split: first 2 letters in the 1st color
LOGO_COLORS=("#e61e2d" "#1e6eff")
```

<img src="docs/styles.png" alt="Three logo styles: ACME split red and blue, DEV in a three-color gradient, ZEN in solid green" width="680">

| Option | Default | |
|---|---|---|
| `LOGO_TEXT` | your login | `A-Z`, `0-9` and `- _ . : ! ? / +` |
| `LOGO_FONT` | `shadow` | `shadow` (built-in), `figlet:<font>` (e.g. `figlet:slant`), `file:~/logo.txt`, `none` |
| `LOGO_STYLE` | `gradient` | `solid`, `split`, `gradient` |
| `LOGO_COLORS` | `("#00c8ff" "#b400ff")` | hex colors; a gradient takes any number of stops |
| `LOGO_SPLIT` | `2` | letters painted with the first color in `split` style |
| `LOGO_ALIGN` | `left` | `left`, `center` |

The built-in font covers Latin letters only. For other alphabets, use a figlet font that supports them or your own art via `file:`.

### Greeting

```bash
USER_NAME="Alex"
GREETING_MORNING="Good morning, {name}!"
INFO_LINE="{user}@{host} · {date} · {time}"   # "" hides the line
DATE_FORMAT="%A, %B %e, %Y"                   # strftime, see: man strftime
DATE_LOCALE="de_DE.UTF-8"                     # localized day and month names
```

There are also `GREETING_AFTERNOON`, `GREETING_EVENING`, `GREETING_NIGHT`, `TIME_FORMAT`, `INFO_USER` and `INFO_HOST`.

### Commands and sections

```bash
CMD_ADD="todo"         # todo "text"     todo idea "text"
CMD_DEL="done"         # done 2          done idea 1
CMD_SHOW="todos"

SECTIONS=(             # "id|Title|#color"; the first one is the default
  "task|Tasks|#ff5562"
  "idea|Ideas|#feca57"
  "read|Reading|#48dbfb"
)
```

Command names may contain letters, digits, `_` and `-`. Names of system commands (`rm`, `ls`, `cd`, `cat` …) are refused on purpose, so `rm file` keeps deleting files.
Lists are plain text files in `~/.local/share/termboard/<id>.txt`, one item per line, so they're easy to edit, sync or back up.

### Messages

Every message can be translated:

```bash
BOARD_EMPTY_TEXT="nothing here"
MSG_ADDED="Added to {section}: {text}"
MSG_REMOVED="Removed from {section}: {text}"
MSG_NOT_FOUND="{section} has no item #{n} (total: {total})"
```

### What to show

```bash
SHOW_ON_START=true     # run when a terminal opens
SHOW_LOGO=true
SHOW_GREETING=true
SHOW_BOARD=true
```

## Uninstall

```bash
termboard uninstall            # keeps your config and lists
termboard uninstall --purge    # removes everything
```

## FAQ

**Why not `/add` and `/rm`?** Shells treat anything starting with `/` as a file path, so a command can't be named like that. And `rm` is the system delete command; shadowing it would be dangerous.

**The logo looks broken.** Use a font with box-drawing characters (most monospace fonts have them: JetBrains Mono, Fira Code, Menlo, DejaVu Sans Mono…) and make sure your locale is UTF-8.

**Colors look off.** termboard uses 24-bit color when the terminal reports it (`COLORTERM=truecolor`). Otherwise it uses the closest 256-color match. You can force either with `TRUECOLOR=true` or `TRUECOLOR=false`.

**Wide characters (emoji, CJK) shift the columns.** Each character counts as one column, so items with double-width characters can shift the board a little.

## Development

```bash
tests/run.sh             # smoke tests in a throwaway HOME
tests/run.sh /bin/bash   # with a specific bash, e.g. macOS bash 3.2
```

CI runs ShellCheck and the tests on Linux, macOS (bash 3.2 and 5, zsh) and Windows (Git Bash).

## License

[MIT](LICENSE) © Daniel Titov · [ticode.online](https://ticode.online)
