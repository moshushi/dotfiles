local map = vim.keymap.set

-- Экономное открытие командной строки на home row (; <-> :)
map("n", ";", ":", { noremap = true })
map("n", ":", ";", { noremap = true })

-- Управление конфигурацией
map("n", "<leader>sr", ":source $MYVIMRC<CR>", { desc = "Перезагрузить init.lua" })
map("n", "<leader>ec", ":edit $MYVIMRC<CR>", { desc = "Открыть init.lua" })
map("n", "<leader>e", ":Ex<CR>", { desc = "Открыть файловый менеджер (Netrw)" })
map("n", "<leader>l", ":set list!<CR>", { desc = "Переключить невидимые символы" })
map("n", "<Esc>", "<cmd>nohlsearch<CR>", { desc = "Сбросить подсветку поиска" })

-- Бесшовная навигация между сплитами Neovim и панелями Tmux (Ctrl + h/j/k/l)
map("n", "<C-h>", "<C-w>h", { desc = "Окно влево" })
map("n", "<C-j>", "<C-w>j", { desc = "Окно вниз" })
map("n", "<C-k>", "<C-w>k", { desc = "Окно вверх" })
map("n", "<C-l>", "<C-w>l", { desc = "Окно вправо" })

-- Ресайз сплитов стрелками
map("n", "<C-Up>", ":resize +2<CR>", { desc = "Увеличить высоту" })
map("n", "<C-Down>", ":resize -2<CR>", { desc = "Уменьшить высоту" })
map("n", "<C-Left>", ":vertical resize -2<CR>", { desc = "Уменьшить ширину" })
map("n", "<C-Right>", ":vertical resize +2<CR>", { desc = "Увеличить ширину" })

-- Удобный перенос строк в Visual mode без потери выделения
map("v", "J", ":m '>+1<CR>gv=gv", { desc = "Переместить блок вниз" })
map("v", "K", ":m '<-2<CR>gv=gv", { desc = "Переместить блок вверх" })
