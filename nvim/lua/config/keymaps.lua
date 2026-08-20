-- Keymaps are automatically loaded on the VeryLazy event
-- Default keymaps that are always set: https://github.com/LazyVim/LazyVim/blob/main/lua/lazyvim/config/keymaps.lua
-- Add any additional keymaps here

-- VSCode-style <C-Tab> / <C-S-Tab> traversal between open buffers (MRU order).
-- Set mru = false for plain left-to-right bufferline order.
require("util.vscode_tabs").setup({ mru = true, timeout = 1500 })

-- VSCode-style <C-b> sidebar toggle, auto-opened alongside the first file.
require("util.sidebar").setup()

-- VSCode-style <C-w>: write the file, then close the tab (buffer) while
-- keeping the window layout. Window commands remain on LazyVim's <leader>w.
vim.keymap.set({ "n", "v" }, "<C-w>", function()
  local buf = vim.api.nvim_get_current_buf()
  if vim.bo[buf].modified and vim.bo[buf].buftype == "" and vim.api.nvim_buf_get_name(buf) ~= "" then
    vim.cmd("silent write")
  end
  Snacks.bufdelete()
end, { desc = "Save and close buffer", silent = true })
