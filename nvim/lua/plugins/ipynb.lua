return {
  -- Modal Jupyter notebook editor. Edits .ipynb JSON natively instead of doing a
  -- jupytext round-trip, so cell outputs survive a :w.
  --
  -- NOTE: deliberately NOT lazy-loaded on `ft = "ipynb"`, even though that is what
  -- the install docs for most ft-scoped plugins look like. Two reasons:
  --   1. Neovim's builtin filetype.lua maps `ipynb` -> `json`, so an `ft = "ipynb"`
  --      trigger never fires and the plugin would silently never load.
  --   2. The plugin works via a `BufReadCmd *.ipynb` autocmd registered in setup().
  --      That has to exist *before* the buffer is read, and BufReadCmd suppresses the
  --      BufReadPost filetype detection that a lazy ft trigger would depend on.
  -- Upstream's own README spec has no `ft` key for exactly this reason. Eager it is.
  {
    "ajbucci/ipynb.nvim",
    dependencies = {
      "nvim-treesitter/nvim-treesitter",
      "neovim/nvim-lspconfig",
      "folke/snacks.nvim", -- inline image rendering (kitty graphics)
      -- "nvim-tree/nvim-web-devicons", -- optional: language icons in cell borders.
      -- Left off: LazyVim ships mini.icons instead, and this is cosmetic only.
    },
    opts = {},
  },
}
