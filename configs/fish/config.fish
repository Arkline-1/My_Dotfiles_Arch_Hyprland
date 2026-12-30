# Конфиг fish по мотивам Ryoku (https://github.com/Ryoku-dev/ryoku/tree/main/ryoku/apps/fish)
# Цвета приходят из matugen: ~/.config/fish/conf.d/matugen-colors.fish

# ~/.local/bin в PATH для любых шеллов, не только интерактивных.
# fish_add_path идемпотентен — повторно путь не добавится.
if test -d $HOME/.local/bin
  fish_add_path $HOME/.local/bin
end

# `go install` и `cargo install` кладут программы в ~/.local/bin,
# уже выбранный редактор не перезаписывается.
set -gx GOBIN $HOME/.local/bin
set -gx CARGO_INSTALL_ROOT $HOME/.local
set -q EDITOR; or set -gx EDITOR nvim
set -q VISUAL; or set -gx VISUAL nvim

if status is-interactive
  # Приветствие при старте
  set -g fish_greeting "davay eBash"

  # Палитра matugen. Если её ещё нет (тему ни разу не применяли) — Catppuccin Mocha
  set -l _palette $__fish_config_dir/conf.d/matugen-colors.fish
  if test -r $_palette
    source $_palette
  else
    set -g fish_color_normal         cdd6f4
    set -g fish_color_command        cba6f7
    set -g fish_color_keyword        f38ba8
    set -g fish_color_param          89b4fa
    set -g fish_color_option         bac2de
    set -g fish_color_quote          a6e3a1
    set -g fish_color_redirection    f5e0dc
    set -g fish_color_end            fab387
    set -g fish_color_error          f38ba8
    set -g fish_color_comment        6c7086
    set -g fish_color_operator       f5e0dc
    set -g fish_color_escape         f5e0dc
    set -g fish_color_autosuggestion 6c7086
  end
  set -e _palette

  # Сводка о системе при открытии терминала.
  # В kitty принудительно отключаем "pipe mode": иначе fastfetch может решить,
  # что вывод идёт не в терминал, и вместо картинки покажет значок Arch.
  if command -v fastfetch >/dev/null 2>&1
    if set -q KITTY_WINDOW_ID
      fastfetch --pipe false
    else
      fastfetch
    end
  end

  # Промпт
  if command -v starship >/dev/null 2>&1
    starship init fish | source
  end

  # Умный cd: zoxide запоминает папки, `cd часть_имени` прыгает в нужную,
  # `cdi` — интерактивный выбор
  if command -v zoxide >/dev/null 2>&1
    zoxide init fish --cmd cd | source
  end

  # Менеджер версий (node, python и т.д.) с версиями под каждый проект
  if command -v mise >/dev/null 2>&1
    mise activate fish | source
  end

  # fzf ищет файлы через fd, если он установлен
  if command -v fd >/dev/null 2>&1
    set -gx FZF_DEFAULT_COMMAND 'fd --hidden --follow --exclude .git'
    set -gx FZF_CTRL_T_COMMAND $FZF_DEFAULT_COMMAND
    set -gx FZF_ALT_C_COMMAND 'fd --type d --hidden --follow --exclude .git'
  end

  # Клавиши fzf: Ctrl-R история, Ctrl-T файлы, Alt-C перейти в папку
  if command -v fzf >/dev/null 2>&1
    fzf --fish | source
  end

  # Переходы вверх
  abbr -a .. 'cd ..'
  abbr -a ... 'cd ../..'
  abbr -a .... 'cd ../../..'

  # Git. % — место, куда встанет курсор
  abbr -a gs 'git status'
  abbr -a ga 'git add'
  abbr -a gl 'git log --oneline --graph --decorate'
  abbr -a --set-cursor gcm 'git commit -m "%"'

  # mkcd папка — создать и сразу перейти
  function mkcd --description 'Создать папку и перейти в неё'
    if test (count $argv) -ne 1
      echo 'Использование: mkcd <папка>'
      return 1
    end
    mkdir -p -- $argv[1]; and cd -- $argv[1]
  end

  # extract архив... — распаковать в текущую папку
  function extract --description 'Распаковать архив'
    if test (count $argv) -eq 0
      echo 'Использование: extract <архив> [...]'
      return 1
    end
    for f in $argv
      if not test -f $f
        echo "extract: нет такого файла: $f"
        return 1
      end
      set -l path (realpath -- $f)
      switch (string lower -- $f)
        case '*.tar' '*.tar.gz' '*.tgz' '*.tar.bz2' '*.tbz2' '*.tar.xz' '*.txz' '*.tar.zst'
          tar -xf $path
        case '*.zip' '*.jar'
          unzip $path
        case '*.7z'
          7z x $path
        case '*.rar'
          unrar x $path
        case '*.gz'
          gunzip -k $path
        case '*.bz2'
          bunzip2 -k $path
        case '*.xz'
          unxz -k $path
        case '*.zst'
          unzstd $path
        case '*'
          echo "extract: неизвестный формат: $f"
          return 1
      end
      or return
    end
  end

  # genpass [длина] — случайный пароль, по умолчанию 24 символа
  function genpass --description 'Сгенерировать пароль'
    set -l len 24
    set -q argv[1]; and set len $argv[1]
    if not string match -qr '^[1-9][0-9]*$' -- $len
      echo 'Использование: genpass [длина]'
      return 1
    end
    env LC_ALL=C tr -dc 'A-Za-z0-9!@#%^&*_+=-' </dev/urandom | head -c $len
    echo
  end

  # Списки файлов через eza
  if command -v eza >/dev/null 2>&1
    alias ls 'eza -lh --group-directories-first --icons=auto'
    alias lsa 'ls -a'
    alias lt 'eza --tree --level=2 --long --icons --git'
    alias lta 'lt -a'
  end
end

# Личные дополнения: ~/.config/fish/user.fish загружается последним,
# поэтому всё, что там написано, перекрывает настройки выше
test -f $__fish_config_dir/user.fish && source $__fish_config_dir/user.fish
