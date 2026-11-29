-- 1. Mason (установка LSP-серверов)
local mason_ok, mason = pcall(require, "mason")
local mlsp_ok, mason_lspconfig = pcall(require, "mason-lspconfig")

if mason_ok and mlsp_ok then
  mason.setup()
  mason_lspconfig.setup({
    ensure_installed = {
      "pyright",   -- Python типы и навигация
      "ruff",      -- Python сверхбыстрый линтер/форматтер
      "gopls",     -- Go
      "ts_ls",     -- TypeScript / JS
      "yamlls",    -- YAML / CI манифесты
      "jsonls",    -- JSON
      "bashls",    -- Bash / Zsh скрипты
      "marksman",  -- Markdown / Obsidian ссылки
    },
  })
end

-- 2. Автодополнение blink.cmp
local blink_ok, blink = pcall(require, "blink.cmp")
if blink_ok then
  blink.setup({
    keymap = {
      preset = "default",
      ["<CR>"] = { "accept", "fallback" },
      ["<Tab>"] = { "select_next", "snippet_forward", "fallback" },
      ["<S-Tab>"] = { "select_prev", "snippet_backward", "fallback" },
    },
    appearance = {
      nerd_font_variant = "mono",
    },
    sources = {
      default = { "lsp", "path", "snippets", "buffer" },
    },
    completion = {
      documentation = { auto_show = true, auto_show_delay_ms = 200 },
    },
  })
end

-- 3. Нативный LSP-клиент Neovim 0.12
local servers = { "pyright", "ruff", "gopls", "ts_ls", "yamlls", "jsonls", "bashls", "marksman" }
local capabilities = blink_ok and blink.get_lsp_capabilities() or vim.lsp.protocol.make_client_capabilities()

for _, server in ipairs(servers) do
  vim.lsp.config(server, { capabilities = capabilities })
  vim.lsp.enable(server)
end

-- Хоткеи при подключении LSP к буферу
vim.api.nvim_create_autocmd("LspAttach", {
  callback = function(ev)
    local opts = { buffer = ev.buf }
    vim.keymap.set("n", "gd", vim.lsp.buf.definition, opts)
    vim.keymap.set("n", "gr", vim.lsp.buf.references, opts)
    vim.keymap.set("n", "K", vim.lsp.buf.hover, opts)
    vim.keymap.set("n", "<leader>rn", vim.lsp.buf.rename, opts)
    vim.keymap.set("n", "<leader>ca", vim.lsp.buf.code_action, opts)
    vim.keymap.set("n", "[d", vim.diagnostic.goto_prev, opts)
    vim.keymap.set("n", "]d", vim.diagnostic.goto_next, opts)
  end,
})

-- 4. Автоформатирование при сохранении (conform.nvim)
local conform_ok, conform = pcall(require, "conform")
if conform_ok then
  conform.setup({
    formatters_by_ft = {
      python = { "ruff_organize_imports", "ruff_format" },
      go = { "gofmt" },
      typescript = { "prettier" },
      javascript = { "prettier" },
      json = { "jq" },
      yaml = { "prettier" },
    },
    format_on_save = {
      timeout_ms = 500,
      lsp_fallback = true,
    },
  })
end
