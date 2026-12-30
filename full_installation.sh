#!/bin/bash
#
# Установка пакетов и настройка системы: bash install.sh
# Если рядом со скриптом лежит папка .config, конфиги копируются в ~/.config
# (старые сохраняются в ~/.config-backup-дата). Иначе берутся те, что уже есть.
# Запускать можно повторно.

if [ "$EUID" -eq 0 ]; then
    echo "Запускайте без sudo"
    exit 1
fi

SCRIPT="$(realpath "$0")"

# Включаем репозиторий multilib (нужен для Steam)
sudo sed -i '/^#\[multilib\]/,/^#Include/ s/^#//' /etc/pacman.conf

# Обновляем все пакеты и базы один раз в начале
sudo pacman -Syu --noconfirm

# Устанавливаем необходимые пакеты для сборки
sudo pacman -S --needed --noconfirm git
sudo pacman -S --needed --noconfirm base-devel

# Создаем папку для загрузок
mkdir -p ~/Downloads/

# Устанавливаем yay для загрузки AUR-пакетов (если его ещё нет)
if ! command -v yay > /dev/null; then
    cd ~/Downloads/
    rm -rf yay
    git clone https://aur.archlinux.org/yay.git
    cd yay
    makepkg -si --noconfirm
    cd ..
    rm -rf yay
fi

# Проверим всё ли правильно установилось:
yay --version

# Создаем структуру директорий
mkdir -p ~/cache/
mkdir -p ~/Downloads/
mkdir -p ~/Pictures/
mkdir -p ~/Pictures/Wallpapers/
mkdir -p ~/Pictures/Screenshots/
mkdir -p ~/Pictures/Avatars/
mkdir -p ~/Pictures/Other/
mkdir -p ~/Videos/
mkdir -p ~/Videos/OBS/
mkdir -p ~/ProgramFiles/
mkdir -p ~/Projects/
mkdir -p ~/Documents/
mkdir -p ~/Obsidian/
mkdir -p ~/Programming/
mkdir -p ~/Programming/C#/
mkdir -p ~/Programming/C++/
mkdir -p ~/Programming/Go/
mkdir -p ~/Programming/Python/
mkdir -p ~/Programming/Rust/
mkdir -p ~/Programming/School/
mkdir -p ~/Programming/Olimp/
mkdir -p ~/Scripts/
mkdir -p ~/Infosec/
mkdir -p ~/Infosec/CPM/
mkdir -p ~/Infosec/CPM/Training-Camp/
mkdir -p ~/Infosec/CPM/Platform/
mkdir -p ~/Infosec/Payloads/

# ----------------------------------------------------- #
# ---------------- Установка программ ----------------- #
# ----------------------------------------------------- #

# Драйверы NVIDIA (ставятся только если есть карта NVIDIA; nvidia-open подходит для RTX)
# Ставим ДО Steam, чтобы pacman не выбрал чужой драйвер Vulkan
sudo pacman -S --needed --noconfirm pciutils
if lspci | grep -qi nvidia; then
    sudo pacman -S --needed --noconfirm nvidia-open
    sudo pacman -S --needed --noconfirm nvidia-utils
    sudo pacman -S --needed --noconfirm lib32-nvidia-utils
    sudo pacman -S --needed --noconfirm libva-nvidia-driver
fi

