-- ============================================================================
-- OFFLINE-SAFE LAZYVIM BOOTSTRAP
-- ============================================================================

local lazypath = vim.fn.stdpath("data") .. "/lazy/lazy.nvim"

-- Do NOT auto-clone lazy.nvim
if not (vim.uv or vim.loop).fs_stat(lazypath) then
  vim.api.nvim_echo({
    { "lazy.nvim is not installed in this profile.\n", "ErrorMsg" },
    { "Install it once while online, then go offline.\n", "WarningMsg" },
    { "Press any key to exit..." },
  }, true, {})
  vim.fn.getchar()
  os.exit(1)
end

vim.opt.rtp:prepend(lazypath)

require("lazy").setup({

  spec = {
    { "LazyVim/LazyVim", import = "lazyvim.plugins" },
    { import = "plugins" },
  },

  defaults = {
    lazy = false,
    version = "*",
  },

  install = {
    missing = false,
    colorscheme = { "tokyonight", "habamax" },
  },

  checker = {
    enabled = false,
    notify = false,
  },

  change_detection = {
    enabled = false,
    notify = false,
  },

  performance = {
    rtp = {
      disabled_plugins = {
        "gzip",
        "tarPlugin",
        "tohtml",
        "tutor",
        "zipPlugin",
      },
    },
  },
})
