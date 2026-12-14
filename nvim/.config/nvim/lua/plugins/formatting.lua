local conform = require("conform")

conform.setup({
  formatters_by_ft = {
    cs = { "csharpier" },
    markdown = { "prettier" },
    ["markdown.mdx"] = { "prettier" },
    vue = { "prettier" },
    typescript = { "prettier" },
    typescriptreact = { "prettier" },
    javascript = { "prettier" },
    javascriptreact = { "prettier" },
    json = { "prettier" },
    jsonc = { "prettier" },
  },
  formatters = {
    prettier = {
      prepend_args = { "--prose-wrap", "preserve" },
    },
  },
})

vim.keymap.set({ "n", "x" }, "<leader>fm", function()
  conform.format({ async = true, lsp_format = "fallback" })
end, { desc = "Format buffer" })

local function format_hunks()
  local buf = vim.api.nvim_get_current_buf()
  local hunks = require("gitsigns").get_hunks(buf)
  if not hunks or #hunks == 0 then
    vim.notify("No hunks to format", vim.log.levels.INFO)
    return
  end
  for i = #hunks, 1, -1 do
    local a = hunks[i].added
    if a.count > 0 then
      local last = a.start + a.count - 1
      local len = #vim.api.nvim_buf_get_lines(buf, last - 1, last, true)[1]
      conform.format({ bufnr = buf, range = { start = { a.start, 0 }, ["end"] = { last, len } } })
    end
  end
end

vim.keymap.set("n", "<leader>fh", format_hunks, { desc = "Format changed hunks" })

