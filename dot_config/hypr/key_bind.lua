local mod = "SUPER"

-- 1. Базовое управление и запуск приложений
-- Терминал переведён на CPU (0 MiB VRAM); закомментирована версия с GPU-ускорением
-- hl.bind(mod .. " + Return", hl.dsp.exec_cmd("alacritty"))
hl.bind(mod .. " + Return", hl.dsp.exec_cmd("LIBGL_ALWAYS_SOFTWARE=1 alacritty"))
hl.bind(mod .. " + D", hl.dsp.exec_cmd("fuzzel"))
-- Chrome (GPU): отдельный профиль для 4K-видео и WebGL (занимает ~110+ MiB VRAM, закрывать перед стартом bel-server)
hl.bind(mod .. " + SHIFT + B", hl.dsp.exec_cmd("google-chrome-stable --ozone-platform-hint=auto --ozone-platform=wayland --user-data-dir=/home/lis/.config/google-chrome-gpu"))
-- Chrome (CPU): основной профиль без аппаратного ускорения (0 MiB VRAM, работает параллельно с bel-server)
hl.bind(mod .. " + B", hl.dsp.exec_cmd("google-chrome-stable --ozone-platform-hint=auto --ozone-platform=wayland --disable-gpu"))

hl.bind(mod .. " + Q", hl.dsp.window.close())
hl.bind(mod .. " + F", hl.dsp.window.fullscreen({ mode = "fullscreen" }))
hl.bind(mod .. " + V", hl.dsp.window.float({ action = "toggle" }))
hl.bind(mod .. " + E", hl.dsp.layout("togglesplit"))
hl.bind(mod .. " + O", hl.dsp.window.set_prop({ prop = "opaque", value = "toggle" }))

-- 2. Навигация, перемещение и ресайз окон (Vim-ось)
hl.bind(mod .. " + H", hl.dsp.focus({ direction = "left" }))
hl.bind(mod .. " + J", hl.dsp.focus({ direction = "down" }))
hl.bind(mod .. " + K", hl.dsp.focus({ direction = "up" }))
hl.bind(mod .. " + L", hl.dsp.focus({ direction = "right" }))

hl.bind(mod .. " + SHIFT + H", hl.dsp.window.move({ direction = "left" }), { repeating = true })
hl.bind(mod .. " + SHIFT + J", hl.dsp.window.move({ direction = "down" }), { repeating = true })
hl.bind(mod .. " + SHIFT + K", hl.dsp.window.move({ direction = "up" }), { repeating = true })
hl.bind(mod .. " + SHIFT + L", hl.dsp.window.move({ direction = "right" }), { repeating = true })

hl.bind(mod .. " + CTRL + H", hl.dsp.window.resize({ x = -40, y = 0 }), { repeating = true })
hl.bind(mod .. " + CTRL + J", hl.dsp.window.resize({ x = 0, y = 40 }), { repeating = true })
hl.bind(mod .. " + CTRL + K", hl.dsp.window.resize({ x = 0, y = -40 }), { repeating = true })
hl.bind(mod .. " + CTRL + L", hl.dsp.window.resize({ x = 40, y = 0 }), { repeating = true })

hl.bind(mod .. " + Space", function()
	local window = hl.get_active_window()
	if not window then return end
	hl.dispatch(hl.dsp.window.cycle_next({
		floating = not window.floating,
		tiled = window.floating,
	}))
end)

-- Управление окнами мышью (резерв)
hl.bind(mod .. " + mouse:272", hl.dsp.window.drag(), { mouse = true })
hl.bind(mod .. " + mouse:273", hl.dsp.window.resize(), { mouse = true })

-- 3. Семантические рабочие столы (Workspaces 1..10)
for i = 1, 10 do
    local key = i % 10
    hl.bind(mod .. " + " .. key, hl.dsp.focus({ workspace = i }))
    hl.bind(mod .. " + SHIFT + " .. key, hl.dsp.window.move({ workspace = i }))
end

hl.bind(mod .. " + Tab", hl.dsp.focus({ workspace = "previous" }))
hl.bind(mod .. " + mouse_down", hl.dsp.focus({ workspace = "e+1" }))
hl.bind(mod .. " + mouse_up", hl.dsp.focus({ workspace = "e-1" }))

