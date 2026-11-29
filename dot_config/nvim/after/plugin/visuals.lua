-- Mini.surround (sa, sd, sr, sf, sF)
local surround_ok, mini_surround = pcall(require, "mini.surround")
if surround_ok then
  mini_surround.setup()
end

-- Hlchunk (подсветка текущего блока отступов)
local hlchunk_ok, hlchunk = pcall(require, "hlchunk")
if hlchunk_ok then
  hlchunk.setup({
    chunk = { enable = true },
    indent = { enable = true },
  })
end

-- Rainbow Delimiters (разноцветные скобки и блоки)
local rainbow_ok, rainbow = pcall(require, "rainbow-delimiters")
if rainbow_ok then
  vim.g.rainbow_delimiters = {
    strategy = {
      [""] = rainbow.strategy["global"],
      common = rainbow.strategy["local"],
    },
    query = {
      [""] = "rainbow-delimiters",
      lua = "rainbow-blocks",
    },
    highlight = {
      "RainbowDelimiterRed",
      "RainbowDelimiterYellow",
      "RainbowDelimiterBlue",
      "RainbowDelimiterOrange",
      "RainbowDelimiterGreen",
      "RainbowDelimiterViolet",
      "RainbowDelimiterCyan",
    },
  }
end
