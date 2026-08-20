return {
  -- <C-b> belongs to the sidebar now; noice binds it to "Scroll Backward".
  -- Use <C-f>/<C-d>/<C-u> or <PageUp> for scrolling instead.
  {
    "folke/noice.nvim",
    keys = {
      { "<c-b>", false, mode = { "i", "n", "s" } },
    },
  },
  -- Make <C-b> close the sidebar while focused inside it, too. It defaults to
  -- "preview_scroll_up", which does nothing here (the explorer has no preview).
  {
    "folke/snacks.nvim",
    opts = {
      picker = {
        sources = {
          explorer = {
            win = {
              input = { keys = { ["<c-b>"] = { "close", mode = { "i", "n" } } } },
              list = { keys = { ["<c-b>"] = "close" } },
            },
          },
        },
      },
    },
  },
}
