---@type LazySpec
return {
  "stevearc/oil.nvim",
  -- Must be loaded up front to take over directory buffers (`nvim .`).
  lazy = false,
  opts = {
    default_file_explorer = true,
    view_options = {
      show_hidden = true,
    },
  },
  keys = {
    { "<leader>o", "<cmd>Oil<cr>", desc = "Open Oil file explorer" },
  },
}
