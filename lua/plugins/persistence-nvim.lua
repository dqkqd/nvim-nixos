return {
  "persistence.nvim",
  event = { "VimEnter", "BufReadPre" },
  after = function()
    require("persistence").setup()
  end,
}
