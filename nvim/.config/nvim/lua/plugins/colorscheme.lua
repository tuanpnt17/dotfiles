local schemes = { "catppuccin-mocha", "everforest", "tokyonight-night", "rose-pine", "kanagawa" }
local state_file = vim.fn.stdpath("state") .. "/colorscheme"
local tmux_file = vim.fn.stdpath("state") .. "/tmux-theme.conf"
local osc_file = vim.fn.stdpath("state") .. "/theme.osc"
local delta_file = vim.fn.stdpath("state") .. "/delta.gitconfig"
local bat_dir = vim.fn.stdpath("state") .. "/bat"
local bat_timer = assert(vim.uv.new_timer())

local syntax_scopes = {
  { "Comment", "comment, punctuation.definition.comment" },
  { "String", "string, punctuation.definition.string" },
  { "@string.escape", "constant.character.escape" },
  { "Number", "constant.numeric" },
  { "Boolean", "constant.language" },
  { "Constant", "constant.other, entity.name.constant" },
  { "Keyword", "keyword, storage" },
  { "@operator", "keyword.operator" },
  { "Function", "entity.name.function, support.function, variable.function" },
  { "Type", "entity.name.type, entity.name.class, entity.name.struct, entity.name.enum, entity.name.interface, entity.other.inherited-class, support.type, support.class" },
  { "@module", "entity.name.namespace" },
  { "@variable.parameter", "variable.parameter" },
  { "@variable.builtin", "variable.language" },
  { "@property", "variable.other.member, support.type.property-name, meta.mapping.key string" },
  { "@tag", "entity.name.tag" },
  { "@tag.attribute", "entity.other.attribute-name" },
  { "@punctuation.delimiter", "punctuation.separator, punctuation.terminator, punctuation.accessor" },
  { "@punctuation.bracket", "punctuation.section" },
  { "Title", "markup.heading, entity.name.section" },
  { "@markup.raw", "markup.raw" },
  { "@markup.link", "markup.underline.link" },
  { "Added", "markup.inserted" },
  { "Removed", "markup.deleted" },
}

local backgrounds = {
  ["catppuccin-mocha"] = "#1e1e2e",
  everforest = "#2d353b",
  ["tokyonight-night"] = "#1a1b26",
  ["rose-pine"] = "#191724",
  kanagawa = "#1f1f28",
}

local function hl_color(group, attr)
  local color = vim.api.nvim_get_hl(0, { name = group, link = false })[attr]
  return color and ("#%06x"):format(color)
end

local function sync_terminal()
  local bg, fg = backgrounds[vim.g.colors_name], hl_color("Normal", "fg")
  local palette = {}
  for i = 0, 15 do
    palette[i] = vim.g["terminal_color_" .. i]
  end
  palette[0] = bg or palette[0]
  palette[7] = fg or palette[7]
  palette[15] = fg or palette[15]
  palette[8] = hl_color("Comment", "fg") or palette[8]
  palette[16] = hl_color("lualine_b_normal", "bg")
  local osc = {}
  for i = 0, 16 do
    if palette[i] then
      table.insert(osc, ("\27]4;%d;%s\a"):format(i, palette[i]))
    end
  end
  if fg then
    table.insert(osc, ("\27]10;%s\a"):format(fg))
  end
  if bg then
    table.insert(osc, ("\27]11;%s\a"):format(bg))
  end
  local seq = table.concat(osc)
  vim.fn.writefile({ seq }, osc_file, "b")
  if vim.env.TMUX then    seq = "\27Ptmux;" .. seq:gsub("\27", "\27\27") .. "\27\\"
  end
  vim.api.nvim_ui_send(seq)
end

