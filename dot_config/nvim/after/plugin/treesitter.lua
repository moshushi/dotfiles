-- Новый API nvim-treesitter для Neovim >= 0.12.4 (ветка main)
-- Требует установленных `tree-sitter-cli` (через mise) и `gcc` (base-devel / build-essential)
local ok, ts = pcall(require, "nvim-treesitter")
if not ok then
  return
end

local parsers = {
  "lua", "vim", "vimdoc", "query",
  "python", "go", "typescript", "javascript", "tsx",
  "http", "hurl", "json", "yaml", "toml",
  "bash", "dockerfile",
  "markdown", "markdown_inline",
}

-- Асинхронная установка недостающих парсеров
ts.install(parsers)

-- Включаем нативную подсветку Neovim 0.12 для всех поддерживаемых языков
vim.api.nvim_create_autocmd("FileType", {
  pattern = parsers,
  callback = function()
    pcall(vim.treesitter.start)
  end,
})
