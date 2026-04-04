return {
	{
		"saghen/blink.cmp",
		version = "*",
		opts = {
			keymap = {
				preset = "none", -- disable defaults so we fully control it

				["<C-f>"] = { "accept", "fallback" }, -- accept completion
				["<C-n>"] = { "select_next" }, -- next item
				["<C-p>"] = { "select_prev" }, -- previous item

				-- optional but useful:
				["<C-x>"] = { "hide" }, -- close menu
				["<C-space>"] = { "show" }, -- manually trigger completion
				["<CR>"] = { "accept", "fallback" }, -- enter accepts or falls back
			},
			sources = {
				default = { "lsp", "path", "snippets", "buffer" },
			},
			completion = {
				documentation = { auto_show = true },
			},
		},
	},
}
