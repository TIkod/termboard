<div align="center">

# termboard

[English](README.md) · **Русский**

**Ваш бренд в терминале.**
Большой логотип, приветствие с датой и временем и компактная доска для задач, планов и всего остального.
Всё это появляется при каждом открытии терминала и управляется двумя короткими командами.

[![ci](https://github.com/TIkod/termboard/actions/workflows/ci.yml/badge.svg)](https://github.com/TIkod/termboard/actions/workflows/ci.yml)
![bash](https://img.shields.io/badge/bash-3.2%2B-1e6eff?style=flat-square&labelColor=0d1117)
![zsh](https://img.shields.io/badge/zsh-поддерживается-1e6eff?style=flat-square&labelColor=0d1117)
![deps](https://img.shields.io/badge/зависимости-нет-3fb950?style=flat-square&labelColor=0d1117)
![license](https://img.shields.io/badge/лицензия-MIT-8b949e?style=flat-square&labelColor=0d1117)

<img src="docs/demo.png" alt="termboard: логотип с градиентом, приветствие с датой и временем и доска с разделами Tasks, Plans и Learning" width="820">

</div>

## Возможности

- **Свой логотип.** Любой текст встроенным блочным шрифтом, шрифтом [figlet](http://www.figlet.org/) или ваш собственный ASCII-рисунок из файла.
- **Свои цвета.** Один цвет, два цвета (удобно для названий брендов) или градиент через любое количество цветов.
- **Приветствие.** «Доброе утро / день / вечер / ночи» с вашим именем, датой и временем. Все тексты и сообщения можно перевести.
- **Доска.** Сколько угодно разделов (Задачи, Планы, Обучение, Баги, Идеи…). Они стоят рядом, а в узком окне друг под другом.
- **Две команды.** `add "текст"` и `del 2`, и их можно переименовать.
- **Один файл настроек.** Обычный bash, каждый параметр описан прямо в файле.
- **Без зависимостей.** Один bash-скрипт. Работает на Linux, macOS (bash 3.2+) и Windows (Git Bash, WSL), в bash и zsh. Учитывает [`NO_COLOR`](https://no-color.org) и переходит на 256 цветов, если терминал не поддерживает truecolor.

## Установка

```bash
curl -fsSL https://raw.githubusercontent.com/TIkod/termboard/main/install.sh | bash
```

или из клона репозитория:

```bash
git clone https://github.com/TIkod/termboard.git
cd termboard && ./install.sh
```

Установщик:

1. копирует `termboard` в `~/.local/bin/`;
2. создаёт `~/.config/termboard/config.sh`, где текст логотипа — ваш логин (существующий конфиг не перезаписывается);
3. добавляет одну строку в `~/.bashrc` и/или `~/.zshrc` между метками `# >>> termboard >>>`.

Откройте новый терминал — готово.

### Windows

termboard работает в **Git Bash** (устанавливается вместе с [Git for Windows](https://git-scm.com/download/win)) и в **WSL**.
Откройте Git Bash и выполните ту же команду `curl … | bash`; в WSL всё как в обычном Linux.
В [Windows Terminal](https://aka.ms/terminal) цвета будут полными, 24-битными.
PowerShell и cmd пока не поддерживаются.

## Использование

```bash
add "Проверить PR #42"           # → Tasks (первый раздел — раздел по умолчанию)
add plan "Запустить лендинг v2"  # → Plans
add learn "Владение в Rust"      # → Learning
del 2                            # удалить задачу №2
del plan 1 3                     # удалить планы №1 и №3
board                            # показать доску
```

После удаления номера пересчитываются. Если задача начинается со слова, совпадающего с названием раздела, возьмите её в кавычки:
`add "plan the trip"` добавит задачу, а `add plan the trip` добавит план.

Команда `termboard` тоже доступна напрямую:

```
termboard                      логотип + приветствие + доска
termboard logo | greeting | board
termboard add [раздел] ТЕКСТ   добавить пункт
termboard del [раздел] N...    удалить пункты по номерам
termboard edit [раздел]        открыть конфиг (или список раздела) в $EDITOR
termboard paths                показать, где лежат конфиг и данные
termboard uninstall [--purge]  удалить termboard
```

## Настройка

Выполните `termboard edit` или откройте `~/.config/termboard/config.sh`. Изменения применяются в новом терминале или после `exec $SHELL`.

### Логотип

```bash
LOGO_TEXT="ACME"
LOGO_STYLE="split"                    # solid | split | gradient
LOGO_SPLIT=2                          # split: первые 2 буквы — первым цветом
LOGO_COLORS=("#e61e2d" "#1e6eff")
```

<img src="docs/styles.png" alt="Три стиля логотипа: ACME красным и синим, DEV градиентом из трёх цветов, ZEN сплошным зелёным" width="680">

| Параметр | По умолчанию | |
|---|---|---|
| `LOGO_TEXT` | ваш логин | `A-Z`, `0-9` и `- _ . : ! ? / +` |
| `LOGO_FONT` | `shadow` | `shadow` (встроенный), `figlet:<шрифт>` (например `figlet:slant`), `file:~/logo.txt`, `none` |
| `LOGO_STYLE` | `gradient` | `solid`, `split`, `gradient` |
| `LOGO_COLORS` | `("#00c8ff" "#b400ff")` | цвета в HEX; для градиента — любое количество |
| `LOGO_SPLIT` | `2` | сколько букв красить первым цветом в стиле `split` |
| `LOGO_ALIGN` | `left` | `left`, `center` |

Встроенный шрифт поддерживает только латиницу. Для кириллицы используйте шрифт figlet с её поддержкой или свой рисунок через `file:`.

### Приветствие

```bash
USER_NAME="Алекс"
GREETING_MORNING="Доброе утро, {name}!"
GREETING_AFTERNOON="Добрый день, {name}!"
GREETING_EVENING="Добрый вечер, {name}!"
GREETING_NIGHT="Доброй ночи, {name}!"
INFO_LINE="{user}@{host} · {date} · {time}"   # "" скрывает строку
DATE_FORMAT="%A, %e %B %Y"                    # формат strftime, см. man strftime
DATE_LOCALE="ru_RU.UTF-8"                     # названия дней и месяцев по-русски
```

Также есть `TIME_FORMAT`, `INFO_USER` и `INFO_HOST`.

### Команды и разделы

```bash
CMD_ADD="todo"         # todo "текст"    todo idea "текст"
CMD_DEL="done"         # done 2          done idea 1
CMD_SHOW="todos"

SECTIONS=(             # "id|Заголовок|#цвет"; первый раздел — по умолчанию
  "task|Задачи|#ff5562"
  "idea|Идеи|#feca57"
  "read|Читать|#48dbfb"
)
```

В именах команд допустимы буквы, цифры, `_` и `-`. Имена системных команд (`rm`, `ls`, `cd`, `cat` …) запрещены намеренно: `rm file` должен по-прежнему удалять файлы.
Списки хранятся обычными текстовыми файлами в `~/.local/share/termboard/<id>.txt`, по одному пункту на строку. Их легко редактировать, синхронизировать и бэкапить.

### Сообщения

Все сообщения можно перевести. Пример на русском:

```bash
BOARD_EMPTY_TEXT="пусто"
MSG_ADDED="Добавлено в {section}: {text}"
MSG_REMOVED="Удалено из {section}: {text}"
MSG_NOT_FOUND="В разделе {section} нет пункта №{n} (всего: {total})"
```

### Что показывать

```bash
SHOW_ON_START=true     # показывать при открытии терминала
SHOW_LOGO=true
SHOW_GREETING=true
SHOW_BOARD=true
```

## Удаление

```bash
termboard uninstall            # конфиг и списки сохранятся
termboard uninstall --purge    # удалить всё
```

## Вопросы и ответы

**Почему не `/add` и `/rm`?** Оболочка считает всё, что начинается с `/`, путём к файлу, поэтому так назвать команду нельзя. А `rm` — системная команда удаления, подменять её опасно.

**Логотип отображается криво.** Нужен шрифт с символами псевдографики (они есть в большинстве моноширинных шрифтов: JetBrains Mono, Fira Code, Menlo, DejaVu Sans Mono…) и кодировка UTF-8.

**Цвета выглядят не так.** termboard использует 24-битный цвет, если терминал о нём сообщает (`COLORTERM=truecolor`), а иначе подбирает ближайший из 256 цветов. Принудительно: `TRUECOLOR=true` или `TRUECOLOR=false`.

**Эмодзи и иероглифы сдвигают колонки.** Каждый символ считается за одну колонку, поэтому пункты с «широкими» символами могут немного сдвигать доску.

## Разработка

```bash
tests/run.sh             # тесты во временной домашней папке
tests/run.sh /bin/bash   # с конкретным bash, например bash 3.2 на macOS
```

CI запускает ShellCheck и тесты на Linux, macOS (bash 3.2 и 5, zsh) и Windows (Git Bash).

## Лицензия

[MIT](LICENSE) © Daniel Titov · [ticode.online](https://ticode.online)
