-- Лидер-клавиши: запятая — глобальный лидер, пробел — локальный (для .http/.hurl/тестов)
vim.g.mapleader = ","
vim.g.maplocalleader = " "

-- Системный буфер обмена (Wayland на хосте / OSC 52 в контейнере)
vim.opt.clipboard = "unnamedplus"

-- Отступы по умолчанию (для Python переопределяются на 4 пробела в autocmds.lua)
vim.opt.expandtab = true
vim.opt.shiftwidth = 2
vim.opt.tabstop = 2
vim.opt.smartindent = true

-- Внутренняя русская раскладка (переключение в Insert mode по Ctrl+^)
vim.opt.keymap = "russian-jcukenwin"
vim.opt.iminsert = 0
vim.opt.imsearch = 0

-- Оформление и цвета
vim.opt.termguicolors = true
vim.opt.background = "dark"
vim.opt.cmdheight = 2
vim.opt.cursorline = true
vim.opt.signcolumn = "yes" -- Фиксируем колонку диагностики, чтобы текст не прыгал

-- Разделение окон и скролл
vim.opt.splitright = true
vim.opt.splitbelow = true
vim.opt.scrolloff = 8
vim.opt.updatetime = 250

-- Поиск
vim.opt.ignorecase = true
vim.opt.smartcase = true

-- Невидимые символы
vim.opt.list = true
vim.opt.listchars = {
  tab = "» ",
  trail = "·",
  nbsp = "␣",
  extends = "→",
  precedes = "←",
}

-- Нумерация строк
vim.opt.number = true
-- vim.opt.relativenumber = true
