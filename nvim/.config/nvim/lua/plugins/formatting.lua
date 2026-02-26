return {
    {
        "stevearc/conform.nvim",
        opts = {
            formatters_by_ft = {
                lua        = { "stylua" },
                python     = { "black" },
                javascript = { "prettierd" },
                typescript = { "prettierd" },
            },
            format_on_save = {
                timeout_ms = 500,
                lsp_fallback = true,
            },
        }
    },
    {
        "mfussenegger/nvim-lint",
        config = function()
            local lint = require("lint")
            lint.linters_by_ft = {
                python     = { "ruff" },
                javascript = { "eslint_d" },
                typescript = { "eslint_d" },
            }
            vim.api.nvim_create_autocmd({ "BufWritePost", "BufReadPost" }, {
                callback = function() lint.try_lint() end
            })
        end
    }
}
