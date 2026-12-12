-- ~/.config/nvim/init.lua  (single file, lazy.nvim, Neovim 0.11+)
--
-- External tools: git, fzf, ripgrep, fd, bat, clangd, tree-sitter CLI + C compiler,
-- a Nerd Font. Optional: lua-language-server, ty.

vim.g.mapleader = ' '
vim.g.maplocalleader = ' '

-------------------------------------------------------------------------------
-- Options
-------------------------------------------------------------------------------
local o = vim.o

o.number = true
o.relativenumber = true
o.signcolumn = 'yes'
o.cursorline = true
o.scrolloff = 8
o.wrap = false
o.breakindent = true
o.termguicolors = true
-- o.winborder = 'rounded'
o.showmode = false
o.list = true
o.listchars = 'tab:» ,trail:·,nbsp:␣'

o.splitright = true
o.splitbelow = true

o.ignorecase = true
o.smartcase = true
o.inccommand = 'split'

o.undofile = true
o.swapfile = false
o.confirm = true
o.autoread = true
o.updatetime = 250
o.timeoutlen = 400
o.exrc = true -- project-local .nvim.lua (Neovim asks before trusting)

o.expandtab = true
o.shiftwidth = 4
o.tabstop = 4

vim.schedule(function() o.clipboard = 'unnamedplus' end) -- scheduled to keep startup fast

-------------------------------------------------------------------------------
-- Keymaps (plugin maps live in their specs; LSP maps in LspAttach)
-------------------------------------------------------------------------------
local map = function(mode, lhs, rhs, desc) vim.keymap.set(mode, lhs, rhs, { desc = desc }) end

map('n', '<Esc>', '<cmd>nohlsearch<cr>', 'Clear search highlight')
map('n', '<leader>w', '<cmd>write<cr>', 'Save')
map('n', '<leader>q', '<cmd>quit<cr>', 'Quit window')
map('n', '<leader>Q', '<cmd>qall<cr>', 'Quit all')
map('v', '<', '<gv', 'Indent left (keep selection)')
map('v', '>', '>gv', 'Indent right (keep selection)')
map('x', '<leader>p', '"_dP', 'Paste without clobbering register')
map('t', '<Esc><Esc>', [[<C-\><C-n>]], 'Terminal normal mode')

map('n', 'n', 'nzzzv', 'Next match (centered)')
map('n', 'N', 'Nzzzv', 'Prev match (centered)')
map('n', '<C-d>', '<C-d>zz', 'Half page down (centered)')
map('n', '<C-u>', '<C-u>zz', 'Half page up (centered)')

map('n', '<leader>-', '<cmd>split<cr>', 'Split horizontal')
map('n', '<leader>|', '<cmd>vsplit<cr>', 'Split vertical')

map('n', '<leader><Tab>', '<cmd>b#<cr>', 'Alternate buffer')
map('n', '<leader>bd', function() require('mini.bufremove').delete() end, 'Delete buffer')
map('n', '<leader>bo', function()
  local cur = vim.api.nvim_get_current_buf()
  for _, b in ipairs(vim.api.nvim_list_bufs()) do
    if b ~= cur and vim.bo[b].buflisted then
      require('mini.bufremove').delete(b)
    end
  end
end, 'Delete other buffers')

map('n', '<leader>go', function() require('mini.diff').toggle_overlay(0) end, 'Toggle diff overlay')

map('n', '<leader>tw', '<cmd>set wrap!<cr>', 'Toggle wrap')
map('n', '<leader>tv', function()
  local lines = vim.diagnostic.config().virtual_lines
  vim.diagnostic.config({
    virtual_lines = not lines,
    virtual_text = lines and { spacing = 2, prefix = '●' } or false,
  })
end, 'Toggle diagnostic virtual lines')

map('n', '<leader>pl', '<cmd>Lazy<cr>', 'Lazy')
map('n', '<leader>pu', '<cmd>Lazy update<cr>', 'Update plugins')

-------------------------------------------------------------------------------
-- Autocmds
-------------------------------------------------------------------------------
local aug = vim.api.nvim_create_augroup('user-autocmds', { clear = true })
local autocmd = function(event, opts)
  opts.group = aug
  vim.api.nvim_create_autocmd(event, opts)
end

autocmd('TextYankPost', { callback = function() vim.hl.hl_op() end })

autocmd('BufReadPost', { -- restore last cursor position
  callback = function(ev)
    local mark = vim.api.nvim_buf_get_mark(ev.buf, '"')
    if mark[1] > 0 and mark[1] <= vim.api.nvim_buf_line_count(ev.buf) then
      pcall(vim.api.nvim_win_set_cursor, 0, mark)
    end
  end,
})

autocmd('VimResized', { command = 'wincmd =' })

