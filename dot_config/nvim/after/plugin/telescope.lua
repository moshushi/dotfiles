-- Требует установленных `ripgrep` (rg) и `fd` (установлены через mise)
local ok, telescope = pcall(require, "telescope")
if not ok then
  return
end

telescope.setup({
  defaults = {
    prompt_prefix = "   ",
    selection_caret = " ",
    path_display = { "smart" },
    file_ignore_patterns = { "^%.git/", "^%.venv/", "node_modules/", "__pycache__/" },
    mappings = {
      i = {
        ["<C-n>"] = "move_selection_next",
        ["<C-p>"] = "move_selection_previous",
        ["<C-c>"] = "close",
      },
    },
  },
  pickers = {
    find_files = {
      hidden = true, -- Показывать скрытые файлы (.env, .github, .devcontainer и др.)
    },
  },
})

local builtin = require("telescope.builtin")
vim.keymap.set("n", "<leader>ff", builtin.find_files, { desc = "Поиск файлов" })
vim.keymap.set("n", "<leader>fg", builtin.live_grep, { desc = "Поиск по тексту (ripgrep)" })
vim.keymap.set("n", "<leader>fb", builtin.buffers, { desc = "Открытые буферы" })
vim.keymap.set("n", "<leader>fh", builtin.help_tags, { desc = "Справка Neovim" })
vim.keymap.set("n", "<leader>fd", builtin.diagnostics, { desc = "Ошибки и предупреждения LSP" })
