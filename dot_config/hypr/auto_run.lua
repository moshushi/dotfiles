hl.on("hyprland.start", function()
    -- Панель статуса и обои (статичный маскот через hyprpaper.conf)
    hl.exec_cmd("waybar")
    -- hl.exec_cmd("hyprpaper")

    -- Фоновый запуск мессенджера (правило в silent_window.lua спрячет его в special:tg)
    hl.exec_cmd("LIBGL_ALWAYS_SOFTWARE=1 AyuGram")

    -- Предзапуск выпадающего терминала и чистого ipython в скрытые скретчпады
    hl.exec_cmd("LIBGL_ALWAYS_SOFTWARE=1 alacritty --class dropdown")
    hl.exec_cmd("LIBGL_ALWAYS_SOFTWARE=1 alacritty --class calc -e ipython --no-banner --no-confirm-exit")
end)
