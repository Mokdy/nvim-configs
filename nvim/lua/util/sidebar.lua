-- VSCode-style sidebar handling for the snacks explorer.
--
-- <C-b> toggles the sidebar (from anywhere, including from inside it).

local M = {}

--- Explorer pickers live on the current tab.
local function pickers()
  return Snacks.picker.get({ source = "explorer" })
end

function M.is_open()
  return #pickers() > 0
end

function M.open(opts)
  return Snacks.explorer(vim.tbl_extend("force", { cwd = LazyVim.root() }, opts or {}))
end

function M.close()
  for _, p in ipairs(pickers()) do
    p:close()
  end
end

function M.toggle()
  if M.is_open() then
    M.close()
  else
    M.open()
  end
end

function M.setup()
  local modes = { "n", "i", "v", "t" }
  vim.keymap.set(modes, "<C-b>", M.toggle, { desc = "Toggle Sidebar", silent = true })
end

return M
