return {
	{
		"slugbyte/lackluster.nvim",
		lazy = false,
		priority = 1000,
		init = function()
			vim.cmd.colorscheme("lackluster-dark")
		end,
	},
	{
		{
			"folke/tokyonight.nvim",
			lazy = false,
			priority = 1000,
			opts = {},
		},
	},
	{ "catppuccin/nvim", name = "catppuccin", priority = 1000 },
	{
		"bjarneo/ash.nvim",
		name = "ash",
	},
}
