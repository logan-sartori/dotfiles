return {
    {
        "ibhagwan/fzf-lua",
        dependencies = { "nvim-tree/nvim-web-devicons" },
        opts = {},
        config = function()
            local fzf = require("fzf-lua")

            -- Files & search
            vim.keymap.set("n", "<leader>ff", fzf.files,           { desc = "Find files" })
            vim.keymap.set("n", "<leader>fg", fzf.live_grep,       { desc = "Live grep" })
            vim.keymap.set("n", "<leader>fe", fzf.resume,          { desc = "Resume picker" })
            vim.keymap.set("n", "<leader><space>", fzf.buffers,    { desc = "Buffers" })
            vim.keymap.set("n", "<leader>fr", fzf.oldfiles,        { desc = "Recent files" })
            vim.keymap.set("n", "<leader>fw", fzf.grep_cword,      { desc = "Grep word under cursor" })
            vim.keymap.set("n", "<leader>/",  fzf.blines,          { desc = "Search current buffer" })

            vim.keymap.set("n", "<leader>fF", function()
                fzf.files({ cwd = vim.fn.expand("%:p:h") })
            end, { desc = "Find files (buf dir)" })
            vim.keymap.set("n", "<leader>fG", function()
                fzf.live_grep({ cwd = vim.fn.expand("%:p:h") })
            end,       { desc = "Live grep" })

            -- LSP
            vim.keymap.set("n", "gr",         fzf.lsp_references,      { desc = "References" })
            vim.keymap.set("n", "gd",         fzf.lsp_definitions,     { desc = "Definitions" })
            vim.keymap.set("n", "<leader>ls", fzf.lsp_document_symbols,  { desc = "Document symbols" })
            vim.keymap.set("n", "<leader>lS", fzf.lsp_workspace_symbols, { desc = "Workspace symbols" })
            vim.keymap.set("n", "<leader>ld", fzf.diagnostics_document, { desc = "Document diagnostics" })

            -- Git
            vim.keymap.set("n", "<leader>gc", fzf.git_commits,  { desc = "Git commits" })
            vim.keymap.set("n", "<leader>gb", fzf.git_branches, { desc = "Git branches" })
            vim.keymap.set("n", "<leader>gs", fzf.git_status,   { desc = "Git status" })

            -- Meta
            vim.keymap.set("n", "<leader>fh", fzf.helptags,  { desc = "Help tags" })
            vim.keymap.set("n", "<leader>fk", fzf.keymaps,   { desc = "Keymaps" })
            vim.keymap.set("n", "<leader>fc", fzf.commands,  { desc = "Commands" })
            vim.keymap.set("n", "<leader>fb", fzf.builtin,   { desc = "FzfLua pickers" })  -- browse all pickers
            vim.keymap.set("n", "<leader>fe", fzf.resume,    { desc = "Resume last picker" })
        end
    }
}
