# Neovim конфигурация

Личная конфигурация Neovim на **встроенном пакетном менеджере `vim.pack`**
(Neovim ≥ 0.12). Lazy.nvim больше не используется.

## Требования

| Зависимость | Зачем | Обязательна |
|---|---|---|
| Neovim ≥ 0.12 | `vim.pack` — встроенный менеджер плагинов | да |
| git | загрузка и обновление плагинов | да |
| C-компилятор (`gcc`/`clang`) | сборка treesitter-парсеров | да |
| `tree-sitter-cli` ≥ 0.26 | сборка treesitter-парсеров из исходников | да* |
| `tar`, `curl` | загрузка парсеров | да |
| `ripgrep` (`rg`) | `<leader>fg` — поиск через telescope `live_grep` | нет |
| `cppcheck` | линтинг C/C++ через ALE | нет |
| `ollama` | AI-дополнения через `gen.nvim` (`:Gen`) | нет |

\* `tree-sitter-cli` нужен только для установки новых парсеров
(python, bash, markdown…). Парсеры `c`, `lua`, `markdown` и `vimdoc` уже
встроены в Neovim.

## Установка зависимостей

### Debian / Ubuntu

```bash
# Neovim: в репозиториях Debian только старые версии,
# нужен ≥ 0.12 — ставим из официального PPA или binариями:
sudo add-apt-repository ppa:neovim-ppa/stable
sudo apt update
sudo apt install neovim

# Обязательное
sudo apt install git build-essential curl tar ripgrep

# tree-sitter CLI: в репозиториях его нет — ставим через cargo или npm
sudo apt install cargo          # либо npm
cargo install --locked tree-sitter-cli
# альтернатива:
# npm install -g tree-sitter-cli

# Необязательное
sudo apt install cppcheck       # линтинг C/C++
# ollama — по инструкции с https://ollama.com/download/linux
```

> Проверка версии: `nvim --version` должно показывать 0.12 или выше.
> В Debian stable Neovim из репозиториев может быть старее — тогда
> используйте PPA `ppa:neovim-ppa/stable` или бинарный релиз
> с https://github.com/neovim/neovim/releases.

### Arch / Arch-based (CachyOS, Manjaro, EndeavourOS…)

```bash
# Neovim (в.extra/repositories всегда свежий)
sudo pacman -S neovim

# Обязательное
sudo pacman -S git gcc base-devel curl tar ripgrep

# tree-sitter CLI (ВАЖНО: нужен пакет tree-sitter-cli,
# а не tree-sitter — последний содержит только библиотеку!)
sudo pacman -S tree-sitter-cli

# Необязательное
sudo pacman -S cppcheck
# ollama — из AUR: yay -S ollama  (или бинарник с ollama.com)
```

## Установка конфигурации

```bash
git clone <url-репозитория> ~/.config/nvim
nvim
```

При первом запуске `vim.pack` сам спросит подтверждение и скачает все плагины
в `~/.local/share/nvim/site/pack/core/opt/`, а затем установит treesitter
парсеры. Перезапустите Neovim после установки плагинов (`:restart`).

Конфигурация ожидает каталог заметок `~/Notes`
(используется плагином telekasten). Можно создать вручную:

```bash
mkdir -p ~/Notes/inbox
```

## Управление плагинами (vim.pack)

| Действие | Команда |
|---|---|
| Обновить все плагины | `:packupdate` (интерактивно: `:write` — принять, `:quit` — отклонить) |
| Обновить один плагин | `:packupdate telescope.nvim` |
| Обновить без скачивания | `:packupdate ++offline` |
| Удалить неактивные плагины | `:packdel ++all` |
| Удалить плагин | `:packdel <name>` (после удаления из `pack.lua`) |
| Посмотреть состояние | `vim.pack.get()` или `:checkhealth vim.pack` |
| Установить treesitter парсер | `:TSInstall <lang>` или `:lua require('nvim-treesitter').install({'<lang>'})` |

Отдельного файла со спецификацией плагинов нет — список и настройка
находятся в **`lua/config/pack.lua`**. Файл `nvim-pack-lock.json`
(аналог lazy-lock.json) фиксирует ревизии плагинов — держите его
под версионным контролем.

Добавить плагин — дописать строку в `vim.pack.add({...})` в
`lua/config/pack.lua`:

```lua
vim.pack.add({
  gh('user/plugin'),
  { src = gh('user/plugin'), version = vim.version.range('1.0') }, -- с ограничением версии
})
```

## Структура конфигурации

```
init.lua                     -- точка входа: mapleader + require конфигурации
lua/config/
  pack.lua                   -- плагины (vim.pack) и их настройка
  set.lua                    -- vim.opt
  remap.lua                  -- клавиатурные маппинги
  langmap.lua                -- русская раскладка (langmap + маппинги)
  highlight.lua              -- переопределение групп подсветки
  theme.lua                  -- github-тема: светлая днём / тёмная ночью
  templates/minimal.md       -- шаблон заметок для telekasten
nvim-pack-lock.json          -- закреплённые ревизии плагинов
```

## Основные маппинги

Leader — пробел, localleader — `\`.

### Telescope (поиск)
| Маппинг | Действие |
|---|---|
| `<Space>ff` | поиск файлов |
| `<Space>ft` | поиск тегов |
| `<Space>fo` | старые файлы |
| `<Space>fg` | live grep (нужен ripgrep) |
| `<Space>fb` | буферы |
| `<Space>fh` | help |

### Telekasten (заметки)
| Маппинг | Действие |
|---|---|
| `<Space>tf` | найти заметки |
| `<Space>tg` | поиск в заметках |
| `<Space>td` | заметка на сегодня |
| `<Space>tz` | перейти по ссылке |
| `<Space>tn` | новая заметка |
| `<Space>tt` | новая заметка из шаблона |
| `<Space>tb` | бэклинки |
| `<Space>tI` | вставить ссылку на изображение |
| `[[` (insert) | автовставка ссылки |

### Git (fugitive + gitsigns)
| Маппинг | Действие |
|---|---|
| `<Space>gc` | `:Git commit` |
| `<Space>g]` / `<Space>g[` | следующий / предыдущий hunk |
| `<Space>gp` | inline-превью hunk |

### Прочее
| Маппинг | Действие |
|---|---|
| `<Space>yy` / `<Space>yw` / `<Space>y` | копировать в системный буфер |
| `<Space>dg` | `:diffget` |
| `<Tab>` / `<S-Tab>` | переключение табов |
| `<Space><Tab>` | новый таб |
| стрелки | заблокированы (подсказка «Use hjkl») |

## Замечания

- **Treesitter** использует нативный API Neovim (`vim.treesitter.start()`),
  плагин нужен только для установки парсеров. Парсеры собираются
  `tree-sitter-cli`-ом и кладутся в `~/.local/share/nvim/site/parser/`.
- **Spellcheck** включён для `ru,en_us` (`set.lua`).
- **gen.nvim** запускает `ollama serve` автоматически при первом использовании;
  модель по умолчанию — `codellama` (поменяйте в `pack.lua`).
- **vim-sourcetrail** ожидает запущенный SourceTrail на `localhost:6666/6667`.