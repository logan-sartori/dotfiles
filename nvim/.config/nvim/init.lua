-- ~/.config/nvim/init.lua  (single-file setup using lazy.nvim)
-- Works on Neovim 0.11+ (tested design target: 0.12).
--
-- Layout:
--   1. Leaders
--   2. Options
--   3. Keymaps          (general; plugin keymaps live in their spec in section 7)
--   4. Autocmds
--   5. Bootstrap lazy.nvim
--   6. Helpers
--   7. Plugins
--        Appearance  : koda (+ vague, catppuccin), lualine, smear-cursor
--        Editing     : mini.nvim, flash
--        Navigation  : fzf-lua, oil, vim-tmux-navigator
--        Language    : treesitter, blink.cmp, LSP
--        AI          : llama.vim
--
-- External tools you want installed:
--   git, fzf, ripgrep, fd, bat     (fzf-lua)
--   clangd, clang-format           (C/C++ LSP + formatting)
--   tree-sitter CLI + C compiler   (nvim-treesitter `main` branch builds parsers locally)
--   a Nerd Font in your terminal   (icons)
--   optional: lua-language-server, ty, a llama.cpp server (<leader>tl toggles llama.vim)
--
-- Plugin workflow:
--   :Lazy  /  <leader>pl   -> UI (install / update / clean / profile)
--   lazy-lock.json         -> pinned versions, commit it to your dotfiles

-------------------------------------------------------------------------------
-- 1. Leaders (must be set before lazy.nvim loads any plugin)
-------------------------------------------------------------------------------
vim.g.mapleader = ' '
vim.g.maplocalleader = ' '

-------------------------------------------------------------------------------
-- 2. Options
-------------------------------------------------------------------------------
local o = vim.o

-- UI
o.number = true
o.relativenumber = true
o.signcolumn = 'yes'
o.cursorline = true
o.scrolloff = 8
o.wrap = false
o.termguicolors = true
o.winborder = 'rounded' -- all floating windows (hover, diagnostics, ...)
o.showmode = false      -- statusline shows it
o.list = true
o.listchars = 'tab:» ,trail:·,nbsp:␣'

-- Windows
o.splitright = true
o.splitbelow = true

-- Search
o.ignorecase = true
o.smartcase = true
o.inccommand = 'split'

-- Files / behavior
o.undofile = true
o.swapfile = false
o.confirm = true
o.updatetime = 250
o.timeoutlen = 400
o.exrc = true -- project-local .nvim.lua (Neovim asks you to trust each file)

-- Indentation
o.expandtab = true
o.shiftwidth = 4
o.tabstop = 4

-- Schedule: faster startup
vim.schedule(function() o.clipboard = 'unnamedplus' end)

-------------------------------------------------------------------------------
-- 3. Keymaps (plugin-specific ones live in their spec; buffer-local LSP ones in LspAttach)
-------------------------------------------------------------------------------
local map = function(mode, lhs, rhs, desc) vim.keymap.set(mode, lhs, rhs, { desc = desc }) end

-- Basics
map('n', '<Esc>', '<cmd>nohlsearch<cr>', 'Clear search highlight')
map('n', '<leader>w', '<cmd>write<cr>', 'Save')
map('n', '<leader>q', '<cmd>quit<cr>', 'Quit window')
map('n', '<leader>Q', '<cmd>qall<cr>', 'Quit all')
map('v', '<', '<gv', 'Indent left (keep selection)')
map('v', '>', '>gv', 'Indent right (keep selection)')
map('x', '<leader>p', '"_dP', 'Paste without clobbering register')
map('t', '<Esc><Esc>', [[<C-\><C-n>]], 'Terminal normal mode')

-- Movement
map('n', 'n', 'nzzzv', 'Next match (centered)')
map('n', 'N', 'Nzzzv', 'Prev match (centered)')
map('n', '<C-d>', '<C-d>zz', 'Half page down (centered)')
map('n', '<C-u>', '<C-u>zz', 'Half page up (centered)')

-- Windows (<C-h/j/k/l> are handled by vim-tmux-navigator)
map('n', '<leader>-', '<cmd>split<cr>', 'Split horizontal')
map('n', '<leader>|', '<cmd>vsplit<cr>', 'Split vertical')

-- Buffers
map('n', '<leader><Tab>', '<cmd>b#<cr>', 'Alternate buffer')
map('n', '<leader>bd', function() require('mini.bufremove').delete() end, 'Delete buffer')
map('n', '<leader>bo', '<cmd>%bd|e#|bd#<cr>', 'Delete other buffers')

