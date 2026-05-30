return {
	{
		"ibhagwan/fzf-lua",
		dependencies = { "nvim-tree/nvim-web-devicons" },
		opts = {},
		config = function()
			local fzf = require("fzf-lua")

			-- ── Files ─────────────────────────────────────────────
			vim.keymap.set("n", "<C-p>", fzf.files, { desc = "Find files" })
			vim.keymap.set("n", "<leader>fr", fzf.oldfiles, { desc = "Recent files" })
			vim.keymap.set("n", "<leader>fe", fzf.resume, { desc = "Resume picker" })

			-- ── Search ────────────────────────────────────────────
			vim.keymap.set("n", "<leader>fg", fzf.live_grep, { desc = "Live grep" })
			vim.keymap.set("n", "<leader>fw", fzf.grep_cword, { desc = "Grep word under cursor" })
			vim.keymap.set("n", "<leader>/", fzf.blines, { desc = "Search current buffer" })

			-- ── Buffers ───────────────────────────────────────────
			vim.keymap.set("n", "<leader><space>", fzf.buffers, { desc = "Buffers" })

			-- ── LSP ───────────────────────────────────────────────
			vim.keymap.set("n", "gd", fzf.lsp_definitions, { desc = "Definitions" })
			vim.keymap.set("n", "gr", fzf.lsp_references, { desc = "References" })
			vim.keymap.set("n", "gI", fzf.lsp_implementations, { desc = "Implementations" })
			vim.keymap.set("n", "<leader>ls", fzf.lsp_document_symbols, { desc = "Document symbols" })
			vim.keymap.set("n", "<leader>lS", fzf.lsp_workspace_symbols, { desc = "Workspace symbols" })

			-- ── Git ───────────────────────────────────────────────
			vim.keymap.set("n", "<leader>gc", fzf.git_commits, { desc = "Git commits" })
			vim.keymap.set("n", "<leader>gb", fzf.git_branches, { desc = "Git branches" })
			vim.keymap.set("n", "<leader>gs", fzf.git_status, { desc = "Git status" })

			-- ── Meta ──────────────────────────────────────────────
			vim.keymap.set("n", "<leader>fh", fzf.helptags, { desc = "Help tags" })
			vim.keymap.set("n", "<leader>fk", fzf.keymaps, { desc = "Keymaps" })
			vim.keymap.set("n", "<leader>fc", fzf.commands, { desc = "Commands" })
		end,
	},
}
