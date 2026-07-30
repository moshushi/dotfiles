-- Запуск Chrome с нативной поддержкой Wayland напрямую через бинд
local mod="SUPER"
hl.bind(mod .. " + B", hl.dsp.exec_cmd( "google-chrome-stable --ozone-platform-hint=auto --ozone-platform=wayland"))
