-- VSCode-style tab (buffer) traversal.
--
-- <C-Tab>   -> walk backwards through recently used buffers
-- <C-S-Tab> -> walk forwards again
--
-- Like VSCode, repeated presses keep walking further down the MRU list; the
-- selection is committed (moved to the front of the list) once you stop for
-- `timeout` ms or start doing something else. Press once and you toggle
-- between the two most recent buffers.

local M = {}

M.opts = {
  mru = true, -- false = plain left-to-right bufferline order
  timeout = 1500, -- ms of idle before the selection is committed
}

local mru = {} -- bufnrs, most recent first
local cycling = false
local index = 1
local timer = nil

local function is_valid(buf)
  return buf ~= nil and vim.api.nvim_buf_is_valid(buf) and vim.bo[buf].buflisted and vim.bo[buf].buftype == ""
end

local function prune()
  local seen, out = {}, {}
  for _, b in ipairs(mru) do
    if is_valid(b) and not seen[b] then
      seen[b] = true
      out[#out + 1] = b
    end
  end
  mru = out
end

--- Move `buf` to the front of the MRU list. No-op while cycling.
function M.touch(buf)
  buf = buf or vim.api.nvim_get_current_buf()
  if cycling or not is_valid(buf) then
    return
  end
  for i, b in ipairs(mru) do
    if b == buf then
      table.remove(mru, i)
      break
    end
  end
  table.insert(mru, 1, buf)
  prune()
end

local function close_timer()
  if timer then
    timer:stop()
    if not timer:is_closing() then
      timer:close()
    end
    timer = nil
  end
end

--- End the current cycle and commit the buffer we landed on.
local function commit()
  close_timer()
  if not cycling then
    return
  end
  cycling = false
  index = 1
  M.touch()
end

local function arm_timer()
  close_timer()
  timer = vim.uv.new_timer()
  timer:start(M.opts.timeout, 0, vim.schedule_wrap(commit))
end

--- Seed the list from the current buffer list on first use.
local function seed()
  prune()
  if #mru == 0 then
    for _, b in ipairs(vim.api.nvim_list_bufs()) do
      if is_valid(b) then
        mru[#mru + 1] = b
      end
    end
  end
  M.touch()
end

local function cycle_mru(step)
  seed()
  if #mru < 2 then
    return
  end
  if not cycling then
    cycling = true
    index = 1
  end
  index = ((index - 1 + step) % #mru) + 1
  local buf = mru[index]
  if buf and vim.api.nvim_buf_is_valid(buf) then
    vim.api.nvim_set_current_buf(buf)
  end
  arm_timer()
end

local function cycle_order(step)
  local ok, bufferline = pcall(require, "bufferline")
  if ok then
    bufferline.cycle(step)
  else
    vim.cmd(step > 0 and "bnext" or "bprevious")
  end
end

local function cycle(step)
  if M.opts.mru then
    cycle_mru(step)
  else
    cycle_order(step)
  end
end

function M.next()
  cycle(1)
end

function M.prev()
  cycle(-1)
end

function M.setup(opts)
  M.opts = vim.tbl_extend("force", M.opts, opts or {})

  local group = vim.api.nvim_create_augroup("vscode_tabs", { clear = true })

  vim.api.nvim_create_autocmd({ "BufEnter", "BufWinEnter" }, {
    group = group,
    callback = function(ev)
      M.touch(ev.buf)
    end,
  })

  -- Anything that isn't another <C-Tab> ends the cycle immediately.
  vim.api.nvim_create_autocmd({ "InsertEnter", "CmdlineEnter", "FocusLost" }, {
    group = group,
    callback = commit,
  })

  vim.api.nvim_create_autocmd({ "BufDelete", "BufWipeout" }, {
    group = group,
    callback = function()
      vim.schedule(prune)
    end,
  })

  local modes = { "n", "i", "v", "t" }
  vim.keymap.set(modes, "<C-Tab>", M.next, { desc = "Next tab (MRU)", silent = true })
  vim.keymap.set(modes, "<C-S-Tab>", M.prev, { desc = "Previous tab (MRU)", silent = true })
  -- Terminals that can't send <C-Tab> (no kitty keyboard protocol) can use these.
  vim.keymap.set(modes, "<M-Tab>", M.next, { desc = "Next tab (MRU)", silent = true })
  vim.keymap.set(modes, "<M-S-Tab>", M.prev, { desc = "Previous tab (MRU)", silent = true })

  M.touch()
end

return M
