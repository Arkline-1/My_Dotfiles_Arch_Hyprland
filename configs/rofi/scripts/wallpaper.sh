#!/usr/bin/env bash
# Карусель обоев на rofi (стрелки: листать, Enter: применить, Esc: выйти)
# wallpaper.sh --cache : только подготовить миниатюры (для автозапуска)

DIR="$HOME/Pictures/Wallpapers"
CACHE="${XDG_CACHE_HOME:-$HOME/.cache}/wallpaper-slices-540"
THEME="$HOME/.config/rofi/wallpaper.rasi"

# Повторное нажатие бинда закрывает карусель
if [ "$1" != "--cache" ] && pkill -f '^rofi -dmenu .*wallpaper\.rasi'; then
    exit 0
fi

[ -d "$DIR" ] || { notify-send "Ошибка" "Папка с обоями не найдена: $DIR"; exit 1; }
mkdir -p "$CACHE"

MAGICK="$(command -v magick || command -v convert)"
[ -n "$MAGICK" ] || { notify-send "Ошибка" "Установите imagemagick"; exit 1; }

# Список файлов (и во вложенных папках), отсортированный по имени
mapfile -d '' files < <(find "$DIR" -type f \( -iname '*.jpg' -o -iname '*.jpeg' -o -iname '*.png' -o -iname '*.webp' \) -print0 | sort -z)
[ "${#files[@]}" -gt 0 ] || { notify-send "Обои" "В папке $DIR нет картинок"; exit 1; }

# Миниатюра: высокий скошенный срез ровно того размера, в каком он показывается,
# поэтому rofi его не растягивает и не размывает
make_thumb() {
    "$MAGICK" -define jpeg:size=1100x1100 "$1[0]" -auto-orient \
        -thumbnail 264x540^ -gravity center -extent 264x540 \
        \( -size 264x540 xc:none -fill white -draw "polygon 36,0 263,0 227,539 0,539" \) \
        -alpha set -compose DstIn -composite \
        -define png:compression-level=1 "PNG32:$2.tmp" && mv "$2.tmp" "$2"
}
export -f make_thumb
export MAGICK

# Проверка кэша без запуска лишних процессов: только средствами bash
thumbs=()
jobs=()
for file in "${files[@]}"; do
    key="${file#"$DIR"/}"
    thumb="$CACHE/${key//\//_}.png"
    thumbs+=("$thumb")
    if [ ! -f "$thumb" ] || [ "$file" -nt "$thumb" ]; then
        jobs+=("$file" "$thumb")
    fi
done

# Создаём только недостающие, параллельно на всех ядрах
if [ "${#jobs[@]}" -gt 0 ]; then
    printf '%s\0' "${jobs[@]}" | xargs -0 -n 2 -P "$(nproc)" bash -c 'make_thumb "$1" "$2"' _
fi

[ "$1" = "--cache" ] && exit 0

# Начинаем с текущих обоев
current="$(awww query 2>/dev/null | sed -n 's/.*image: //p' | head -n 1)"
selected=0
for i in "${!files[@]}"; do
    [ "${files[i]}" = "$current" ] && { selected=$i; break; }
done

# Сдвигаем список так, чтобы текущие обои открывались в центре ленты из 7 карточек
count=${#files[@]}
center=3
[ "$count" -lt 7 ] && center=$selected
order=()
for ((n = 0; n < count; n++)); do
    order+=($(((selected - center + n + count) % count)))
done

# rofi возвращает номер выбранной строки, поэтому имена с пробелами не мешают
index="$(
    for i in "${order[@]}"; do
        name="${files[i]##*/}"
        printf '%s\0icon\x1f%s\n' "${name%.*}" "${thumbs[i]}"
    done | rofi -dmenu -i -no-custom -show-icons -format i -selected-row "$center" -theme "$THEME" \
        -kb-move-char-back "" -kb-move-char-forward "" \
        -kb-row-left "Left" -kb-row-right "Right" \
        -me-select-entry "" -me-accept-entry "MousePrimary"
)"

[[ "$index" =~ ^[0-9]+$ ]] || exit 0
awww img "${files[order[index]]}" --transition-type wipe --transition-duration 1
