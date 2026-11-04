-- Change this to switch colorscheme
local colorscheme = "vague"

return {
	{
		"folke/tokyonight.nvim",
		lazy = colorscheme ~= "tokyonight",
		priority = 1000,
		opts = {
			style = "moon", -- night | storm | moon | day
			transparent = false,
			terminal_colors = true,
			styles = {
				comments = { italic = true },
				keywords = { italic = true },
			},
		},
		config = function(_, opts)
			require("tokyonight").setup(opts)
			if colorscheme == "tokyonight" then
				vim.cmd("colorscheme tokyonight")
			end
		end,
	},
	{
		"catppuccin/nvim",
		name = "catppuccin",
		lazy = colorscheme ~= "catppuccin",
		priority = 1000,
		opts = {
			flavour = "mocha", -- latte | frappe | macchiato | mocha
			transparent_background = false,
			integrations = {
				blink_cmp = true,
				gitsigns = true,
				treesitter = true,
				trouble = true,
				which_key = true,
				mini = { enabled = true },
			},
		},
		config = function(_, opts)
			require("catppuccin").setup(opts)
			if colorscheme == "catppuccin" then
				vim.cmd("colorscheme catppuccin")
			end
		end,
	},
	{
		"rose-pine/neovim",
		name = "rose-pine",
		lazy = colorscheme ~= "rose-pine",
		priority = 1000,
		opts = {
			variant = "main", -- auto | main | moon | dawn
			dark_variant = "main",
			disable_background = false,
			styles = {
				bold = true,
				italic = true,
				transparency = false,
			},
		},
		config = function(_, opts)
			require("rose-pine").setup(opts)
			if colorscheme == "rose-pine" then
				vim.cmd("colorscheme rose-pine")
			end
		end,
	},
	{
		"rebelot/kanagawa.nvim",
		lazy = colorscheme ~= "kanagawa",
		priority = 1000,
		opts = {
			theme = "wave", -- wave | dragon | lotus
			transparent = false,
			terminal_colors = true,
			styles = {
				comments = { italic = true },
				keywords = { bold = true },
			},
		},
		config = function(_, opts)
			require("kanagawa").setup(opts)
			if colorscheme == "kanagawa" then
				vim.cmd("colorscheme kanagawa")
			end
		end,
	},
	{
		"ellisonleao/gruvbox.nvim",
		lazy = colorscheme ~= "gruvbox",
		priority = 1000,
		opts = {
			contrast = "hard", -- soft | medium | hard
			transparent_mode = false,
			italic = {
				strings = false,
				comments = true,
				operators = false,
				folds = true,
			},
		},
		config = function(_, opts)
			require("gruvbox").setup(opts)
			if colorscheme == "gruvbox" then
				vim.cmd("colorscheme gruvbox")
			end
		end,
	},
	{
		"shaunsingh/nord.nvim",
		lazy = colorscheme ~= "nord",
		priority = 1000,
		config = function()
			vim.g.nord_contrast = true
			vim.g.nord_borders = true
			vim.g.nord_italic = true
			vim.g.nord_bold = true
			if colorscheme == "nord" then
				vim.cmd("colorscheme nord")
			end
		end,
	},
	{
		"neanias/everforest-nvim",
		lazy = colorscheme ~= "everforest",
		priority = 1000,
		opts = {
			style = "medium", -- soft | medium | hard
			background = "dark",
			transparent_background_level = 0,
			italics = true,
			disable_italic_comments = false,
		},
		config = function(_, opts)
			require("everforest").setup(opts)
			if colorscheme == "everforest" then
				vim.cmd("colorscheme everforest")
			end
		end,
	},
	{
		"EdenEast/nightfox.nvim",
		lazy = colorscheme ~= "nightfox",
		priority = 1000,
		opts = {
			options = {
				transparent = false,
				terminal_colors = true,
				styles = {
					comments = "italic",
					keywords = "bold",
				},
			},
		},
		config = function(_, opts)
			require("nightfox").setup(opts)
			if colorscheme == "nightfox" then
				vim.cmd("colorscheme carbonfox") -- nightfox | dayfox | dawnfox | duskfox | nordfox | carbonfox | terafox
			end
		end,
	},
	{
		"nyoom-engineering/oxocarbon.nvim",
		lazy = colorscheme ~= "oxocarbon",
		priority = 1000,
		config = function()
			if colorscheme == "oxocarbon" then
				vim.cmd("colorscheme oxocarbon")
			end
		end,
	},
	{
		"vague-theme/vague.nvim",
		lazy = false, -- make sure we load this during startup if it is your main colorscheme
		priority = 1000, -- make sure to load this before all the other plugins
		config = function()
			-- NOTE: you do not need to call setup if you don't want to.
			require("vague").setup({

				-- optional configuration here
			})
		end,
	},
	{
	    "oskarnurm/koda.nvim",
	    lazy = false, -- make sure we load this during startup if it is your main colorscheme
	    priority = 1000, -- make sure to load this before all the other start plugins
	    config = function()
	        require("koda").setup({
				transparent = false, -- enable for transparent backgrounds

				-- Set the variants to use when auto-switching based on vim.o.background
				-- Valid values: 'dark', 'light', 'moss', 'glade'
				theme = {
				  dark = "dark",
				  light = "light",
				},

				-- Automatically enable highlights only for plugins installed by your plugin manager
				-- Currently only supports `lazy.nvim`, `mini.deps` and `vim.pack`
				auto = true,  -- disable to load ALL available plugin highlights

				cache = true, -- caches the theme for better performance

				-- Style to be applied to different syntax groups
				-- Common use case would be to set either `italic = true` or `bold = true` for a desired group
				-- See `:help nvim_set_hl` for more valid values
				styles = {
				   functions = { bold = true },
				   keywords  = {},
				   comments  = {},
				   strings   = {},
				   constants = {}, -- includes numbers, booleans
				},

				-- Override colors for the active variant
				-- Available keys (e.g., 'func') can be found in lua/koda/palette/
				colors = {
				  -- func = "#4078F2",
				  -- keyword = "#A627A4",
				  const = "#DEE2FF",
				},

				-- You can modify or extend highlight groups using the `on_highlights` configuration option
				-- Any changes made take effect when highlights are applied
				on_highlights = function(hl, c)
				  -- hl.LineNr = { fg = c.info } -- change a specific highlight to use a different palette color
				  -- hl.Comment = { fg = c.emphasis, italic = true } -- modify a syntax group (add bold, italic, etc)
				  -- hl.RainbowDelimiterRed = { fg = "#fb2b2b" } -- add a custom highlight group for another plugin
				end,
			})
	        vim.cmd("colorscheme koda")
	    end,
	},
}
