return {
	-- Themes (installed but NOT applied)
	{ "slugbyte/lackluster.nvim" },
	{ "vague-theme/vague.nvim" },
	{ "ellisonleao/gruvbox.nvim" },
	{ "catppuccin/nvim", name = "catppuccin" },
	{ "shaunsingh/nord.nvim" },
	{ "Mofiqul/dracula.nvim" },
	{ "EdenEast/nightfox.nvim" },
	{ "navarasu/onedark.nvim" },
	{ "rebelot/kanagawa.nvim" },
	{ "rose-pine/neovim", name = "rose-pine" },

	-- ✅ ACTIVE THEME (pick ONE)
	{
		"folke/tokyonight.nvim",
		lazy = false, -- load immediately
		priority = 1000, -- load before everything else
		config = true, -- setup() + colorscheme
	},

	-- Statusline
	{
		"nvim-lualine/lualine.nvim",
		dependencies = { "nvim-tree/nvim-web-devicons" },
		config = function()
			require("lualine").setup({})
		end,
	},
}
