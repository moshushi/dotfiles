local common = require("common")

hl.on("hyprland.start", function()
    -- Панель статуса остается на видеокарте NVIDIA
    hl.exec_cmd("waybar")
    -- hl.exec_cmd("hyprpaper")

    -- Фоновый запуск мессенджера на CPU
    hl.exec_cmd(common.cpu_env .. "AyuGram")

    -- Предзапуск выпадающего терминала и чистого ipython на CPU
    hl.exec_cmd(common.cpu_env .. "alacritty --class dropdown")
    hl.exec_cmd(common.cpu_env .. "alacritty --class calc -e ipython --no-banner --no-confirm-exit")
end)
