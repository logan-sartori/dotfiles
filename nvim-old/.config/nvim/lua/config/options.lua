-- leader setup
vim.g.mapleader = " "
vim.g.localleader = " "

local opt = vim.opt

-- ui
opt.number = true
opt.relativenumber = true
opt.signcolumn = "yes"
opt.cursorline = true
opt.showmode = false
opt.scrolloff = 8
opt.sidescrolloff = 8
opt.termguicolors = true

-- search
opt.ignorecase = true
opt.smartcase = true
opt.hlsearch = false
opt.incsearch = true

-- indentation
opt.tabstop = 4
opt.shiftwidth = 4
opt.softtabstop = 4
opt.expandtab = true
opt.smartindent = true
opt.breakindent = true

-- files
opt.backup = false
opt.writebackup = false
opt.swapfile = false
opt.undofile = true
opt.undodir = os.getenv("HOME") .. "/.vim/undodir"

-- splits
opt.splitbelow = true
opt.splitright = true

-- other
opt.mouse = "a"
opt.clipboard = "unnamedplus"
opt.timeoutlen = 500
opt.completeopt = "menuone,noselect"

opt.pumheight = 10

vim.diagnostic.config({
	virtual_text = true,
})