autocmd({ 'FocusGained', 'TermClose', 'TermLeave' }, { -- pick up external changes (git, tmux panes)
  command = 'silent! checktime',
})

autocmd('FileType', {
  pattern = { 'lua', 'json', 'yaml', 'toml', 'cmake', 'markdown' },
  callback = function()
    vim.bo.shiftwidth = 2
    vim.bo.tabstop = 2
  end,
})

-------------------------------------------------------------------------------
-- Bootstrap lazy.nvim
-------------------------------------------------------------------------------
local lazypath = vim.fn.stdpath('data') .. '/lazy/lazy.nvim'
if not (vim.uv or vim.loop).fs_stat(lazypath) then
  local out = vim.fn.system({
    'git', 'clone', '--filter=blob:none', '--branch=stable',
    'https://github.com/folke/lazy.nvim.git', lazypath,
  })
  if vim.v.shell_error ~= 0 then
    vim.api.nvim_echo({ { 'Failed to clone lazy.nvim:\n', 'ErrorMsg' }, { out, 'WarningMsg' } }, true, {})
    vim.fn.getchar()
    os.exit(1)
  end
end
vim.opt.rtp:prepend(lazypath)

-- Call an fzf-lua picker lazily so the plugin stays unloaded until first use.
local fzf = function(picker, opts)
  return function() require('fzf-lua')[picker](opts) end
end

