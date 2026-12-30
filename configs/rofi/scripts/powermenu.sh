#!/usr/bin/env bash
# Полноэкранное меню питания на rofi.
# L: блокировка, S: сон, H: перезапуск Hyprland, R: перезагрузка, X: выход, P: выключение
# Стрелки + Enter или клик мышью, Esc: закрыть.

theme="$HOME/.config/rofi/powermenu.rasi"
cache="${XDG_CACHE_HOME:-$HOME/.cache}/powermenu"

# Повторный вызов закрывает меню
pkill -f '^rofi -dmenu .*powermenu\.rasi' && exit 0

actions=(lock sleep hypr reboot logout poweroff)
labels=("Lock" "Sleep" "Restart Hyprland" "Restart" "Log Out" "Power Off")
keys=(L S H R X P)
ru=(de yeru er ka che ze)   # те же клавиши в русской раскладке

# Контуры значков (поле 24x24)
declare -A icon=(
    [lock]='<rect x="5" y="11" width="14" height="10" rx="2"/><path d="M8 11V7a4 4 0 0 1 8 0v4M12 15v2"/>'
    [sleep]='<path d="M20 14.5A8.5 8.5 0 0 1 9.500 4a8.500 8.500 0 1 0 10.500 10.500z"/>'
    [hypr]='<path d="M12 3c4 5 6 8 6 11a6 6 0 0 1-12 0c0-3 2-6 6-11z"/><path d="M9.500 14.500a2.500 2.500 0 0 0 2.500 2.500"/>'
    [reboot]='<path d="M4 12a8 8 0 1 0 2.500-5.800"/><path d="M5 3v4h4"/>'
    [logout]='<path d="M10 4H6a2 2 0 0 0-2 2v12a2 2 0 0 0 2 2h4M10 12h10M16 8l4 4-4 4"/>'
    [poweroff]='<path d="M12 3v9M7 6.500a8 8 0 1 0 10 0"/>'
)

# Картинки плиток рисуются один раз и заново после правки скрипта
mkdir -p "$cache"
for i in "${!actions[@]}"; do
    a=${actions[i]}
    file="$cache/$a.svg"
    [[ -f $file && $file -nt ${BASH_SOURCE[0]} ]] && continue
    color='#cdd6f4' circle='#cdd6f4'
    [[ $a == poweroff ]] && color='#f38ba8' circle='#f38ba8'
    cat > "$file" <<SVG
<svg xmlns="http://www.w3.org/2000/svg" width="150" height="150" viewBox="0 0 150 150">
  <circle cx="75" cy="42" r="31" fill="$circle" fill-opacity="0.13"/>
  <g transform="translate(57 24) scale(1.5)" fill="none" stroke="$color" stroke-width="1.8" stroke-linecap="round" stroke-linejoin="round">${icon[$a]}</g>
  <text x="75" y="104" text-anchor="middle" font-family="JetBrainsMono Nerd Font" font-size="14" fill="#cdd6f4">${labels[i]}</text>
  <rect x="62" y="119" width="26" height="24" rx="6" fill="#cdd6f4" fill-opacity="0.10" stroke="#cdd6f4" stroke-opacity="0.18"/>
  <text x="75" y="136" text-anchor="middle" font-family="JetBrainsMono Nerd Font" font-size="13" font-weight="bold" fill="#cdd6f4">${keys[i]}</text>
</svg>
SVG
done

binds=()
for i in "${!actions[@]}"; do
    binds+=("-kb-custom-$((i + 1))" "${keys[i],,},Cyrillic_${ru[i]}")
done

index=$(
    for i in "${!actions[@]}"; do
        printf '%s\0icon\x1f%s\n' "${labels[i]}" "$cache/${actions[i]}.svg"
    done | rofi -dmenu -theme "$theme" -format i -show-icons -no-custom \
        -u 5 -hover-select -me-select-entry '' -me-accept-entry MousePrimary \
        "${binds[@]}"
)
code=$?

# 0: Enter или клик; 10..15: горячие клавиши; остальное: отмена
if ((code >= 10 && code <= 15)); then
    index=$((code - 10))
elif ((code != 0)) || [[ -z $index ]]; then
    exit 0
fi

case ${actions[index]} in
    lock)     pidof hyprlock >/dev/null || exec hyprlock ;;
    sleep)    pidof hyprlock >/dev/null || hyprlock &
              sleep 1; systemctl suspend ;;
    hypr)     hyprctl reload
              pkill -x waybar; sleep 0.3
              hyprctl dispatch 'hl.dsp.exec_cmd("waybar")' ;;
    reboot)   systemctl reboot ;;
    logout)   hyprctl dispatch 'hl.dsp.exit()' ;;
    poweroff) systemctl poweroff ;;
esac
