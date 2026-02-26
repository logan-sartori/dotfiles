return {
	{
		"ggml-org/llama.vim",
		init = function()
			vim.g.llama_config = {
				endpoint_fim = "http://localhost:8080/infill",
				auto_fim = false,
				-- Remap accept to Ctrl+F
				keymap_fim_trigger = "<C-l>", -- manually trigger / toggle
				keymap_fim_accept_full = "<C-l>", -- accept full suggestion
				keymap_fim_accept_line = "<C-j>", -- accept just first line
				keymap_fim_accept_word = "<C-e>", -- accept one word

				-- Instruction mode keymaps (optional)
				keymap_inst_trigger = "<leader>lli",
				keymap_inst_accept = "<Tab>",
				keymap_inst_cancel = "<Esc>",
			}

            vim.api.nvim_create_autocmd("ColorScheme", {
                pattern = "*",
                callback = function()
                    vim.api.nvim_set_hl(0, "llama_hl_fim_hint", { fg = "#e0a363", ctermfg = 173, italic = true })
                    vim.api.nvim_set_hl(0, "llama_hl_fim_info", { fg = "#7e98e8", ctermfg = 105 })
                end,
            })
		end,
	},
}
