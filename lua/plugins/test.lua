return {
  {
    "nvim-neotest/neotest",
    dependencies = {
      "nvim-neotest/nvim-nio",
      "marilari88/neotest-vitest",
      "haydenmeade/neotest-jest",
    },
    opts = function(_, opts)
      opts.adapters = opts.adapters or {}
      vim.list_extend(opts.adapters, {
        require("neotest-vitest"),
        require("neotest-jest")({
          jestCommand = "npx jest",
          jestConfigFile = "jest.config.ts",
          env = { CI = "true" },
          cwd = function()
            return vim.fn.getcwd()
          end,
        }),
      })
    end,
  },
}
