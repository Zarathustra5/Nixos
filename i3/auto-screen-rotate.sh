#!/usr/bin/env bash
# Автоматический поворот экрана и сенсорного ввода для ThinkPad X1 Yoga

DISPLAYNAME="eDP-1"

rotate_all() {
    local screen_orientation="$1" # normal, inverted, left, right
    local wacom_orientation="$2"  # none, half, ccw, cw

    # Поворот дисплея
    xrandr --output "$DISPLAYNAME" --rotate "$screen_orientation"

    # Поворот пера, ластика и тачскрина
    if command -v xsetwacom >/dev/null 2>&1; then
        xsetwacom --list dev | awk -F'\t' '{print $1}' | while read -r device; do
            xsetwacom set "$device" rotate "$wacom_orientation" 2>/dev/null
        done
    fi
}

monitor-sensor | while read -r line; do
    case "$line" in
        *"orientation changed: normal"*)
            rotate_all normal none
            i3-msg "bar mode dock" ;;
        *"orientation changed: bottom-up"*)
            rotate_all inverted half
            i3-msg "bar mode dock" ;;
        *"orientation changed: left-up"*)
            rotate_all left ccw
            i3-msg "bar mode invisible" ;;
        *"orientation changed: right-up"*)
            rotate_all right cw
            i3-msg "bar mode invisible" ;;
    esac
done
