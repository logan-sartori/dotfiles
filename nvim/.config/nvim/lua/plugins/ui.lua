return {
	{ "slugbyte/lackluster.nvim" },
	{ "vague-theme/vague.nvim" },
	{
		"nvim-lualine/lualine.nvim",
		dependencies = { "nvim-tree/nvim-web-devicons" },
		config = function()
			require("lualine").setup()
		end,
	},
}