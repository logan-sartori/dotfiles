return {
	"nvimdev/dashboard-nvim",
	event = "VimEnter",
	config = function()
		require("dashboard").setup({
			-- config
			config = {
				theme = "hyper",
				header = {
					"███╗   ██╗██╗   ██╗██╗███╗   ███╗",
					"████╗  ██║██║   ██║██║████╗ ████║",
					"██╔██╗ ██║██║   ██║██║██╔████╔██║",
					"██║╚██╗██║╚██╗ ██╔╝██║██║╚██╔╝██║",
					"██║ ╚████║ ╚████╔╝ ██║██║ ╚═╝ ██║",
					"╚═╝  ╚═══╝  ╚═══╝  ╚═╝╚═╝     ╚═╝",
				},

				shortcut = {
					{ desc = "  New File", group = "@property", action = "enew", key = "n" },
					{ desc = "󰱼  Find File", group = "Label", action = "Telescope find_files", key = "f" },
					{ desc = "󱋡  Recent", group = "DiagnosticHint", action = "Telescope oldfiles", key = "r" },
				},

				footer = { "Ready to code ⚡" },
			},
		})
	end,
	dependencies = { { "nvim-tree/nvim-web-devicons" } },
}
