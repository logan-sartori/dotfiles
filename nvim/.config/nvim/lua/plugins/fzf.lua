return {
	{
		"ibhagwan/fzf-lua",
		dependencies = { "nvim-tree/nvim-web-devicons" },
		config = function()
			local fzf = require("fzf-lua")

			fzf.setup({
				keymap = {
					fzf = {
						true,
						["ctrl-q"] = "select-all+accept"
					}
				}
			})

			local function buf_dir()
				return vim.fn.expand("%:p:h")
			end

			-- ── Files ─────────────────────────────────────────────
			vim.keymap.set("n", "<leader>ff", fzf.files, { desc = "Find files" })
			vim.keymap.set("n", "<leader>fF", function()
				require("fzf-lua").files({ cwd = buf_dir() })
			end, { desc = "Find files" })
			vim.keymap.set("n", "<leader>fr", fzf.oldfiles, { desc = "Recent files" })
			vim.keymap.set("n", "<leader>fq", fzf.quickfix, { desc = "Commands" })
			vim.keymap.set("n", "<leader>.", fzf.resume, { desc = "Resume picker" })

			-- ── Search ────────────────────────────────────────────
			vim.keymap.set("n", "<leader>sg", fzf.live_grep, { desc = "Live grep" })
			vim.keymap.set("n", "<leader>sG", function()
				require("fzf-lua").live_grep({ cwd = buf_dir() })
			end, { desc = "Live grep" })
			vim.keymap.set("n", "<leader>sw", fzf.grep_cword, { desc = "Grep word under cursor" })
			vim.keymap.set("n", "<leader>/", fzf.blines, { desc = "Search current buffer" })

			-- ── Buffers ───────────────────────────────────────────
			vim.keymap.set("n", "<leader>,", fzf.buffers, { desc = "Buffers" })

			-- ── LSP ───────────────────────────────────────────────
			vim.keymap.set("n", "gd", fzf.lsp_definitions, { desc = "Definitions" })
			vim.keymap.set("n", "gr", fzf.lsp_references, { desc = "References" })
			vim.keymap.set("n", "gI", fzf.lsp_implementations, { desc = "Implementations" })
			vim.keymap.set("n", "<leader>ls", fzf.lsp_document_symbols, { desc = "Document symbols" })
			vim.keymap.set("n", "<leader>lS", fzf.lsp_workspace_symbols, { desc = "Workspace symbols" })
			vim.keymap.set("n", "<leader>ld", fzf.diagnostics_document, { desc = "Document Diagnostics" })
			vim.keymap.set("n", "<leader>lD", fzf.diagnostics_workspace, { desc = "Workspace Diagnostics" })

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
