return {
	{ "tpope/vim-sleuth" },
	{ "folke/which-key.nvim", opts = {} },
	{ "folke/todo-comments.nvim", opts = {} },
	{ "echasnovski/mini.pairs", opts = {} },
	{ "echasnovski/mini.ai", opts = {} },
	{
		"echasnovski/mini.starter",
		config = function()
			require("mini.starter").setup({
				header = [[
				                                             
				      ████ ██████           █████      ██
				     ███████████             █████ 
				     █████████ ███████████████████ ███   ███████████
				    █████████  ███    █████████████ █████ ██████████████
				   █████████ ██████████ █████████ █████ █████ ████ █████
				 ███████████ ███    ███ █████████ █████ █████ ████ █████
				██████  █████████████████████ ████ █████ █████ ████ ██████
				                                                                      ]],
			})
		end,
	},
	{ "echasnovski/mini.surround", opts = {} },
	{
		"nvim-lualine/lualine.nvim",
		dependencies = { "nvim-tree/nvim-web-devicons" },
		config = function()
			require("lualine").setup()
		end,
	},
	{
		"folke/which-key.nvim",
		event = "VeryLazy",
		opts = {
			-- your configuration comes here
			-- or leave it empty to use the default settings
			-- refer to the configuration section below
		},
		keys = {
			{
				"<leader>?",
				function()
					require("which-key").show({ global = false })
				end,
				desc = "Buffer Local Keymaps (which-key)",
			},
		},
	},
	{
		"folke/trouble.nvim",
		opts = {},
		keys = {
			{ "<leader>xx", "<cmd>Trouble diagnostics toggle<cr>", desc = "Diagnostics" },
			{ "<leader>xb", "<cmd>Trouble diagnostics toggle filter.buf=0<cr>", desc = "Buffer diagnostics" },
		},
	},

	{
		"folke/flash.nvim",
		event = "VeryLazy",
		opts = {},
		keys = {
			{
				"s",
				mode = { "n", "x", "o" },
				function()
					require("flash").jump()
				end,
				desc = "Flash",
			},
			{
				"S",
				mode = { "n", "x", "o" },
				function()
					require("flash").treesitter()
				end,
				desc = "Flash Treesitter",
			},
			{
				"r",
				mode = "o",
				function()
					require("flash").remote()
				end,
				desc = "Remote Flash",
			},
			{
				"R",
				mode = { "o", "x" },
				function()
					require("flash").treesitter_search()
				end,
				desc = "Treesitter Search",
			},
			{
				"<c-s>",
				mode = { "c" },
				function()
					require("flash").toggle()
				end,
				desc = "Toggle Flash Search",
			},
		},
	},
	-- {
	-- 	"folke/snacks.nvim",
	-- 	priority = 1000,
	-- 	lazy = false,
	-- 	opts = {
	-- 		bigfile = { enabled = true },
	-- 		input = { enabled = true },
	-- 		picker = { enabled = true },
	-- 		notifier = { enabled = true },
	-- 		quickfile = { enabled = true },
	-- 		scope = { enabled = true },
	-- 		scroll = { enabled = true },
	-- 	},
	-- },
	{
		"sphamba/smear-cursor.nvim",
		config = function()
			require("smear_cursor").setup({
				-- enabled = false,
				cursor_color = "#ffffff",

				never_draw_over_target = true,

				smear_insert_mode = false,
				min_vertical_distance_smear = 2,
				min_horizontal_distance_smear = 2,

				time_interval = 17, -- ms
				stiffness = 0.9,
				trailing_stiffness = 0.4,
				damping = 0.99, -- stops bouncing

				-- anticipation = 0.2,
				-- distance_stop_animating = 0.6,
			})
		end,
	},
	{ "mbbill/undotree", keys = { { "<leader>uu", "<cmd>UndotreeToggle<cr>", desc = "Undo tree" } } },
	{ "chentoast/marks.nvim", event = "BufReadPre", opts = {} },
	{
		"christoomey/vim-tmux-navigator",
		lazy = false,
		keys = {
			{ "<C-h>", "<cmd>TmuxNavigateLeft<cr>", desc = "Navigate left" },
			{ "<C-j>", "<cmd>TmuxNavigateDown<cr>", desc = "Navigate down" },
			{ "<C-k>", "<cmd>TmuxNavigateUp<cr>", desc = "Navigate up" },
			{ "<C-l>", "<cmd>TmuxNavigateRight<cr>", desc = "Navigate right" },
		},
	},
}
