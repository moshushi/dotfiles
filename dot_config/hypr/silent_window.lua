---------------------------------
---- SCRATCHPADS & WINDOW RULES ----
---------------------------------

-- 1. Правило окна для AyuGram (сохранено из оригинальной конфигурации)
hl.window_rule({
    name = "ayugram-scratchpad",
    match = {
        class = "^(com\\.ayugram\\.desktop)$",
    },
    float = true,
    size = "monitor_w*0.95 monitor_h*0.95",
    center = true,
    workspace = "special:tg silent",
    no_initial_focus = true,
    suppress_event = "maximize fullscreen",
})

-- 2. Выпадающий сверху Alacritty (Super + S): 85% ширина, 60% высота, 5% прозрачности
hl.window_rule({
    name = "dropdown-terminal",
    match = {
        class = "^(dropdown)$",
    },
    workspace = "special:term silent",
    float = true,
    size = "monitor_w*0.85 monitor_h*0.60",
    move = "monitor_w*0.075 monitor_h*0.035",
    opacity = "0.95 0.95",
    animation = "slide top",
})

-- 3. Компактный ipython-калькулятор в правом нижнем углу (Super + C): 15% прозрачности, выплывает слева
hl.window_rule({
    name = "ipython-calc",
    match = {
        class = "^(calc)$",
    },
    workspace = "special:calc silent",
    float = true,
    size = "monitor_w*0.40 monitor_h*0.38",
    move = "monitor_w*0.58 monitor_h*0.60",
    opacity = "0.85 0.85",
    animation = "slide right",
})

-- 4. Окно-видоискатель презентации wl-mirror (Super + P): правый верхний угол, поверх всех столов
hl.window_rule({
    name = "wl-mirror-preview",
    match = {
        class = "^(at\\.yrlf\\.wl_mirror)$",
    },
    float = true,
    size = "500 280",
    move = "1400 50",
    no_initial_focus = true,
})