# Hyprland и всё, что использует конфиг
sudo pacman -S --needed --noconfirm hyprland
sudo pacman -S --needed --noconfirm hyprpm
sudo pacman -S --needed --noconfirm hyprlock
sudo pacman -S --needed --noconfirm hyprpolkitagent
sudo pacman -S --needed --noconfirm hyprshot
sudo pacman -S --needed --noconfirm xdg-desktop-portal-hyprland
sudo pacman -S --needed --noconfirm xorg-xwayland
sudo pacman -S --needed --noconfirm waybar
sudo pacman -S --needed --noconfirm rofi
sudo pacman -S --needed --noconfirm rofi-calc
sudo pacman -S --needed --noconfirm libqalculate
sudo pacman -S --needed --noconfirm wl-clipboard
sudo pacman -S --needed --noconfirm awww
sudo pacman -S --needed --noconfirm udiskie
sudo pacman -S --needed --noconfirm qt5-wayland
sudo pacman -S --needed --noconfirm qt6-wayland
sudo pacman -S --needed --noconfirm qt6ct
sudo pacman -S --needed --noconfirm archlinux-xdg-menu
sudo pacman -S --needed --noconfirm mpv
sudo pacman -S --needed --noconfirm librsvg
sudo pacman -S --needed --noconfirm fish
sudo pacman -S --needed --noconfirm starship
sudo pacman -S --needed --noconfirm eza
sudo pacman -S --needed --noconfirm zoxide
sudo pacman -S --needed --noconfirm unzip
sudo pacman -S --needed --noconfirm 7zip
sudo pacman -S --needed --noconfirm unrar

# То, что вызывают конфиги: обои, уведомления, звук, сеть, значки, fish
sudo pacman -S --needed --noconfirm imagemagick
sudo pacman -S --needed --noconfirm libnotify
# dunst мешает swaync (два демона уведомлений), поэтому убираем
if pacman -Qq dunst > /dev/null 2>&1; then
    sudo pacman -Rns --noconfirm dunst
fi
sudo pacman -S --needed --noconfirm swaync
sudo pacman -S --needed --noconfirm pavucontrol
sudo pacman -S --needed --noconfirm networkmanager
sudo pacman -S --needed --noconfirm papirus-icon-theme
sudo pacman -S --needed --noconfirm fzf
sudo pacman -S --needed --noconfirm fd
sudo pacman -S --needed --noconfirm neovim

# Экран входа (SDDM)
sudo pacman -S --needed --noconfirm sddm
sudo pacman -S --needed --noconfirm qt6-declarative
sudo pacman -S --needed --noconfirm qt6-svg

# Тёмная тема для GTK-программ (Thunar и др.)
sudo pacman -S --needed --noconfirm curl
sudo pacman -S --needed --noconfirm dconf
sudo pacman -S --needed --noconfirm gsettings-desktop-schemas

# Зависимости для сборки плагинов Hyprland
sudo pacman -S --needed --noconfirm cmake
sudo pacman -S --needed --noconfirm meson
sudo pacman -S --needed --noconfirm cpio
sudo pacman -S --needed --noconfirm fastfetch

# Официальные репозитории (pacman)
sudo pacman -S --needed --noconfirm nano
sudo pacman -S --needed --noconfirm kitty
sudo pacman -S --needed --noconfirm niri
sudo pacman -S --needed --noconfirm xwayland-satellite
sudo pacman -S --needed --noconfirm polkit-kde-agent
sudo pacman -S --needed --noconfirm thunar
sudo pacman -S --needed --noconfirm tumbler
sudo pacman -S --needed --noconfirm ffmpegthumbnailer
sudo pacman -S --needed --noconfirm webp-pixbuf-loader
sudo pacman -S --needed --noconfirm telegram-desktop
sudo pacman -S --needed --noconfirm obsidian
sudo pacman -S --needed --noconfirm steam
# Модули VirtualBox собираются через DKMS, для этого нужны заголовки ядра
for kernel in linux linux-lts linux-zen linux-hardened; do
    pacman -Qq "$kernel" > /dev/null 2>&1 && sudo pacman -S --needed --noconfirm "$kernel-headers"
done
sudo pacman -S --needed --noconfirm virtualbox-host-dkms
sudo pacman -S --needed --noconfirm virtualbox
sudo pacman -S --needed --noconfirm playerctl
sudo pacman -S --needed --noconfirm btop
sudo pacman -S --needed --noconfirm cava
sudo pacman -S --needed --noconfirm libxkbcommon
sudo pacman -S --needed --noconfirm layer-shell-qt
sudo pacman -S --needed --noconfirm pipewire
sudo pacman -S --needed --noconfirm pipewire-pulse
sudo pacman -S --needed --noconfirm wireplumber
sudo pacman -S --needed --noconfirm firefox
sudo pacman -S --needed --noconfirm man-db
sudo pacman -S --needed --noconfirm man-pages
sudo pacman -S --needed --noconfirm torbrowser-launcher
sudo pacman -S --needed --noconfirm ttf-jetbrains-mono-nerd
sudo pacman -S --needed --noconfirm easyeffects

