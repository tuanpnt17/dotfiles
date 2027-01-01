require("zen-mode").setup({
  window = {
    backdrop = 1,
    width = 0.9,
    height = 1,
    options = {
      number = true,
      relativenumber = true,
      signcolumn = "yes",
    },
  },
  plugins = {
    tmux = { enabled = false },
    twilight = { enabled = true },
  },
})

vim.keymap.set("n", "<leader>z", "<cmd>ZenMode<cr>", { desc = "Zen Mode" })
