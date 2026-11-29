local augroup = vim.api.nvim_create_augroup("TerminalIDE", { clear = true })

-- ==============================================================================
-- 1. ЗАЩИТА ОТ ГОМОГЛИФОВ (смешанные латинские и кириллические буквы в одном слове)
-- ==============================================================================
local function setup_homoglyph_guard()
  vim.api.nvim_set_hl(0, "MixedCyrillicLatin", { bg = "#fb4934", fg = "#282828", bold = true })
  -- Подсвечивает любую кириллицу, стоящую рядом с латиницей/цифрой/подчёркиванием (например, user_сonfig)
  vim.fn.matchadd(
    "MixedCyrillicLatin",
    [[\([a-zA-Z0-9_]\)\@<=[а-яА-ЯёЁ]\+\|[а-яА-ЯёЁ]\+\([a-zA-Z0-9_]\)\@=]]
  )
end

vim.api.nvim_create_autocmd({ "VimEnter", "BufWinEnter", "ColorScheme" }, {
  group = augroup,
  callback = setup_homoglyph_guard,
})

-- ==============================================================================
-- 2. ИНДИКАЦИЯ РАСКЛАДКИ ЦВЕТОМ КУРСОРА (EN = бежевый, RU = ярко-жёлтый)
-- ==============================================================================
local function update_cursor_by_keymap()
  vim.api.nvim_set_hl(0, "CursorEN", { bg = "#ebdbb2", fg = "#282828" })
  vim.api.nvim_set_hl(0, "CursorRU", { bg = "#fabd2f", fg = "#282828" })

  if vim.bo.iminsert == 1 then
    vim.opt.guicursor = "n-v-c:block-CursorRU,i-ci-ve:ver25-CursorRU"
  else
    vim.opt.guicursor = "n-v-c:block-CursorEN,i-ci-ve:ver25-CursorEN"
  end
end

vim.api.nvim_create_autocmd({ "InsertEnter", "InsertLeave", "OptionSet", "BufEnter" }, {
  group = augroup,
  callback = update_cursor_by_keymap,
})

-- ==============================================================================
-- 3. ПРАВИЛА ДЛЯ КОНКРЕТНЫХ ТИПОВ ФАЙЛОВ
-- ==============================================================================
-- Python: 4 пробела по PEP 8
vim.api.nvim_create_autocmd("FileType", {
  group = augroup,
  pattern = "python",
  callback = function()
    vim.opt_local.shiftwidth = 4
    vim.opt_local.tabstop = 4
  end,
})

-- Markdown (Obsidian): мягкий перенос длинных строк по словам
vim.api.nvim_create_autocmd("FileType", {
  group = augroup,
  pattern = "markdown",
  callback = function()
    vim.opt_local.wrap = true
    vim.opt_local.linebreak = true
  end,
})

-- Подсветка скопированного текста на 150 мс
vim.api.nvim_create_autocmd("TextYankPost", {
  group = augroup,
  callback = function()
    vim.highlight.on_yank({ timeout = 150 })
  end,
})
