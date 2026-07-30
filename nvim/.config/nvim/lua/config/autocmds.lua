-- Automatically reload buffers when the underlying file changes on disk
-- (e.g. an external tool or agent like opencode edits the file while it's
-- open in Neovim). Relies on `autoread` (set in options.lua) plus frequent
-- `:checktime` triggers, since autoread alone only checks on a few events.
local group = vim.api.nvim_create_augroup("AutoReloadOnChange", { clear = true })

vim.api.nvim_create_autocmd({ "FocusGained", "BufEnter", "CursorHold", "CursorHoldI" }, {
  group = group,
  callback = function()
    if vim.fn.bufname() ~= "" and vim.bo.buftype == "" then
      vim.cmd("checktime")
    end
  end,
})

-- Let you know when a file was reloaded from disk
vim.api.nvim_create_autocmd("FileChangedShellPost", {
  group = group,
  callback = function()
    vim.notify("File changed on disk, reloaded", vim.log.levels.INFO)
  end,
})