# Пользовательский репозиторий (AUR) через yay
yay -S --needed --noconfirm sublime-text-4
yay -S --needed --noconfirm vscodium-bin
yay -S --needed --noconfirm happ-desktop-bin
yay -S --needed --noconfirm vesktop-bin
sudo pacman -S --needed --noconfirm librewolf
yay -S --needed --noconfirm bibata-cursor-theme

# Удаление ненужных пакетов
for pkg in dolphin wofi; do
    pacman -Qq "$pkg" > /dev/null 2>&1 && sudo pacman -Rns --noconfirm "$pkg"
done

# ----------------------------------------------------- #
# ------------------- Infosec Tools ------------------- #
# ----------------------------------------------------- #

# Всё ставим через yay: он сам находит пакет в репозиториях или в AUR.
# Каждый пакет отдельной строкой, чтобы ошибка одного не мешала остальным
yay -S --needed --noconfirm wireshark-qt
yay -S --needed --noconfirm perl-image-exiftool
yay -S --needed --noconfirm binwalk
yay -S --needed --noconfirm python-pyjwt
yay -S --needed --noconfirm python-pwntools
yay -S --needed --noconfirm python-aiohttp
yay -S --needed --noconfirm python-sympy
yay -S --needed --noconfirm python-pipx
yay -S --needed --noconfirm ghidra
yay -S --needed --noconfirm gdb
yay -S --needed --noconfirm volatility3
yay -S --needed --noconfirm steghide
yay -S --needed --noconfirm audacity
yay -S --needed --noconfirm sqlmap
yay -S --needed --noconfirm gobuster
yay -S --needed --noconfirm ffuf
yay -S --needed --noconfirm hashcat
yay -S --needed --noconfirm john
yay -S --needed --noconfirm nc

yay -S --needed --noconfirm burpsuite
yay -S --needed --noconfirm zsteg
yay -S --needed --noconfirm stegsolve
yay -S --needed --noconfirm pwndbg
yay -S --needed --noconfirm seclists

# Python (pipx)
pipx ensurepath
pipx install dirsearch

# Группы для VirtualBox и Wireshark (заработают после перезагрузки)
sudo usermod -aG vboxusers,wireshark "$USER"

# ----------------------------------------------------- #
# ----------------- Перенос конфигов ------------------ #
# ----------------------------------------------------- #