-------------------------------------------------------------------------------
-- Plugins
-------------------------------------------------------------------------------
require('lazy').setup({
  spec = {
    -- Appearance
    { 'oskarnurm/koda.nvim' },
    { 'vague-theme/vague.nvim' },
    { 'catppuccin/nvim',           name = 'catppuccin',                              lazy = true },
    { 'nvim-lualine/lualine.nvim', dependencies = { 'nvim-tree/nvim-web-devicons' }, opts = {} },
    { "ellisonleao/gruvbox.nvim",  priority = 1000 },
    {
      "loctvl842/monokai-pro.nvim",
      lazy = false,
      priority = 1000,
      config = function()
        require("monokai-pro").setup({
          override_palette = function(filter)
            return {
              dark2 = "#0e0e0e",
              dark1 = "#161616",
              background = "#121212",
              text = "#e6e6e6",
              accent1 = "#ff6188",
              accent2 = "#fc9867",
              accent3 = "#ffd866",
              accent4 = "#a9dc76",
              accent5 = "#78dce8",
              accent6 = "#ab9df2",
              dimmed1 = "#a8a8a8",
              dimmed2 = "#808080",
              dimmed3 = "#505050",
              dimmed4 = "#3a3a3a",
              dimmed5 = "#1e1e1e",
            }
          end,
        })
        vim.cmd.colorscheme("monokai-pro")
      end,
    },

    -- Editing
    {
      'nvim-mini/mini.nvim',
      version = false,
      config = function()
        require('mini.starter').setup()
        require('mini.ai').setup({ n_lines = 500 })
        require('mini.surround').setup()  -- sa / sd / sr
        require('mini.pairs').setup()
        require('mini.move').setup()      -- Alt-h/j/k/l
        require('mini.splitjoin').setup() -- gS
        require('mini.bracketed').setup()
        require('mini.bufremove').setup()
        require('mini.diff').setup({ view = { style = 'sign' } })
        require('mini.git').setup()

        local clue = require('mini.clue')
        clue.setup({
          triggers = {
            { mode = { 'n', 'x' }, keys = '<Leader>' },
            { mode = { 'n', 'x' }, keys = 'g' },
            { mode = { 'n', 'x' }, keys = 'z' },
            { mode = { 'n', 'x' }, keys = '[' },
            { mode = { 'n', 'x' }, keys = ']' },
            { mode = 'n',          keys = '<C-w>' },
            { mode = { 'n', 'x' }, keys = '"' },
            { mode = { 'n', 'x' }, keys = '`' },
            { mode = 'i',          keys = '<C-x>' },
          },
          clues = {
            clue.gen_clues.builtin_completion(),
            clue.gen_clues.g(),
            clue.gen_clues.marks(),
            clue.gen_clues.registers(),
            clue.gen_clues.windows(),
            clue.gen_clues.z(),
            { mode = 'n', keys = '<Leader>b', desc = '+Buffers' },
            { mode = 'n', keys = '<Leader>c', desc = '+Code' },
            { mode = 'n', keys = '<Leader>f', desc = '+Find' },
            { mode = 'n', keys = '<Leader>g', desc = '+Git' },
            { mode = 'n', keys = '<Leader>p', desc = '+Plugins' },
            { mode = 'n', keys = '<Leader>t', desc = '+Toggle' },
          },
        })
      end,
    },

    -- Navigation
    {
      'ibhagwan/fzf-lua',
      cmd = 'FzfLua',
      opts = {
        winopts = { height = 0.85, width = 0.85, preview = { layout = 'flex', flip_columns = 140 } },
      },
      keys = {
        { '<leader><leader>', fzf('buffers'),                                     desc = 'Switch buffer' },
        { '<leader>ff',       fzf('files'),                                       desc = 'Files' },
        { '<leader>fF',       fzf('files', { cwd = vim.fn.expand('%:p:h') }),     desc = 'Files (buffer dir)' },
        { '<leader>fg',       fzf('live_grep'),                                   desc = 'Live grep' },
        { '<leader>fG',       fzf('live_grep', { cwd = vim.fn.expand('%:p:h') }), desc = 'Grep (buffer dir)' },
        { '<leader>fw',       fzf('grep_cword'),                                  desc = 'Grep word under cursor' },
        { '<leader>fw',       fzf('grep_visual'),                                 mode = 'x',                        desc = 'Grep selection' },
        { '<leader>fo',       fzf('oldfiles'),                                    desc = 'Recent files' },
        { '<leader>fr',       fzf('resume'),                                      desc = 'Resume last picker' },
        { '<leader>fh',       fzf('helptags'),                                    desc = 'Help tags' },
        { '<leader>fk',       fzf('keymaps'),                                     desc = 'Keymaps' },
        { '<leader>fd',       fzf('diagnostics_document'),                        desc = 'Diagnostics (buffer)' },
        { '<leader>fD',       fzf('diagnostics_workspace'),                       desc = 'Diagnostics (workspace)' },
        { '<leader>fc',       fzf('colorschemes'),                                desc = 'Colorschemes' },
        { '<leader>fn',       fzf('files', { cwd = vim.fn.stdpath('config') }),   desc = 'Neovim config files' },
        { '<leader>/',        fzf('blines'),                                      desc = 'Fuzzy search buffer lines' },
        { '<leader>gs',       fzf('git_status'),                                  desc = 'Git status' },
        { '<leader>gc',       fzf('git_commits'),                                 desc = 'Git commits' },
        { '<leader>gb',       fzf('git_branches'),                                desc = 'Git branches' },
      },
    },

    {
      'stevearc/oil.nvim',
      lazy = false, -- must load early to hijack directory buffers (`nvim .`)
      opts = {
        default_file_explorer = true,
        columns = { 'icon' },
        skip_confirm_for_simple_edits = true,
        watch_for_changes = true,
        view_options = { show_hidden = true },
        float = { max_width = 0.6, max_height = 0.7 },
      },
      keys = {
        { '-',         '<cmd>Oil<cr>',                               desc = 'Open parent directory (Oil)' },
        { '<leader>e', function() require('oil').toggle_float() end, desc = 'Oil (floating)' },
      },
    },

    {
      'christoomey/vim-tmux-navigator',
      cmd = { 'TmuxNavigateLeft', 'TmuxNavigateDown', 'TmuxNavigateUp', 'TmuxNavigateRight', 'TmuxNavigatePrevious' },
      keys = {
        { '<c-h>',  '<cmd>TmuxNavigateLeft<cr>' },
        { '<c-j>',  '<cmd>TmuxNavigateDown<cr>' },
        { '<c-k>',  '<cmd>TmuxNavigateUp<cr>' },
        { '<c-l>',  '<cmd>TmuxNavigateRight<cr>' },
        { '<c-\\>', '<cmd>TmuxNavigatePrevious<cr>' },
      },
    },

    -- Language
    {
      'nvim-treesitter/nvim-treesitter',
      branch = 'main', -- main branch can't be lazy-loaded
      build = ':TSUpdate',
      config = function()
        require('nvim-treesitter').install({
          'c', 'cpp', 'cmake', 'make', 'lua', 'vim', 'vimdoc', 'query', 'python',
          'bash', 'json', 'yaml', 'toml', 'markdown', 'markdown_inline', 'diff',
        })
        vim.api.nvim_create_autocmd('FileType', {
          callback = function(ev)
            if pcall(vim.treesitter.start, ev.buf) then -- no-op if no parser
              vim.bo[ev.buf].indentexpr = "v:lua.require'nvim-treesitter'.indentexpr()"
              vim.wo[0][0].foldmethod = 'expr'
              vim.wo[0][0].foldexpr = 'v:lua.vim.treesitter.foldexpr()'
            end
          end,
        })
        o.foldlevelstart = 99 -- start with everything unfolded
      end,
    },

    {
      'saghen/blink.cmp',
      version = '1.*', -- tagged releases ship a prebuilt fuzzy matcher; no cargo needed
      event = { 'InsertEnter', 'CmdlineEnter' },
      dependencies = { 'rafamadriz/friendly-snippets' },
      opts = {
        keymap = {
          preset = 'default',
          ['<C-f>'] = { 'accept' }, -- overrides preset's scroll-docs-down
        },
        appearance = { nerd_font_variant = 'mono' },
        completion = {
          documentation = { auto_show = true, auto_show_delay_ms = 250 },
          menu = { draw = { treesitter = { 'lsp' } } },
        },
        signature = { enabled = true },
        sources = { default = { 'lsp', 'path', 'snippets', 'buffer' } },
      },
    },

    {
      'neovim/nvim-lspconfig',
      event = { 'BufReadPost', 'BufNewFile', 'BufWritePre' },
      dependencies = { 'saghen/blink.cmp' },
      config = function()
        vim.lsp.config('*', { capabilities = require('blink.cmp').get_lsp_capabilities() })

        vim.lsp.config('clangd', {
          cmd = {
            'clangd',
            '--background-index',
            '--clang-tidy',
            '--header-insertion=iwyu',
            '--completion-style=detailed',
            '--function-arg-placeholders=false',
            '--fallback-style=llvm',
          },
          init_options = { clangdFileStatus = true },
        })

        vim.lsp.config('lua_ls', {
          settings = {
            Lua = {
              runtime = { version = 'LuaJIT' },
              workspace = { checkThirdParty = false, library = { vim.env.VIMRUNTIME } },
              diagnostics = { globals = { 'vim' } },
              hint = { enable = true, arrayIndex = 'Disable' },
            },
          },
        })

        local sev = vim.diagnostic.severity
        vim.diagnostic.config({
          severity_sort = true,
          virtual_text = { spacing = 2, prefix = '●' },
          float = { source = true },
          signs = {
            text = {
              [sev.ERROR] = vim.fn.nr2char(0xf057),
              [sev.WARN] = vim.fn.nr2char(0xf071),
              [sev.INFO] = vim.fn.nr2char(0xf05a),
              [sev.HINT] = vim.fn.nr2char(0xf0eb),
            },
          },
        })

        -- Built-ins kept as-is: grn rename, gra code action, gO symbols, K hover, [d ]d.
        vim.api.nvim_create_autocmd('LspAttach', {
          group = vim.api.nvim_create_augroup('user-lsp-attach', { clear = true }),
          callback = function(ev)
            local bmap = function(lhs, rhs, desc, mode)
              vim.keymap.set(mode or 'n', lhs, rhs, { buffer = ev.buf, desc = desc })
            end
            bmap('gd', fzf('lsp_definitions', { jump1 = true }), 'Go to definition')
            bmap('gD', vim.lsp.buf.declaration, 'Go to declaration')
            bmap('grr', fzf('lsp_references'), 'References')
            bmap('gri', fzf('lsp_implementations'), 'Implementations')
            bmap('grt', fzf('lsp_typedefs'), 'Type definition')
            bmap('<leader>ca', fzf('lsp_code_actions'), 'Code action', { 'n', 'x' })
            bmap('<leader>cr', vim.lsp.buf.rename, 'Rename')
            bmap('<leader>cf', function() vim.lsp.buf.format({ async = true }) end, 'Format buffer')
            bmap('<leader>cd', vim.diagnostic.open_float, 'Line diagnostics')
            bmap('<leader>cs', fzf('lsp_document_symbols'), 'Document symbols')
            bmap('<leader>cS', fzf('lsp_live_workspace_symbols'), 'Workspace symbols')
            bmap('<leader>th', function()
              local on = vim.lsp.inlay_hint.is_enabled({ bufnr = ev.buf })
              vim.lsp.inlay_hint.enable(not on, { bufnr = ev.buf })
            end, 'Toggle inlay hints')

            local client = vim.lsp.get_client_by_id(ev.data.client_id)
            if client and client.name == 'clangd' then
              bmap('<leader>ch', '<cmd>LspClangdSwitchSourceHeader<cr>', 'Switch source/header')
            end
          end,
        })

        vim.lsp.enable('clangd')
        vim.lsp.enable('gdscript')
        if vim.fn.executable('lua-language-server') == 1 then vim.lsp.enable('lua_ls') end
        if vim.fn.executable('ty') == 1 then vim.lsp.enable('ty') end
      end,
    },
  },

  defaults = { lazy = false, version = false },
  install = { colorscheme = { 'koda', 'habamax' } },
  checker = { enabled = false },
  change_detection = { notify = false },
  performance = {
    rtp = { disabled_plugins = { 'gzip', 'tarPlugin', 'tohtml', 'tutor', 'zipPlugin' } },
  },
})

-- pcall(vim.cmd.colorscheme, 'koda')