-- Git (mini.diff; fzf-lua git pickers are also under <leader>g)
map('n', '<leader>go', function() require('mini.diff').toggle_overlay(0) end, 'Toggle diff overlay')

-- Toggles
map('n', '<leader>tw', '<cmd>set wrap!<cr>', 'Toggle wrap')
map('n', '<leader>tv', function()
  local cfg = vim.diagnostic.config() or {}
  vim.diagnostic.config({
    virtual_lines = not cfg.virtual_lines,
    virtual_text = cfg.virtual_lines and { spacing = 2, prefix = '●' } or false,
  })
end, 'Toggle diagnostic virtual lines')

-- Plugins
map('n', '<leader>pl', '<cmd>Lazy<cr>', 'Lazy (plugin manager)')
map('n', '<leader>pu', '<cmd>Lazy update<cr>', 'Update plugins')

-------------------------------------------------------------------------------
-- 4. Autocmds
-------------------------------------------------------------------------------
local aug = vim.api.nvim_create_augroup('user-autocmds', { clear = true })

vim.api.nvim_create_autocmd('TextYankPost', {
  group = aug,
  callback = function() vim.hl.on_yank() end,
})

vim.api.nvim_create_autocmd('BufReadPost', { -- restore last cursor position
  group = aug,
  callback = function(ev)
    local mark = vim.api.nvim_buf_get_mark(ev.buf, '"')
    if mark[1] > 0 and mark[1] <= vim.api.nvim_buf_line_count(ev.buf) then
      pcall(vim.api.nvim_win_set_cursor, 0, mark)
    end
  end,
})

vim.api.nvim_create_autocmd('VimResized', { -- keep splits equal after resize
  group = aug,
  command = 'wincmd =',
})

vim.api.nvim_create_autocmd('FileType', { -- 2-space indent for some filetypes
  group = aug,
  pattern = { 'lua', 'json', 'yaml', 'toml', 'cmake', 'markdown' },
  callback = function()
    vim.bo.shiftwidth = 2; vim.bo.tabstop = 2
  end,
})

-------------------------------------------------------------------------------
-- 5. Bootstrap lazy.nvim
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

-------------------------------------------------------------------------------
-- 6. Helpers
-------------------------------------------------------------------------------
-- lazily call an fzf-lua picker (keeps fzf-lua unloaded until first use)
local fzf = function(picker, opts)
  return function() require('fzf-lua')[picker](opts) end
end

