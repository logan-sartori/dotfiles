return {
	{
		"nvim-treesitter/nvim-treesitter",
		build = ":TSUpdate",
		config = function()
			-- nvim-treesitter is now mainly for parser installation
			require("nvim-treesitter").setup({
				ensure_installed = {
					"lua",
					"c",
					"cpp",
					"python",
					"javascript",
					"typescript",
					"html",
					"css",
					"json",
					"yaml",
					"bash",
					"vim",
					"vimdoc",
					"go",
				},
				auto_install = true,
			})

			-- Enable treesitter highlighting for all filetypes with a parser
			vim.api.nvim_create_autocmd("FileType", {
				group = vim.api.nvim_create_augroup("TreesitterHighlight", { clear = true }),
				callback = function()
					if pcall(vim.treesitter.start) then
						-- Also enable treesitter-based indentation
						vim.bo.indentexpr = "v:lua.require'nvim-treesitter'.indentexpr()"
					end
				end,
			})
		end,
	},
	{
		"nvim-telescope/telescope.nvim",
		dependencies = {
			"nvim-lua/plenary.nvim",
			"nvim-telescope/telescope-fzf-native.nvim",
		},
		config = function()
			local telescope = require("telescope")
			local builtin = require("telescope.builtin")

			telescope.setup({
				defaults = {
					mappings = {
						i = {
							["<C-u>"] = false,
							["<C-d>"] = false,
						},
					},
				},
			})

			pcall(telescope.load_extension, "fzf")

			vim.keymap.set("n", "<leader>F", function()
				builtin.find_files({ cwd = vim.fn.expand("%:p:h") })
			end)
			vim.keymap.set("n", "<leader>f", builtin.find_files)
			vim.keymap.set("n", "<leader>r", builtin.oldfiles)
			vim.keymap.set("n", "<leader>g", builtin.live_grep)
			vim.keymap.set("n", "<leader>G", function()
				builtin.live_grep({ cwd = vim.fn.expand("%:p:h") })
			end)
            vim.keymap.set("n", "<leader>s", "<cmd>Telescope grep_string<cr>")
			vim.keymap.set("n", "<leader>fh", builtin.help_tags)
			vim.keymap.set("n", "<leader><leader>", builtin.buffers)
			vim.keymap.set("n", "<leader>/", builtin.current_buffer_fuzzy_find)
			vim.keymap.set("n", "<leader>d", builtin.diagnostics)
			vim.keymap.set("n", "<leader>fc", function()
				local actions = require("telescope.actions")
				local action_state = require("telescope.actions.state")
				builtin.colorscheme({
					enable_preview = true,
					attach_mappings = function(prompt_bufnr, map)
						actions.select_default:replace(function()
							local selection = action_state.get_selected_entry()
							actions.close(prompt_bufnr)
							if selection then
								vim.cmd.colorscheme(selection.value)
								require("core.theme").save_theme(selection.value)
							end
						end)
						return true
					end,
				})
			end, { desc = "Colorschemes" })
		end,
	},
	{
		"nvim-telescope/telescope-fzf-native.nvim",
		build = "make",
		cond = vim.fn.executable("make") == 1,
	},
	{ "windwp/nvim-autopairs", event = "InsertEnter", config = true },
	{
		"folke/flash.nvim",
		event = "VeryLazy",
		---@type Flash.Config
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
	{
		"stevearc/conform.nvim",
		config = function()
			require("conform").setup({
				formatters_by_ft = {
					lua = { "stylua" },
					c = { "clang_format" },
					cpp = { "clang_format" },
					python = { "black" },
					javascript = { "prettier" },
					typescript = { "prettier" },
					html = { "prettier" },
					css = { "prettier" },
					json = { "prettier" },
					yaml = { "prettier" },
					markdown = { "prettier" },
				},
				-- format_on_save = {
				-- 	timeout_ms = 500,
				-- 	lsp_fallback = true,
				-- },
			})
			vim.keymap.set("n", "<leader>cf", function()
				require("conform").format({ lsp_fallback = true, async = false, timeout_ms = 3000 })
			end)
		end,
	},
}
