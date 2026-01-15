return {
	{
		"nvim-treesitter/nvim-treesitter",
		build = ":TSUpdate",
	},
	{
		"nvim-telescope/telescope.nvim",
		dependencies = { "nvim-lua/plenary.nvim" },
		config = function()
			local telescope = require("telescope.builtin")

			vim.keymap.set("n", "<leader>ff", function()
				telescope.find_files({ cwd = vim.fn.expand("%:p:h") })
			end)

			vim.keymap.set("n", "<leader>fr", telescope.oldfiles)
			vim.keymap.set("n", "<leader>fg", telescope.live_grep)
			vim.keymap.set("n", "<leader>fh", telescope.help_tags)
			vim.keymap.set("n", "<leader><leader>", telescope.buffers)
			vim.keymap.set("n", "<leader>/", telescope.current_buffer_fuzzy_find)
		end,
	},
	{ "windwp/nvim-autopairs", event = "InsertEnter", config = true },
	{
		"stevearc/conform.nvim",
		config = function()
			require("conform").setup({
				formatters_by_ft = {
					lua = { "stylua" },
					c = { "clang_format" },
				},
				format_on_save = true,
			})
			vim.keymap.set("n", "<leader>F", function()
				require("conform").format({ lsp_fallback = true, async = false, timeout_ms = 3000 })
			end)
		end,
	},
}