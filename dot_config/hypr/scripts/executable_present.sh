#!/usr/bin/env bash
set -euo pipefail

STATE_DIR="/tmp/hypr_present"
mkdir -p "$STATE_DIR"

# Проверяем, существует ли уже виртуальный монитор HEADLESS
HEADLESS_MON=$(hyprctl monitors -j | jq -r '.[] | select(.name | startswith("HEADLESS")) | .name' | head -n 1)

if [ -n "$HEADLESS_MON" ]; then
    # === ВЫКЛЮЧЕНИЕ РЕЖИМА ПРЕЗЕНТАЦИИ ===
    pkill -x wl-mirror || true
    hyprctl output remove "$HEADLESS_MON" >/dev/null
    rm -rf "$STATE_DIR"
    exit 0
fi

# === ВКЛЮЧЕНИЕ РЕЖИМА ПРЕЗЕНТАЦИИ ===
# Запоминаем имя текущего физического монитора
MAIN_MON=$(hyprctl monitors -j | jq -r '.[] | select(.focused == true) | .name')
if [ -z "$MAIN_MON" ]; then
    MAIN_MON=$(hyprctl monitors -j | jq -r '.[0].name')
fi
echo "$MAIN_MON" > "$STATE_DIR/main_mon"

# Создаём виртуальный монитор
hyprctl output create headless >/dev/null
sleep 0.2

# Находим имя созданного HEADLESS монитора
HEADLESS_MON=$(hyprctl monitors -j | jq -r '.[] | select(.name | startswith("HEADLESS")) | .name' | head -n 1)
echo "$HEADLESS_MON" > "$STATE_DIR/headless_mon"

# Задаём 1920x1080@60 справа от основного монитора
hyprctl keyword monitor "$HEADLESS_MON,1920x1080@60,auto,1" >/dev/null

# Жёстко закрепляем 8-й стол за HEADLESS, а остальные столы — за основным монитором
hyprctl keyword workspace "8, monitor:$HEADLESS_MON, default:true" >/dev/null
for ws in 1 2 3 4 5 6 7 9 10; do
    hyprctl keyword workspace "$ws, monitor:$MAIN_MON" >/dev/null
done

# Запускаем окно-видоискатель wl-mirror (правила окна подхватятся из silent_window.lua)
wl-mirror "$HEADLESS_MON" >/dev/null 2>&1 &

# Ждём появления окна и принудительно ставим его в правый верхний угол (1400, 50)
for _ in {1..20}; do
    MIRROR_ADDR=$(hyprctl clients -j | jq -r '.[] | select(.class == "at.yrlf.wl_mirror") | .address' | head -n 1)
    if [ -n "$MIRROR_ADDR" ]; then
        hyprctl dispatch movewindowpixel "exact 1400 50,address:$MIRROR_ADDR" >/dev/null
        break
    fi
    sleep 0.05
done
