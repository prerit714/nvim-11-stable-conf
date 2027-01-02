---@type LazySpec
return {
  {
    "ellisonleao/gruvbox.nvim",
    priority = 1000,
    config = function()
      ---@diagnostic disable-next-line: missing-fields
      require("gruvbox").setup({
        transparent_mode = false,
      })

      vim.o.background = "dark"

      vim.cmd.colorscheme("gruvbox")
    end,
  },
}
