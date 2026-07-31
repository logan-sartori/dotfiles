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

			-- captured once, at startup — survives any later :cd/:lcd
			local root_dir = vim.fn.getcwd()

			local function buf_dir()
			  local dir = vim.fn.expand('%:p:h')
			  return dir ~= '' and dir or root_dir
			end

			local function current_query()
			  local resume = fzf.config.__resume_data
			  return resume and resume.last_query or ''
			end

			local function open(picker_name, scope, query)
			  local dir = scope == 'buf' and buf_dir() or root_dir
			  local other = scope == 'buf' and 'root' or 'buf'

			  fzf[picker_name]({
				cwd = dir,
				query = query,
				prompt = string.format('%s (%s) > ', picker_name == 'live_grep' and 'Grep' or 'Files', scope),
				actions = {
				  ['ctrl-g'] = function()
					open(picker_name, other, current_query())
				  end,
				},
			  })
			end

			vim.keymap.set('n', '<C-f>', function() open('files', 'buf') end,
			  { desc = 'Files: buf-dir (C-g toggles root)' })

			vim.keymap.set('n', '<C-g>', function() open('live_grep', 'buf') end,
			  { desc = 'Grep: buf-dir (C-g toggles root)' })
			-- ── Files ─────────────────────────────────────────────
			vim.keymap.set("n", "<leader>fr", fzf.oldfiles, { desc = "Recent files" })
			vim.keymap.set("n", "<leader>fq", fzf.quickfix, { desc = "Commands" })
			vim.keymap.set("n", "<leader>.", fzf.resume, { desc = "Resume picker" })

			-- ── Search ────────────────────────────────────────────
			vim.keymap.set("n", "<leader>sw", fzf.grep_cword, { desc = "Grep word under cursor" })
			vim.keymap.set("n", "<leader>/", fzf.blines, { desc = "Search current buffer" })

			-- ── Buffers ───────────────────────────────────────────
			vim.keymap.set("n", "<leader><leader>", fzf.buffers, { desc = "Buffers" })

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
