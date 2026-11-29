#!/usr/bin/env bash
set -euo pipefail

STATE_DIR="/tmp/hypr_present"

# Проверяем, активен ли режим презентации
if [ ! -f "$STATE_DIR/main_mon" ]; then
    exit 0
fi

MAIN_MON=$(cat "$STATE_DIR/main_mon")
MIRROR_INFO=$(hyprctl clients -j | jq -c '.[] | select(.class == "at.yrlf.wl_mirror" or .class == "wl-mirror")' | head -n 1)

if [ -z "$MIRROR_INFO" ]; then
    exit 0
fi

MIRROR_ADDR=$(echo "$MIRROR_INFO" | jq -r '.address')
IS_FULLSCREEN=$(echo "$MIRROR_INFO" | jq -r '.fullscreen')

if [ "$IS_FULLSCREEN" -eq 0 ]; then
    # === НЫРОК В ПРЕЗЕНТАЦИЮ ===
    PREV_WS=$(hyprctl monitors -j | jq -r ".[] | select(.name == \"$MAIN_MON\") | .activeWorkspace.id")
    echo "$PREV_WS" > "$STATE_DIR/prev_ws"

    hyprctl --batch "dispatch focuswindow address:$MIRROR_ADDR; dispatch fullscreen 0; dispatch workspace 8" >/dev/null
else
    # === ВЫХОД ИЗ ПРЕЗЕНТАЦИИ ===
    PREV_WS=$(cat "$STATE_DIR/prev_ws" 2>/dev/null || echo "1")

    hyprctl --batch "dispatch focusmonitor $MAIN_MON; dispatch workspace $PREV_WS; dispatch focuswindow address:$MIRROR_ADDR; dispatch fullscreen 0" >/dev/null
fi
