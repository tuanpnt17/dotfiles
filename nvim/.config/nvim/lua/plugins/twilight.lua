require("twilight").setup({ treesitter = false })

vim.keymap.set("n", "<leader>ut", "<cmd>Twilight<cr>", { desc = "Toggle twilight" })
