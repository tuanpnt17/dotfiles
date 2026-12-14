local scheme = "catppuccin"

require("catppuccin").setup({
  flavour = "mocha",
  transparent_background = true,
  float = {
    transparent = true,
    solid = false,
  },
  custom_highlights = function(c)
    local darken = require("catppuccin.utils.colors").darken
    local hl = {}
    for i, name in ipairs({ "red", "peach", "yellow", "green", "sapphire", "lavender" }) do
      hl["RenderMarkdownH" .. i .. "Bg"] = { bg = darken(c[name], 0.15, c.base) }
    end
    return hl
  end,
})

require("everforest").setup({
  background = "medium",
  transparent_background_level = 2,
  italics = true,
  float_style = "dim",
})

vim.cmd.colorscheme(scheme)
