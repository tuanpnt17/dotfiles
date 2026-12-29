local schemes = { "catppuccin-mocha", "everforest", "tokyonight-night", "rose-pine", "kanagawa" }
local state_file = vim.fn.stdpath("state") .. "/colorscheme"

require("catppuccin").setup({
  flavour = "mocha",
  transparent_background = true,
  float = {
    transparent = true,
    solid = false,
  },
  custom_highlights = function(c)
    local darken = require("catppuccin.utils.colors").darken
    local hl = { InclineNormal = { bg = c.pink, fg = c.base } }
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
  on_highlights = function(hl, p)
    for _, name in ipairs({ "NormalFloat", "FloatBorder", "FloatTitle" }) do
      hl[name] = vim.tbl_extend("force", hl[name], { bg = p.none })
    end
  end,
})

require("tokyonight").setup({
  transparent = true,
  styles = { sidebars = "transparent", floats = "transparent" },
})

require("rose-pine").setup({
  styles = { transparency = true },
})

require("kanagawa").setup({
  transparent = true,
  colors = { theme = { all = { ui = { bg_gutter = "none", float = { bg = "none", bg_border = "none" } } } } },
})

vim.api.nvim_create_autocmd("ColorScheme", {
  callback = function(ev)
    vim.api.nvim_set_hl(0, "@lsp.type.extensionMethod", { link = "@lsp.type.method" })
    vim.api.nvim_set_hl(0, "@lsp.type.recordClass", { link = "@lsp.type.class" })
    vim.api.nvim_set_hl(0, "@lsp.type.recordStruct", { link = "@lsp.type.struct" })
    vim.api.nvim_set_hl(0, "@lsp.type.delegate", { link = "@lsp.type.class" })
    vim.api.nvim_set_hl(0, "@lsp.type.controlKeyword", { link = "@lsp.type.keyword" })
    vim.fn.writefile({ ev.match }, state_file)
  end,
})

local saved = vim.fn.filereadable(state_file) == 1 and vim.fn.readfile(state_file)[1]
vim.cmd.colorscheme(vim.tbl_contains(schemes, saved) and saved or schemes[1])

vim.keymap.set("n", "<leader>uc", function()
  require("fzf-lua").colorschemes({ colors = vim.deepcopy(schemes) })
end, { desc = "Switch colorscheme" })