# Если рядом со скриптом есть папка .config, ставим конфиги из неё.
# То, что заменяется, сначала сохраняется в ~/.config-backup-дата
SRC="$(dirname "$SCRIPT")/.config"
if [ -d "$SRC" ] && [ "$(realpath "$SRC")" != "$(realpath -m "$HOME/.config")" ]; then
    mkdir -p "$HOME/.config"
    backup="$HOME/.config-backup-$(date +%Y%m%d-%H%M%S)"
    for item in "$SRC"/*; do
        name="$(basename "$item")"
        if [ -e "$HOME/.config/$name" ]; then
            mkdir -p "$backup"
            cp -a "$HOME/.config/$name" "$backup/"
        fi
    done
    cp -a "$SRC/." "$HOME/.config/"
    echo "Конфиги скопированы из $SRC"
fi

# Обои из папки Wallpapers рядом со скриптом (существующие не заменяются)
if [ -d "$(dirname "$SCRIPT")/Wallpapers" ]; then
    cp -r --update=none "$(dirname "$SCRIPT")/Wallpapers/." "$HOME/Pictures/Wallpapers/"
fi

# ----------------------------------------------------- #
# ---------------- Настройка конфигов ----------------- #
# ----------------------------------------------------- #

CONFIG="$HOME/.config"

# Все .sh в конфигах делаем исполняемыми
for dir in hypr rofi waybar fastfetch; do
    [ -d "$CONFIG/$dir" ] && find -L "$CONFIG/$dir" -type f -name '*.sh' -exec chmod +x {} +
done
[ -d ~/Scripts ] && find ~/Scripts -type f -name '*.sh' -exec chmod +x {} +

# fish по умолчанию: оболочка пользователя и kitty
if [ -x /usr/bin/fish ]; then
    if [ "$(getent passwd "$USER" | cut -d: -f7)" != "/usr/bin/fish" ]; then
        sudo chsh -s /usr/bin/fish "$USER"
    fi
    KITTY="$CONFIG/kitty/kitty.conf"
    if [ -f "$KITTY" ] && ! grep -qE '^[[:space:]]*shell[[:space:]]' "$KITTY"; then
        printf '\nshell /usr/bin/fish\n' >> "$KITTY"
    fi
fi

# NetworkManager (для nmtui), только если сетью не управляет что-то другое
if ! systemctl is-active --quiet iwd && ! systemctl is-active --quiet systemd-networkd; then
    sudo systemctl enable --now NetworkManager
fi

# Миниатюры обоев заранее, чтобы карусель открывалась сразу
WALL="$CONFIG/rofi/scripts/wallpaper.sh"
if [ -x "$WALL" ] && [ -n "$(find ~/Pictures/Wallpapers -type f -print -quit)" ]; then
    "$WALL" --cache
fi

# ----------------------------------------------------- #
# ---------------- Экран входа (SDDM) ----------------- #
# ----------------------------------------------------- #

# Исходники темы лежат вместе с конфигами, оттуда копируются в систему
THEME_SRC="$HOME/.config/sddm/arkline-space"
THEME_DST="/usr/share/sddm/themes/arkline-space"

if [ -f "$THEME_SRC/Main.qml" ]; then
    sudo mkdir -p "$THEME_DST" /etc/sddm.conf.d
    sudo cp -r "$THEME_SRC/." "$THEME_DST/"
    # Фон такой же, как на экране блокировки
    if [ -f "$HOME/.config/hypr/lockscreen.png" ]; then
        sudo cp "$HOME/.config/hypr/lockscreen.png" "$THEME_DST/background.png"
    fi
    # SDDM работает от своего пользователя, ему нужен доступ на чтение
    sudo chmod -R a+rX "$THEME_DST"
    printf '[Theme]\nCurrent=arkline-space\n' | sudo tee /etc/sddm.conf.d/theme.conf > /dev/null
    # Включаем SDDM, только если другой экран входа не включён
    [ -e /etc/systemd/system/display-manager.service ] || sudo systemctl enable sddm
else
    echo "Тема SDDM не найдена в $THEME_SRC, экран входа не меняю"
fi

# ----------------------------------------------------- #
# ------------- Тема GTK: Catppuccin Mocha ------------ #
# ----------------------------------------------------- #

GTK_NAME="catppuccin-mocha-mauve-standard+default"
THEMES="$HOME/.local/share/themes"

if [ ! -d "$THEMES/$GTK_NAME" ]; then
    mkdir -p "$THEMES"
    tmp="$(mktemp -d)"
    curl -fL -o "$tmp/theme.zip" \
        "https://github.com/catppuccin/gtk/releases/download/v1.0.3/catppuccin-mocha-mauve-standard%2Bdefault.zip" \
        && unzip -q "$tmp/theme.zip" -d "$THEMES"
    rm -rf "$tmp"
fi

if [ -d "$THEMES/$GTK_NAME" ]; then
    mkdir -p "$HOME/.config/gtk-3.0"
    printf '[Settings]\ngtk-theme-name=%s\ngtk-icon-theme-name=Papirus-Dark\ngtk-application-prefer-dark-theme=1\n' \
        "$GTK_NAME" > "$HOME/.config/gtk-3.0/settings.ini"

    # Без графической сессии gsettings нужна временная шина D-Bus
    run=""
    [ -z "$DBUS_SESSION_BUS_ADDRESS" ] && run="dbus-run-session"
    $run gsettings set org.gnome.desktop.interface gtk-theme "$GTK_NAME"
    $run gsettings set org.gnome.desktop.interface icon-theme "Papirus-Dark"
    $run gsettings set org.gnome.desktop.interface color-scheme "prefer-dark"
else
    echo "Тема GTK не скачалась, запустите скрипт ещё раз"
fi

# ----------------------------------------------------- #
# ---------- Фиолетовые папки (Catppuccin) ------------ #
# ----------------------------------------------------- #

# После обновления papirus-icon-theme цвет может снова стать синим:
# тогда просто запустите скрипт ещё раз
if [ -d /usr/share/icons/Papirus ]; then
    tmp="$(mktemp -d)"
    if git clone --depth 1 https://github.com/catppuccin/papirus-folders.git "$tmp/repo" \
        && curl -fL -o "$tmp/papirus-folders" \
            https://raw.githubusercontent.com/PapirusDevelopmentTeam/papirus-folders/master/papirus-folders; then
        sudo cp -r "$tmp/repo/src/." /usr/share/icons/Papirus/
        bash "$tmp/papirus-folders" -C cat-mocha-mauve --theme Papirus-Dark
    else
        echo "Цвета папок не скачались, запустите скрипт ещё раз"
    fi
    rm -rf "$tmp"
fi

# ----------------------------------------------------- #
# ------------------- Установка Zapret ---------------- #
# ----------------------------------------------------- #

cd ~/ProgramFiles/

[ -d zapret-discord-youtube-linux ] || git clone https://github.com/Sergeydigl3/zapret-discord-youtube-linux.git
cd zapret-discord-youtube-linux

./service.sh download-deps --default

# ----------------------------------------------------- #
# --------------- Плагин обзора Hyprland -------------- #
# ----------------------------------------------------- #

# hyprpm работает только из запущенного Hyprland
if [ -n "$HYPRLAND_INSTANCE_SIGNATURE" ]; then
    hyprpm update
    hyprpm list | grep -q scrolloverview || hyprpm add https://github.com/yayuuu/hyprland-scroll-overview.git
    hyprpm enable scrolloverview
    hyprpm reload
    echo "Установка завершена! Перезагрузите компьютер."
else
    echo "Установка завершена! Перезагрузитесь, войдите в Hyprland (start-hyprland)"
    echo "и запустите bash install.sh ещё раз, чтобы поставить плагин обзора."
fi

# ----------------------------------------------------- #
# --------------------- Проверка ---------------------- #
# ----------------------------------------------------- #

echo
echo "Проверка конфигов:"
for file in hypr/hyprland.lua hypr/hyprlock.conf hypr/lockscreen.png \
    waybar/config.jsonc waybar/style.css \
    swaync/config.json swaync/style.css \
    rofi/calc.rasi rofi/wallpaper.rasi rofi/powermenu.rasi \
    rofi/scripts/calc.sh rofi/scripts/wallpaper.sh rofi/scripts/powermenu.sh \
    kitty/kitty.conf fish/config.fish starship.toml \
    fastfetch/config.jsonc fastfetch/pngs/logo-gate-shield.png \
    sddm/arkline-space/Main.qml sddm/arkline-space/metadata.desktop \
    sddm/arkline-space/theme.conf sddm/arkline-space/background.png; do
    [ -f "$CONFIG/$file" ] || echo "  нет файла: ~/.config/$file"
done

# Список пакетов берётся из самого скрипта
packages=$(grep -E '^[[:space:]]*(sudo pacman|yay) -S ' "$SCRIPT" | awk '{print $NF}' | grep -v '\$' | sort -u)
for pkg in $packages; do
    case "$pkg" in
        nvidia-*|lib32-nvidia-*|libva-nvidia-*) lspci | grep -qi nvidia || continue ;;
    esac
    pacman -Qq "$pkg" > /dev/null 2>&1 || echo "  не установлен пакет: $pkg"
done
