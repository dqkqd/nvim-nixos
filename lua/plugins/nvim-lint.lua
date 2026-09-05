return {
  "nvim-lint",
  event = { "BufWritePost", "BufReadPost" },
  after = function()
    local lint = require("lint")
    lint.linters_by_ft = {
      nix = { "deadnix" },
      lua = { "luacheck" },
      toml = { "tombi" },
      javascript = { "eslint" },
      typescript = { "eslint" },
      svelte = { "eslint" },
      markdown = { "markdownlint-cli2" },
      go = { "golangcilint" },
      elixir = { "credo" },
      haskell = { "hlint" },
    }
    vim.api.nvim_create_autocmd({ "BufWritePost", "BufReadPost" }, {
      callback = function()
        lint.try_lint()
      end,
    })
  end,
}
