-- 1. nvim-http-client (heilgar/nvim-http-client) для .http файлов (локальный лидер = Пробел)
local http_ok, http_client = pcall(require, "http_client")
if http_ok then
  http_client.setup({})

  vim.api.nvim_create_autocmd("FileType", {
    pattern = "http",
    callback = function(ev)
      local opts = { buffer = ev.buf }
      vim.keymap.set("n", "<localleader>r", "<cmd>HttpRun<CR>", opts)
      vim.keymap.set("n", "<localleader>a", "<cmd>HttpRunAll<CR>", opts)
      vim.keymap.set("n", "<localleader>i", "<cmd>HttpDryRun<CR>", opts)
      vim.keymap.set("n", "<localleader>c", "<cmd>HttpCopyCurl<CR>", opts)
      vim.keymap.set("n", "<localleader>e", "<cmd>HttpEnv<CR>", opts)
    end,
  })
end


-- 2. Hurl.nvim для .hurl файлов (локальный лидер = Пробел)
local hurl_ok, hurl = pcall(require, "hurl")
if hurl_ok then
  hurl.setup({
    mode = "split",
    auto_close = false,
  })

  vim.api.nvim_create_autocmd("FileType", {
    pattern = "hurl",
    callback = function(ev)
      local opts = { buffer = ev.buf }
      vim.keymap.set("n", "<localleader>r", "<cmd>HurlRunnerAt<CR>", opts)
      vim.keymap.set("n", "<localleader>a", "<cmd>HurlRunner<CR>", opts)
      vim.keymap.set("n", "<localleader>v", "<cmd>HurlVerbose<CR>", opts)
    end,
  })
end

-- 3. Neotest (pytest и go test)
local neotest_ok, neotest = pcall(require, "neotest")
if neotest_ok then
  neotest.setup({
    adapters = {
      require("neotest-python")({
        runner = "pytest",
        args = { "-v" },
      }),
      require("neotest-golang")({}),
    },
  })

  vim.keymap.set("n", "<leader>tr", function() neotest.run.run() end, { desc = "Тест под курсором" })
  vim.keymap.set("n", "<leader>tf", function() neotest.run.run(vim.fn.expand("%")) end, { desc = "Все тесты в файле" })
  vim.keymap.set("n", "<leader>ts", function() neotest.summary.toggle() end, { desc = "Панель результатов тестов" })
  vim.keymap.set("n", "<leader>to", function() neotest.output.open({ enter = true }) end, { desc = "Вывод теста" })
end
