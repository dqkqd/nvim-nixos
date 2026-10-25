return {
  "lean.nvim",
  ft = "lean",
  after = function()
    require("lean").setup({
      mappings = true,
    })
  end,
}
