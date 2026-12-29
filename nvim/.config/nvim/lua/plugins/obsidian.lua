-- obsidian.nvim
local workspace = { name = "notes", path = vim.fn.expand(vim.env.NOTES_DIR or "~/vaults/personal") }

vim.fn.mkdir(workspace.path, "p")

local function note_id(title)
  local id = (title or ""):gsub('[\\/:*?"<>|]', "-"):gsub("%s+", " ")
  id = vim.trim(id)
  return id ~= "" and id or tostring(os.time())
end

require("obsidian").setup({
  legacy_commands = false,
  completion = { min_chars = 1 },
  picker = { name = "fzf-lua" },
  workspaces = { workspace },
  notes_subdir = "Inbox",
  new_notes_location = "notes_subdir",
  note_id_func = note_id,
  daily_notes = {
    folder = "Journal",
    alias_format = "MMMM D, YYYY",
    default_tags = { "daily" },
    workdays_only = false,
  },
  footer = { enabled = false },
  ui = { enable = false },
})

for lhs, cmd in pairs({
  n = "new",
  o = "quick_switch",
  s = "search",
  t = "today",
  y = "yesterday",
  m = "tomorrow",
  d = "dailies",
  g = "tags",
  b = "backlinks",
  l = "links",
  c = "toc",
  T = "template",
  r = "rename",
  p = "paste_img",
  x = "toggle_checkbox",
}) do
  vim.keymap.set("n", "<leader>o" .. lhs, "<cmd>Obsidian " .. cmd .. "<cr>", { desc = "Obsidian " .. cmd })
end
vim.keymap.set("x", "<leader>ol", ":Obsidian link<cr>", { desc = "Obsidian link" })
vim.keymap.set("x", "<leader>on", ":Obsidian link_new<cr>", { desc = "Obsidian link_new" })
vim.keymap.set("x", "<leader>oe", ":Obsidian extract_note<cr>", { desc = "Obsidian extract_note" })

-- render-markdown.nvim
require("render-markdown").setup({
  completions = {
    lsp = { enabled = true },
    blink = { enabled = true },
  },
  win_options = { conceallevel = { rendered = 2 } },
  code = { border = "thin" },
})

-- markdown-preview.nvim
vim.g.mkdp_theme = "dark"
vim.g.mkdp_echo_preview_url = 1
vim.g.mkdp_browser = vim.fn.expand("~/.local/bin/mkdp-zen")

