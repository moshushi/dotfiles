local ok, mini_statusline = pcall(require, "mini.statusline")
if not ok then
  return
end

local function setup_lang_highlights()
  vim.api.nvim_set_hl(0, "StatuslineLangEN", { bg = "#504945", fg = "#ebdbb2", bold = true })
  vim.api.nvim_set_hl(0, "StatuslineLangRU", { bg = "#d79921", fg = "#282828", bold = true })
end

setup_lang_highlights()
vim.api.nvim_create_autocmd("ColorScheme", { callback = setup_lang_highlights })

local function section_keymap()
  if vim.bo.iminsert == 1 then
    return "StatuslineLangRU", "   RU"
  end
  return "StatuslineLangEN", "   EN"
end

local function section_unicode()
  if vim.fn.mode() ~= "n" then
    return ""
  end
  return "U+%04B"
end

mini_statusline.setup({
  content = {
    active = function()
      local mode, mode_hl = mini_statusline.section_mode({ trunc_width = 120 })
      local git           = mini_statusline.section_git({ trunc_width = 75 })
      local diagnostics   = mini_statusline.section_diagnostics({ trunc_width = 75 })
      local filename      = mini_statusline.section_filename({ trunc_width = 140 })
      local fileinfo      = mini_statusline.section_fileinfo({ trunc_width = 120 })
      local location      = mini_statusline.section_location({ trunc_width = 75 })
      local lang_hl, lang_str = section_keymap()
      local unicode       = section_unicode()

      return mini_statusline.combine_groups({
        { hl = mode_hl,                  strings = { mode } },
        { hl = "MiniStatuslineDevinfo",  strings = { git, diagnostics } },
        "%<",
        { hl = "MiniStatuslineFilename", strings = { filename } },
        "%=",
        { hl = "MiniStatuslineFileinfo", strings = { fileinfo, unicode } },
        { hl = lang_hl,                  strings = { lang_str } },
        { hl = mode_hl,                  strings = { location } },
      })
    end,
  },
})