local function sync_bat()
  local function entry(scope, settings)
    local xml = {}
    for _, kv in ipairs(settings) do
      table.insert(xml, ("<key>%s</key><string>%s</string>"):format(kv[1], kv[2]))
    end
    local head = scope and ("<key>scope</key><string>%s</string>"):format(scope) or ""
    return ("<dict>%s<key>settings</key><dict>%s</dict></dict>"):format(head, table.concat(xml))
  end

  local rules = {
    entry(nil, {
      { "foreground", hl_color("Normal", "fg") },
      { "background", backgrounds[vim.g.colors_name] or "#000000" },
      { "gutterForeground", hl_color("Comment", "fg") },
      { "lineHighlight", hl_color("lualine_b_normal", "bg") },
    }),
  }
  for _, rule in ipairs(syntax_scopes) do
    local hl = vim.api.nvim_get_hl(0, { name = rule[1], link = false })
    if hl.fg then
      local style = (hl.bold and "bold " or "") .. (hl.italic and "italic" or "")
      table.insert(rules, entry(rule[2], { { "foreground", ("#%06x"):format(hl.fg) }, { "fontStyle", style } }))
    end
  end
  local theme = '<?xml version="1.0" encoding="UTF-8"?>\n<plist version="1.0"><dict><key>name</key><string>nvim</string><key>settings</key><array>\n'
    .. table.concat(rules, "\n")
    .. "\n</array></dict></plist>"

  bat_timer:start(200, 0, vim.schedule_wrap(function()
    local path = bat_dir .. "/themes/nvim.tmTheme"
    if vim.fn.filereadable(path) == 1 and table.concat(vim.fn.readfile(path), "\n") == theme then
      return
    end
    vim.fn.mkdir(bat_dir .. "/themes", "p")
    vim.fn.writefile(vim.split(theme, "\n"), path)
    vim.system({ "bat", "cache", "--build", "--source", bat_dir })
  end))
end

local function sync_delta()
  local add, del, muted = hl_color("DiffAdd", "bg"), hl_color("DiffDelete", "bg"), "brightblack"
  if not (add and del) then
    return
  end
  vim.fn.writefile({
    "[delta]",
    "\tsyntax-theme = nvim",
    ('\tminus-style = syntax "%s"'):format(del),
    "\tminus-emph-style = bold reverse red",
    ('\tplus-style = syntax "%s"'):format(add),
    "\tplus-emph-style = bold reverse green",
    "\tfile-style = blue",
    "\tline-numbers-minus-style = bold red",
    "\tline-numbers-plus-style = bold green",
    "\thunk-header-line-number-style = bold white",
    "\tline-numbers-left-style = " .. muted,
    "\tline-numbers-right-style = " .. muted,
    "\tline-numbers-zero-style = " .. muted,
    "\tfile-decoration-style = " .. muted,
    "\tcommit-decoration-style = " .. muted .. " bold box ul",
    "\thunk-header-decoration-style = " .. muted .. " box ul",
  }, delta_file)
end

local function sync_tmux()
  local lines = {}
  for name, src in pairs({
    accent = { "lualine_a_normal", "bg" },
    on_accent = { "lualine_a_normal", "fg" },
    surface = { "lualine_b_normal", "bg" },
    fg = { "Normal", "fg" },
    muted = { "Comment", "fg" },
  }) do
    local color = hl_color(src[1], src[2])
    if color then
      table.insert(lines, ('set -g @theme_%s "%s"'):format(name, color))
    end
  end
  vim.fn.writefile(lines, tmux_file)
  if vim.env.TMUX then
    vim.system({ "tmux", "source-file", tmux_file })
  end
end

require("catppuccin").setup({
  flavour = "mocha",
  term_colors = true,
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
    vim.fn.writefile({ ev.match }, state_file)
    vim.schedule(function()
      sync_tmux()
      sync_terminal()
      sync_delta()
      sync_bat()
    end)
  end,
})

local saved = vim.fn.filereadable(state_file) == 1 and vim.fn.readfile(state_file)[1]
vim.cmd.colorscheme(vim.tbl_contains(schemes, saved) and saved or schemes[1])

vim.keymap.set("n", "<leader>uc", function()
  require("fzf-lua").colorschemes({ colors = vim.deepcopy(schemes) })
end, { desc = "Switch colorscheme" })
