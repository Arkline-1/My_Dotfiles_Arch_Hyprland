#!/usr/bin/env bash
# Быстрый калькулятор (Enter: скопировать ответ, Esc: закрыть)

THEME="$HOME/.config/rofi/calc.rasi"

# Повторное нажатие бинда закрывает окно
pkill -f '^rofi -show calc .*calc\.rasi' && exit 0

exec rofi -show calc -modi calc -theme "$THEME" \
    -display-calc '󰃬' \
    -terse -no-bold -no-history \
    -hint-welcome "" -hint-result "= " \
    -calc-command "printf %s '{result}' | wl-copy"
