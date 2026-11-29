-- Отключение неиспользуемых провайдеров (ускоряет старт и убирает предупреждения в :checkhealth)
vim.g.loaded_perl_provider = 0
vim.g.loaded_ruby_provider = 0
vim.g.loaded_node_provider = 0

if vim.uv.os_uname().sysname == "Linux" then
  local custom_venv = vim.fn.expand("~/.local/share/nvim/python-provider/bin/python3")
  if vim.uv.fs_stat(custom_venv) then
    vim.g.python3_host_prog = custom_venv
  else
    -- Фоллбек на Python из mise (работает без ручной настройки и на хосте, и в контейнере)
    vim.g.python3_host_prog = vim.fn.exepath("python3")
  end
end

if vim.uv.os_uname().sysname == "Windows_NT" then
  local local_app_path = os.getenv("LOCALAPPDATA")
  vim.g.python3_host_prog = local_app_path .. "\\nvim-data\\provider-python\\Scripts\\python.exe"
end

-- Явный провайдер буфера обмена OSC 52 внутри Docker-контейнера (не зависит от $TERM)
if vim.uv.fs_stat("/.dockerenv") then
  vim.g.clipboard = {
    name = "OSC 52",
    copy = {
      ["+"] = require("vim.ui.clipboard.osc52").copy("+"),
      ["*"] = require("vim.ui.clipboard.osc52").copy("*"),
    },
    paste = {
      ["+"] = require("vim.ui.clipboard.osc52").paste("+"),
      ["*"] = require("vim.ui.clipboard.osc52").paste("*"),
    },
  }
end
