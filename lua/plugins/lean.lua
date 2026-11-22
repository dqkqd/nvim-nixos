return {
  "lean.nvim",
  ft = "lean",
  after = function()
    require("lean").setup({
      mappings = true,
      infoview = {
        orientation = "horizontal",
      },
    })
  end,
}
