-- Управляется через chezmoi (dot_config/nvim/init.lua)
-- Требует Neovim >= 0.12.4 (встроенный менеджер плагинов vim.pack)

-- 1. Загрузка базового ядра
require("core.options")
require("core.providers")
require("core.keymaps")
require("core.autocmds")
require("core.neovide")

local gh = "https://github.com/"

-- 2. Редактирование системных файлов через sudo (только на хосте)
if vim.uv.os_uname().sysname == "Linux" and not vim.uv.fs_stat("/.dockerenv") then
  vim.pack.add({ gh .. "lambdalisue/vim-suda" })
  vim.g.suda_smart_edit = 1
end

-- 3. Установка плагинов через нативный vim.pack
vim.pack.add({
  -- Тема и UI
  gh .. "ellisonleao/gruvbox.nvim",
  gh .. "nvim-mini/mini.statusline",
  gh .. "nvim-mini/mini.surround",
  gh .. "shellRaining/hlchunk.nvim",
  gh .. "HiPhish/rainbow-delimiters.nvim",

  -- Библиотеки и навигация
  gh .. "nvim-lua/plenary.nvim",
  gh .. "nvim-telescope/telescope.nvim",
  { src = gh .. "ThePrimeagen/harpoon", version = "harpoon2" },

  -- Синтаксис, LSP, автодополнение и форматирование
  gh .. "nvim-treesitter/nvim-treesitter",
  gh .. "mason-org/mason.nvim",
  gh .. "mason-org/mason-lspconfig.nvim",
  gh .. "neovim/nvim-lspconfig",
  { src = gh .. "saghen/blink.cmp", version = "v1.3.1" },
  gh .. "stevearc/conform.nvim",

  -- Стек SDET: REST API (.http / .hurl) и раннер автотестов
  gh .. "heilgar/nvim-http-client",
  gh .. "jellydn/hurl.nvim",
  gh .. "nvim-neotest/neotest",
  gh .. "nvim-neotest/nvim-nio",
  gh .. "antoinemadec/FixCursorHold.nvim",
  gh .. "nvim-neotest/neotest-python",
  gh .. "fredrikaverpil/neotest-golang",
})

-- Применяем тему Gruvbox сразу после загрузки плагинов
pcall(vim.cmd, "colorscheme gruvbox")

-- Конфиги плагинов из after/plugin/*.lua подгружаются Neovim автоматически!
