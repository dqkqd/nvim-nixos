return {
  "catppuccin-nvim",
  priority = 1000,
  lazy = false,
  after = function()
    require("catppuccin").setup()
    vim.cmd.colorscheme("catppuccin-latte")
  end,
}