-- 4. Scratchpads (Выпадающие окна с защитой от утечки в эфир HEADLESS)
local function ensure_physical_monitor()
    local active_mon = hl.get_active_monitor()
    if active_mon and active_mon.name and active_mon.name:match("^HEADLESS") then
        -- 1. Находим окно wl-mirror и, если оно в fullscreen («нырке»), сворачиваем обратно в угол
        local mirror = hl.get_window([[class:^(at\.yrlf\.wl_mirror|wl-mirror)$]])
        if mirror and mirror.fullscreen ~= 0 then
            hl.dispatch(hl.dsp.focus({ window = "address:" .. mirror.address }))
            hl.dispatch(hl.dsp.window.fullscreen({ mode = "fullscreen", action = "unset" }))
        end
        -- 2. Переводим фокус на первый доступный физический монитор
        for _, m in ipairs(hl.get_monitors()) do
            if m.name and not m.name:match("^HEADLESS") then
                hl.dispatch(hl.dsp.focus({ monitor = m.name }))
                break
            end
        end
    end
end

-- Выпадающий сверху Alacritty (60% высоты, 95% opacity)
hl.bind(mod .. " + S", function()
    ensure_physical_monitor()
    local drop_win = hl.get_window("class:^(dropdown)$")
    if drop_win then
        hl.dispatch(hl.dsp.workspace.toggle_special("term"))
    else
        hl.exec_cmd("alacritty --class dropdown")
        hl.dispatch(hl.dsp.workspace.toggle_special("term"))
    end
end)

-- Калькулятор ipython в правом верхнем углу (85% opacity)
hl.bind(mod .. " + C", function()
    ensure_physical_monitor()
    local calc_win = hl.get_window("class:^(calc)$")
    if calc_win then
        hl.dispatch(hl.dsp.workspace.toggle_special("calc"))
    else
        hl.exec_cmd("alacritty --class calc -e ipython --no-banner --no-confirm-exit")
        hl.dispatch(hl.dsp.workspace.toggle_special("calc"))
    end
end)

-- Умный бинд для AyuGram (исправлен селектор класса без лишних кавычек)
hl.bind(mod .. " + T", function()
    ensure_physical_monitor()
    local ayu_win = hl.get_window([[class:^(com\.ayugram\.desktop)$]])
    if ayu_win then
        hl.dispatch(hl.dsp.workspace.toggle_special("tg"))
    else
        hl.exec_cmd("AyuGram")
        hl.dispatch(hl.dsp.workspace.toggle_special("tg"))
    end
end)

-- Общий скретчпад (magic)
hl.bind(mod .. " + minus", function()
    ensure_physical_monitor()
    hl.dispatch(hl.dsp.workspace.toggle_special("magic"))
end)
hl.bind(mod .. " + SHIFT + minus", hl.dsp.window.move({ workspace = "special:magic" }))

-- 5. Система, экран и безопасность
hl.bind(mod .. " + P", hl.dsp.exec_cmd("~/.config/hypr/scripts/present.sh"))
hl.bind(mod .. " + SHIFT + X", hl.dsp.exec_cmd('grim -g "$(slurp)" - | wl-copy'))
hl.bind(mod .. " + Escape", hl.dsp.exec_cmd("hyprlock"))
hl.bind(mod .. " + SHIFT + R", hl.dsp.exec_cmd("hyprctl reload"))
hl.bind(mod .. " + SHIFT + E", hl.dsp.exit())

-- 6. Мультимедиа и яркость
hl.bind("XF86AudioRaiseVolume", hl.dsp.exec_cmd("wpctl set-volume -l 1 @DEFAULT_AUDIO_SINK@ 5%+"), { locked = true, repeating = true })
hl.bind("XF86AudioLowerVolume", hl.dsp.exec_cmd("wpctl set-volume @DEFAULT_AUDIO_SINK@ 5%-"), { locked = true, repeating = true })
hl.bind("XF86AudioMute", hl.dsp.exec_cmd("wpctl set-mute @DEFAULT_AUDIO_SINK@ toggle"), { locked = true, repeating = true })
hl.bind("XF86AudioMicMute", hl.dsp.exec_cmd("wpctl set-mute @DEFAULT_AUDIO_SOURCE@ toggle"), { locked = true, repeating = true })
hl.bind("XF86MonBrightnessUp", hl.dsp.exec_cmd("brightnessctl -e4 -n2 set 5%+"), { locked = true, repeating = true })
hl.bind("XF86MonBrightnessDown", hl.dsp.exec_cmd("brightnessctl -e4 -n2 set 5%-"), { locked = true, repeating = true })
hl.bind("XF86AudioNext", hl.dsp.exec_cmd("playerctl next"), { locked = true })
hl.bind("XF86AudioPause", hl.dsp.exec_cmd("playerctl play-pause"), { locked = true })
hl.bind("XF86AudioPlay", hl.dsp.exec_cmd("playerctl play-pause"), { locked = true })
hl.bind("XF86AudioPrev", hl.dsp.exec_cmd("playerctl previous"), { locked = true })
