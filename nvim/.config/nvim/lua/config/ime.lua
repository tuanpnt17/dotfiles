if vim.fn.executable("im-select.exe") == 0 then
  return
end

local english = "1033"
local last = english

local group = vim.api.nvim_create_augroup("ime", { clear = true })

vim.api.nvim_create_autocmd("InsertLeave", {
  group = group,
  callback = function()
    vim.system({ "im-select.exe" }, { text = true }, function(res)
      last = vim.trim(res.stdout or "")
      if last ~= english then
        vim.system({ "im-select.exe", english })
      end
    end)
  end,
})

vim.api.nvim_create_autocmd("InsertEnter", {
  group = group,
  callback = function()
    if last ~= english and last ~= "" then
      vim.system({ "im-select.exe", last })
    end
  end,
})
