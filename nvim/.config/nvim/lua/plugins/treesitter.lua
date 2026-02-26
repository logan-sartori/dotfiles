return {
    {
        "nvim-treesitter/nvim-treesitter",
        build = ":TSUpdate",
        config = function()
        end
    },
    {
        "nvim-treesitter/nvim-treesitter-context",
        opts = { max_lines = 3 }
    }
}