-------------------------------------------------------------------------------
-- 7. Plugins
-------------------------------------------------------------------------------
require('lazy').setup({
  spec = {

    ---------------------------------------------------------------------------
    -- Appearance
    ---------------------------------------------------------------------------

    -- Only koda loads at startup; the others load on :colorscheme / the fzf picker.
    { 'vague-theme/vague.nvim', lazy = true,         opts = { transparent = false } },
    { 'catppuccin/nvim',        name = 'catppuccin', lazy = true },
    {
      'oskarnurm/koda.nvim',
      lazy = false,    -- main colorscheme: load during startup
      priority = 1000, -- before all other start plugins
      config = function()
        require('koda').setup({
          on_highlights = function(hl, c)
            local var                               = '#d0d0d0'
            local member                            = '#a0a0a0'
            local punct                             = '#5c5c5c'

            hl['@variable']                         = { fg = var }
            hl['@variable.parameter']               = { fg = var, italic = true }
            hl['@variable.member']                  = { fg = member }
            hl['@property']                         = { link = '@variable.member' }
            hl['@punctuation.bracket']              = { fg = punct }
            hl['@punctuation.delimiter']            = { fg = punct }
            hl['@type']                             = { fg = c.keyword }

            hl['@lsp.type.variable']                = { link = '@variable' }
            hl['@lsp.type.parameter']               = { link = '@variable.parameter' }
            hl['@lsp.type.property']                = { link = '@variable.member' }
            hl['@lsp.type.type']                    = { link = '@type' }
            hl['@lsp.type.class']                   = { link = '@type' }
            hl['@lsp.type.enum']                    = { link = '@type' }
            hl['@lsp.type.enumMember']              = { link = 'Constant' }
            hl['@lsp.typemod.variable.globalScope'] = { fg = c.emphasis }
            hl['@lsp.typemod.variable.fileScope']   = { fg = c.emphasis }
            hl['@lsp.typemod.variable.static']      = { fg = c.emphasis }
            hl['@lsp.mod.readonly']                 = {}
          end,
        })
        -- vim.cmd.colorscheme('koda')
      end,
    },
    {
      "zenbones-theme/zenbones.nvim",
      -- Optionally install Lush. Allows for more configuration or extending the colorscheme
      -- If you don't want to install lush, make sure to set g:zenbones_compat = 1
      -- In Vim, compat mode is turned on as Lush only works in Neovim.
      dependencies = "rktjmp/lush.nvim",
      lazy = false,
      priority = 1000,
      -- you can set set configuration options here
      config = function()
          -- vim.g.zenbones_darken_comments = 45
          vim.cmd.colorscheme('zenbones')
      end
    },


    {
      'nvim-lualine/lualine.nvim',
      dependencies = { 'nvim-tree/nvim-web-devicons' },
      opts = {},
    },
    { 'sphamba/smear-cursor.nvim', opts = {} },

    ---------------------------------------------------------------------------
    -- Editing
    ---------------------------------------------------------------------------

    -- mini.nvim (mini.clue is the keymap-hint popup)
    {
      'nvim-mini/mini.nvim',
      version = false,
      lazy = false,
      config = function()
        require('mini.starter').setup()
        require('mini.ai').setup({ n_lines = 500 }) -- better a/i textobjects (af, ac, aa, ...)
        require('mini.surround').setup()            -- sa / sd / sr (add / delete / replace)
        require('mini.pairs').setup()               -- auto-pairs
        require('mini.move').setup()                -- Alt-h/j/k/l moves lines/selections
        require('mini.splitjoin').setup()           -- gS toggles split/join of arguments
        require('mini.bracketed').setup()           -- [b ]b, [q ]q, [x ]x, ...
        require('mini.bufremove').setup()           -- delete buffers without closing windows
        require('mini.diff').setup({ view = { style = 'sign' } })
        require('mini.git').setup()

        local miniclue = require('mini.clue')
        miniclue.setup({
          window = { delay = 300 },
          triggers = {
            { mode = { 'n', 'x' }, keys = '<Leader>' },
            { mode = 'n',          keys = '[' }, { mode = 'n', keys = ']' },
            { mode = { 'n', 'x' }, keys = 'g' },
            { mode = { 'n', 'x' }, keys = "'" }, { mode = { 'n', 'x' }, keys = '`' },
            { mode = { 'n', 'x' }, keys = '"' }, { mode = { 'i', 'c' }, keys = '<C-r>' },
            { mode = 'n',          keys = '<C-w>' },
            { mode = { 'n', 'x' }, keys = 'z' },
          },
          clues = {
            { mode = 'n', keys = '<Leader>f', desc = '+Find' },
            { mode = 'n', keys = '<Leader>c', desc = '+Code' },
            { mode = 'n', keys = '<Leader>b', desc = '+Buffer' },
            { mode = 'n', keys = '<Leader>t', desc = '+Toggle' },
            { mode = 'n', keys = '<Leader>g', desc = '+Git' },
            { mode = 'n', keys = '<Leader>p', desc = '+Plugins' },
            miniclue.gen_clues.g(),
            miniclue.gen_clues.marks(),
            miniclue.gen_clues.registers(),
            miniclue.gen_clues.windows(),
            miniclue.gen_clues.z(),
          },
        })
      end,
    },

    {
      'folke/flash.nvim',
      event = 'VeryLazy',
      ---@type Flash.Config
      opts = {},
      keys = {
        { 's',     mode = { 'n', 'x', 'o' }, function() require('flash').jump() end,              desc = 'Flash' },
        { 'S',     mode = { 'n', 'x', 'o' }, function() require('flash').treesitter() end,        desc = 'Flash Treesitter' },
        { 'r',     mode = 'o',               function() require('flash').remote() end,            desc = 'Remote Flash' },
        { 'R',     mode = { 'o', 'x' },      function() require('flash').treesitter_search() end, desc = 'Treesitter Search' },
        { '<c-s>', mode = { 'c' },           function() require('flash').toggle() end,            desc = 'Toggle Flash Search' },
      },
    },

    ---------------------------------------------------------------------------
    -- Navigation
    ---------------------------------------------------------------------------

    -- fzf-lua (loaded on first use of any key / command)
    {
      'ibhagwan/fzf-lua',
      cmd = 'FzfLua',
      init = function()
        -- route vim.ui.select (code actions, etc.) through fzf-lua, loading it on demand
        vim.ui.select = function(...)
          require('lazy').load({ plugins = { 'fzf-lua' } })
          require('fzf-lua').register_ui_select()
          return vim.ui.select(...)
        end
      end,
      opts = {
        winopts = { height = 0.85, width = 0.85, preview = { layout = 'flex', flip_columns = 140 } },
      },
      keys = {
        { '<leader><leader>', fzf('buffers'),                                                                desc = 'Switch buffer' },
        { '<leader>ff',       fzf('files'),                                                                  desc = 'Files' },
        { '<leader>fF',       function() require('fzf-lua').files({ cwd = vim.fn.expand('%:p:h') }) end,     desc = 'Files (buffer dir)' },
        { '<leader>fg',       fzf('live_grep'),                                                              desc = 'Live grep' },
        { '<leader>fG',       function() require('fzf-lua').live_grep({ cwd = vim.fn.expand('%:p:h') }) end, desc = 'Grep (buffer dir)' },
        { '<leader>fw',       fzf('grep_cword'),                                                             desc = 'Grep word under cursor' },
        { '<leader>fw',       fzf('grep_visual'),                                                            mode = 'x',                        desc = 'Grep selection' },
        { '<leader>fo',       fzf('oldfiles'),                                                               desc = 'Recent files' },
        { '<leader>fr',       fzf('resume'),                                                                 desc = 'Resume last picker' },
        { '<leader>fh',       fzf('helptags'),                                                               desc = 'Help tags' },
        { '<leader>fk',       fzf('keymaps'),                                                                desc = 'Keymaps' },
        { '<leader>fd',       fzf('diagnostics_document'),                                                   desc = 'Diagnostics (buffer)' },
        { '<leader>fD',       fzf('diagnostics_workspace'),                                                  desc = 'Diagnostics (workspace)' },
        { '<leader>fc',       fzf('colorschemes'),                                                           desc = 'Colorschemes' },
        { '<leader>f/',       fzf('lgrep_curbuf'),                                                           desc = 'Grep current buffer' },
        { '<leader>/',        fzf('blines'),                                                                 desc = 'Fuzzy search buffer lines' },
        { '<leader>fn',       function() require('fzf-lua').files({ cwd = vim.fn.stdpath('config') }) end,   desc = 'Neovim config files' },
        { '<leader>gs',       fzf('git_status'),                                                             desc = 'Git status' },
        { '<leader>gc',       fzf('git_commits'),                                                            desc = 'Git commits' },
        { '<leader>gb',       fzf('git_branches'),                                                           desc = 'Git branches' },
      },
    },

    -- oil.nvim (must not be lazy so it can hijack directory buffers: `nvim .`)
    {
      'stevearc/oil.nvim',
      lazy = false,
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
      cmd = {
        'TmuxNavigateLeft',
        'TmuxNavigateDown',
        'TmuxNavigateUp',
        'TmuxNavigateRight',
        'TmuxNavigatePrevious',
        'TmuxNavigatorProcessList',
      },
      keys = {
        { '<c-h>',  '<cmd>TmuxNavigateLeft<cr>' },
        { '<c-j>',  '<cmd>TmuxNavigateDown<cr>' },
        { '<c-k>',  '<cmd>TmuxNavigateUp<cr>' },
        { '<c-l>',  '<cmd>TmuxNavigateRight<cr>' },
        { '<c-\\>', '<cmd>TmuxNavigatePrevious<cr>' },
      },
    },

    ---------------------------------------------------------------------------
    -- Language support
    ---------------------------------------------------------------------------

    -- Treesitter (main branch: no lazy-loading, parsers installed manually)
    {
      'nvim-treesitter/nvim-treesitter',
      branch = 'main',
      lazy = false,
      build = ':TSUpdate',
      config = function()
        require('nvim-treesitter').install({
          'c', 'cpp', 'cmake', 'make', 'lua', 'vim', 'vimdoc', 'query', 'python',
          'bash', 'json', 'yaml', 'toml', 'markdown', 'markdown_inline', 'diff',
        })
        vim.api.nvim_create_autocmd('FileType', {
          callback = function(ev)
            -- skip silently if there is no parser for this filetype
            if pcall(vim.treesitter.start, ev.buf) then
              -- treesitter-based indentation (not automatic on the main branch)
              vim.bo[ev.buf].indentexpr = "v:lua.require'nvim-treesitter'.indentexpr()"
            end
          end,
        })
      end,
    },

    -- Completion (blink.cmp)
    {
      'saghen/blink.cmp',
      -- Stay on the stable v1 series: tagged releases download a prebuilt fuzzy-matcher binary.
      -- (main/v2 is under active development and needs cargo + blink.lib.)
      version = '1.*',
      event = { 'InsertEnter', 'CmdlineEnter' },
      dependencies = { 'rafamadriz/friendly-snippets' },
      ---@module 'blink.cmp'
      ---@type blink.cmp.Config
      opts = {
        -- 'default': <C-space> open, <C-n>/<C-p> select, <C-y> accept, <C-e> hide,
        --            <Tab>/<S-Tab> snippet jump, <C-b>/<C-f> scroll docs.
        -- Try 'enter' (accept with <CR>) or 'super-tab' if you prefer.
        keymap = {
          preset = 'default',
          ['<C-f>'] = { 'accept' }, -- note: overrides the preset's scroll-docs-down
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

    -- LSP (native vim.lsp.config / vim.lsp.enable; server defaults from nvim-lspconfig)
    {
      'neovim/nvim-lspconfig',
      event = { 'BufReadPost', 'BufNewFile', 'BufWritePre' },
      dependencies = { 'saghen/blink.cmp' },
      config = function()
        -- Give every server blink's capabilities.
        vim.lsp.config('*', {
          capabilities = require('blink.cmp').get_lsp_capabilities(),
        })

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

        vim.diagnostic.config({
          severity_sort = true,
          virtual_text = { spacing = 2, prefix = '●' },
          float = { source = true }, -- border comes from o.winborder
          signs = {
            text = {
              [vim.diagnostic.severity.ERROR] = '',
              [vim.diagnostic.severity.WARN] = '',
              [vim.diagnostic.severity.INFO] = '',
              [vim.diagnostic.severity.HINT] = '',
            },
          },
        })

        -- Built-in LSP maps (0.11+): grn rename, gra code action, grr references, gri implementation,
        -- grt type definition, gO document symbols, K hover, <C-s> signature help (insert), [d ]d diagnostics.
        -- Below we only add/override with fzf-lua pickers and a few extras.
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
              -- command provided by nvim-lspconfig's clangd config
              bmap('<leader>ch', '<cmd>LspClangdSwitchSourceHeader<cr>', 'Switch source/header')
            end
          end,
        })

        vim.lsp.enable('clangd')
        if vim.fn.executable('lua-language-server') == 1 then vim.lsp.enable('lua_ls') end
        if vim.fn.executable('ty') == 1 then vim.lsp.enable('ty') end
      end,
    },

    ---------------------------------------------------------------------------
    -- AI
    ---------------------------------------------------------------------------

    -- llama.vim: local FIM completion. Off at startup; toggle with <leader>tl.
    -- Accept keys use Alt so they don't fight blink.cmp's <Tab> snippet jumping.
    {
      'ggml-org/llama.vim',
      init = function()
        vim.g.llama_config = {
          -- llama.cpp server
          endpoint_fim = 'http://127.0.0.1:9931/infill',
          endpoint_inst = 'http://127.0.0.1:9931/v1/chat/completions',

          -- FIM context
          n_prefix = 256,
          n_suffix = 64,

          -- Generation
          n_predict = 128,
          t_max_predict_ms = 1000, -- keep suggestions reasonably fast

          -- Automatically generate suggestions
          auto_fim = true,
          fim_debounce_ms = 100,

          -- Don't generate if there's already lots of code to the right of the cursor
          max_line_suffix = 8,

          -- Extra repository context
          ring_n_chunks = 16,
          ring_chunk_size = 64,
          ring_scope = 1024,

          show_info = 1,

          -- Keymaps (Alt-based to avoid <Tab> / <C-h> / <C-l> clashes)
          keymap_fim_trigger = '<leader>llf',
          keymap_fim_accept_full = '<M-l>',
          keymap_fim_accept_line = '<M-;>',
          keymap_fim_accept_word = '<M-w>',
          keymap_fim_next = '<M-n>',
          keymap_fim_prev = '<M-p>',
          keymap_inst_trigger = '<leader>lli',

          enable_at_startup = false, -- no server running = no connection-error spam
        }
      end,
      keys = {
        { '<leader>tl', '<cmd>LlamaToggle<cr>', desc = 'Toggle llama.vim' },
      },
    },
  },

  defaults = { lazy = false, version = false }, -- latest commit (many tagged releases are stale)
  install = { colorscheme = { 'koda', 'habamax' } },
  checker = { enabled = false },                -- set true for background update checks
  change_detection = { notify = false },
  performance = {
    rtp = { disabled_plugins = { 'gzip', 'tarPlugin', 'tohtml', 'tutor', 'zipPlugin' } },
  },
})
