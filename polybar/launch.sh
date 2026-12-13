#!/usr/bin/env bash
# Завершить все запущенные процессы polybar
killall -q polybar

# Ждем завершения процессов
while pgrep -u $UID -x polybar >/dev/null; do sleep 1; done

# Запускаем бар с именем "main"
polybar main &
