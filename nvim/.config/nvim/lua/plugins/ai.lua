return {
	{
		"frankroeder/parrot.nvim",
		dependencies = { "ibhagwan/fzf-lua", "nvim-lua/plenary.nvim", "folke/noice.nvim" },
		config = function()
			require("parrot").setup({
				providers = {
					openai = {
						name = "openai",
						api_key = "dummy", -- llama.cpp doesn't check this but can't be empty string in some versions
						endpoint = "http://localhost:8080/v1/chat/completions",
						model_endpoint = "http://localhost:8080/v1/models",
						params = {
							chat = { temperature = 0.7, top_p = 1 },
							command = { temperature = 0.5, top_p = 1 },
						},
						topic = {
							model = "Qwen3.6-35B-A3B-MTP-UD-Q4_K_XL.gguf",
							params = { max_completion_tokens = 64 },
						},
						models = {
							"Qwen3.6-35B-A3B-MTP-UD-Q4_K_XL.gguf",
						},
					},
				},

				-- Explicitly set the model
				chat_model = { name = "Qwen3.6-35B-A3B-MTP-UD-Q4_K_XL.gguf" },
				command_model = { name = "Qwen3.6-35B-A3B-MTP-UD-Q4_K_XL.gguf" },
			})
			local map = vim.keymap.set

			-- Visual selection → rewrite in place
			map("v", "<leader>ar", ":<C-u>'<,'>PrtRewrite<CR>", { desc = "AI: Rewrite" })

			-- Visual selection → append after
			map("v", "<leader>aa", ":<C-u>'<,'>PrtAppend<CR>", { desc = "AI: Append" })

			-- Visual selection → prepend before
			map("v", "<leader>ap", ":<C-u>'<,'>PrtPrepend<CR>", { desc = "AI: Prepend" })

			-- Open a chat (new buffer)
			map("n", "<leader>ac", ":PrtChatNew<CR>", { desc = "AI: New chat" })

			-- Toggle last chat
			map("n", "<leader>at", ":PrtChatToggle<CR>", { desc = "AI: Toggle chat" })

			-- Send visual selection INTO the chat buffer as context
			map("v", "<leader>as", ":<C-u>'<,'>PrtChatPaste<CR>", { desc = "AI: Paste selection to chat" })

			-- Ask about visual selection (opens chat with selection as context)
			map("v", "<leader>aq", ":<C-u>'<,'>PrtChatNew<CR>", { desc = "AI: Chat about selection" })

			-- Switch model
			map("n", "<leader>am", ":PrtModel<CR>", { desc = "AI: Switch model" })

			-- Retry last command
			map("n", "<leader>aR", ":PrtRetry<CR>", { desc = "AI: Retry" })

			-- Stop generation
			map("n", "<leader>ax", ":PrtStop<CR>", { desc = "AI: Stop" })
		end,
	},
}
