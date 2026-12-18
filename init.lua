-- jmoul-nvim: one-file Neovim config, same file on Windows and Linux.
-- Needs Neovim 0.12+ and git. Read top to bottom; every section says what it is for.
--
--   1. Options      how the editor behaves
--   2. Keys         shortcuts (Space is the "leader" key)
--   3. Plugins      what gets installed, and their settings
--   4. Python/LSP   completion, errors, go-to-definition
--   5. Terminals    shell and Claude Code windows
--   6. Startup      koi pond + terminal layout

if vim.fn.has('nvim-0.12') == 0 then
  vim.api.nvim_echo({ { 'jmoul-nvim needs Neovim 0.12 or newer. Nothing was loaded.', 'ErrorMsg' } }, true, {})
  return
end

local is_windows = vim.fn.has('win32') == 1
local map = vim.keymap.set

-- ------------------------------------------------------------ 1. OPTIONS --

vim.g.mapleader = ' ' -- Space starts most shortcuts below: "<leader>w" means Space then w
vim.g.maplocalleader = ' '

local o = vim.o
o.number = true -- line numbers...
o.relativenumber = true -- ...counted from the cursor, so "5j" jumps to the line marked 5
o.cursorline = true -- highlight the line the cursor is on
o.signcolumn = 'yes' -- always keep the left gutter (errors, git marks) so text does not shift
o.scrolloff = 8 -- keep 8 lines visible above and below the cursor
o.wrap = true -- long lines wrap...
o.linebreak = true -- ...at word boundaries...
o.breakindent = true -- ...and keep their indent

o.expandtab = true -- Tab key inserts spaces
o.shiftwidth = 4 -- indent by 4
o.tabstop = 4
o.softtabstop = 4
o.smartindent = true

o.ignorecase = true -- searching "foo" finds "Foo"...
o.smartcase = true -- ...but searching "Foo" only finds "Foo"
o.inccommand = 'split' -- preview :s/old/new/ replacements while typing them

o.mouse = 'a' -- mouse works everywhere (click, scroll, drag splits)
o.undofile = true -- undo history survives closing the file
o.confirm = true -- ask to save instead of failing with an error
o.splitright = true -- new side-by-side windows open on the right
o.splitbelow = true -- new stacked windows open below
o.updatetime = 250 -- faster hover / git-mark updates
o.timeoutlen = 400 -- how long to wait for the next key of a shortcut (also the key-hint delay)
o.pumheight = 12 -- completion menu shows at most 12 entries
o.completeopt = 'menuone,noselect,popup,fuzzy' -- completion: always a menu, nothing preselected, docs beside it

-- Copy / paste uses the system clipboard. (Set after startup: asking the OS is slow.)
vim.schedule(function() o.clipboard = 'unnamedplus' end)

-- Show error text at the end of the offending line, worst problems first.
vim.diagnostic.config({ virtual_text = true, severity_sort = true })

-- Briefly flash whatever was just copied.
vim.api.nvim_create_autocmd('TextYankPost', { callback = function() vim.hl.on_yank() end })

-- --------------------------------------------------------------- 2. KEYS --
-- Plugin-specific keys live next to their plugin further down.

map('n', '<Esc>', '<cmd>nohlsearch<cr>', { desc = 'Clear search highlight' })
map('n', '<leader>w', '<cmd>write<cr>', { desc = 'Save file' })
map('n', '<leader>q', '<cmd>quit<cr>', { desc = 'Close window' })
map('n', '<leader>d', vim.diagnostic.open_float, { desc = 'Show error under cursor' })

-- Move between windows: Ctrl+h/j/k/l in normal mode, Alt+h/j/k/l from anywhere (terminals too).
for key, dir in pairs({ h = 'left', j = 'down', k = 'up', l = 'right' }) do
  map('n', '<C-' .. key .. '>', '<C-w>' .. key, { desc = 'Window ' .. dir })
  map({ 'n', 'i' }, '<A-' .. key .. '>', '<cmd>wincmd ' .. key .. '<cr>', { desc = 'Window ' .. dir })
  map('t', '<A-' .. key .. '>', '<C-\\><C-n><cmd>wincmd ' .. key .. '<cr>', { desc = 'Window ' .. dir })
end

-- Completion menu: Tab / Shift+Tab move through it, Enter accepts the highlighted entry.
map('i', '<Tab>', function() return vim.fn.pumvisible() == 1 and '<C-n>' or '<Tab>' end, { expr = true })
map('i', '<S-Tab>', function() return vim.fn.pumvisible() == 1 and '<C-p>' or '<S-Tab>' end, { expr = true })
map('i', '<CR>', function()
  return vim.fn.pumvisible() == 1 and vim.fn.complete_info({ 'selected' }).selected ~= -1 and '<C-y>' or '<CR>'
end, { expr = true })

-- ------------------------------------------------------------ 3. PLUGINS --
-- Managed by Neovim's built-in vim.pack. Missing plugins are downloaded on start.
-- Update with :packupdate, remove with :packdel <name>. Exact versions are pinned in
-- nvim-pack-lock.json, which is committed so every machine gets the same ones.

local function gh(repo) return 'https://github.com/' .. repo end

vim.pack.add({
  { src = gh('catppuccin/nvim'), name = 'catppuccin' }, -- colour scheme
  gh('nvim-mini/mini.nvim'), -- file finder, file explorer, status line, icons
  gh('folke/which-key.nvim'), -- shows the available keys after you press Space
  gh('lewis6991/gitsigns.nvim'), -- git change marks in the gutter
  gh('neovim/nvim-lspconfig'), -- ready-made settings for language servers
  gh('mason-org/mason.nvim'), -- installs language servers (:Mason)
  gh('mason-org/mason-lspconfig.nvim'), -- glue between the two above
}, { confirm = false })

-- The koi pond: use a local checkout if this machine has one (for hacking on it), else GitHub.
local koi_dev = vim.fs.normalize('~/Documents/dev/koipond.nvim')
if vim.uv.fs_stat(koi_dev) then
  vim.opt.runtimepath:prepend(koi_dev)
else
  vim.pack.add({ gh('jpmoulton/jmoul-nvim-koi-pond') }, { confirm = false })
end

require('catppuccin').setup({ flavour = 'mocha' })
vim.cmd.colorscheme('catppuccin')

require('mini.icons').setup()
require('mini.statusline').setup()

require('mini.pick').setup() -- fuzzy finder
map('n', '<leader>ff', '<cmd>Pick files<cr>', { desc = 'Find file' })
map('n', '<leader>fg', '<cmd>Pick grep_live<cr>', { desc = 'Search text in project (needs ripgrep)' })
map('n', '<leader>fb', '<cmd>Pick buffers<cr>', { desc = 'Switch open file' })
map('n', '<leader>fh', '<cmd>Pick help<cr>', { desc = 'Search Neovim help' })

require('mini.files').setup() -- file explorer: h/l to go up/into, edit names like text, = to apply
map('n', '<leader>e', function() require('mini.files').open(vim.api.nvim_buf_get_name(0)) end, { desc = 'File explorer' })

require('gitsigns').setup()

require('koipond').setup({})
map('n', '<leader>k', '<cmd>KoiPond<cr>', { desc = 'Toggle koi pond' })

local wk = require('which-key')
wk.setup({})
wk.add({
  { '<leader>f', group = 'find' },
  { '<leader>l', group = 'language (LSP)' },
  { '<leader>t', group = 'terminal' },
})

-- --------------------------------------------------------- 4. PYTHON / LSP --
-- A "language server" is a helper program that understands a language. It is what makes
-- typing  obj.  list that object's methods, underlines mistakes, and jumps to definitions.
-- Mason downloads the servers listed here; they then start by themselves for matching files.
--   basedpyright  Python completion, types, go-to-definition
--   ruff          Python linting and formatting
-- To add a language: find its server in :Mason and add the name below.

require('mason').setup()
require('mason-lspconfig').setup({ ensure_installed = { 'basedpyright', 'ruff' } })

-- basedpyright's default is very strict; "standard" only reports real problems.
vim.lsp.config('basedpyright', {
  settings = { basedpyright = { analysis = { typeCheckingMode = 'standard' } } },
})

vim.api.nvim_create_autocmd('LspAttach', {
  callback = function(ev)
    local client = assert(vim.lsp.get_client_by_id(ev.data.client_id))
    local function lmap(lhs, fn, desc) map('n', lhs, fn, { buffer = ev.buf, desc = desc }) end

    if client:supports_method('textDocument/completion') then
      -- Servers ask for the menu only after "." by default. Open it while typing names too.
      local chars = { '.', '_' }
      for c in ('abcdefghijklmnopqrstuvwxyzABCDEFGHIJKLMNOPQRSTUVWXYZ'):gmatch('.') do chars[#chars + 1] = c end
      client.server_capabilities.completionProvider.triggerCharacters = chars
      vim.lsp.completion.enable(true, client.id, ev.buf, { autotrigger = true })
    end
    if client.name == 'ruff' then client.server_capabilities.hoverProvider = false end -- basedpyright's is better

    -- Built in already: K = docs for the thing under the cursor, Ctrl+S (insert) = argument help.
    lmap('gd', vim.lsp.buf.definition, 'Go to definition')
    lmap('<leader>lr', vim.lsp.buf.rename, 'Rename everywhere')
    lmap('<leader>la', vim.lsp.buf.code_action, 'Quick fixes')
    lmap('<leader>lu', vim.lsp.buf.references, 'Where is this used?')
    lmap('<leader>lf', function() vim.lsp.buf.format({ async = true }) end, 'Format file')
  end,
})

-- ---------------------------------------------------------- 5. TERMINALS --

-- The interactive shell to run in terminal windows. On Windows that is PowerShell 7 if present.
-- (The Microsoft Store build of pwsh cannot be started by Neovim directly, only through cmd.)
local function shell_cmd()
  if not is_windows then return { vim.o.shell } end
  if vim.fn.executable('pwsh') == 1 then return { 'pwsh', '-NoLogo' } end
  local store_pwsh = (os.getenv('LOCALAPPDATA') or '') .. '\\Microsoft\\WindowsApps\\pwsh.exe'
  if vim.uv.fs_lstat(store_pwsh) then return { 'cmd.exe', '/c', 'pwsh', '-NoLogo' } end
  return { 'powershell', '-NoLogo' }
end

-- Open a terminal running `cmd` in a new window: where = 'below' or 'right'.
local function open_terminal(cmd, where)
  vim.cmd(where == 'right' and 'botright vnew' or 'botright 15new')
  vim.fn.jobstart(cmd, { term = true })
  vim.cmd.startinsert()
end

map('n', '<leader>tt', function() open_terminal(shell_cmd(), 'below') end, { desc = 'Terminal below' })
map('n', '<leader>tv', function() open_terminal(shell_cmd(), 'right') end, { desc = 'Terminal on the right' })

-- Claude Code in a window on the right. Same as opening a terminal and typing `claude`.
local function claude()
  if vim.fn.executable('claude') == 0 then
    return vim.notify('The `claude` command is not installed (or not on PATH).', vim.log.levels.WARN)
  end
  open_terminal({ 'claude' }, 'right')
end
vim.api.nvim_create_user_command('Claude', claude, { desc = 'Open Claude Code in a split' })
map('n', '<leader>c', claude, { desc = 'Claude Code' })

-- In a terminal window you are typing into the shell, not Neovim. Alt+h/j/k/l leaves it for
-- another window; Ctrl+\ then Ctrl+n stays but lets you scroll and copy. Coming back to a
-- terminal window puts you straight into typing again.
vim.api.nvim_create_autocmd({ 'BufEnter', 'WinEnter' }, {
  callback = function()
    -- decided a moment later, so a terminal opened in the background does not count
    vim.schedule(function()
      if vim.bo.buftype == 'terminal' and vim.api.nvim_get_mode().mode == 'nt' then vim.cmd.startinsert() end
    end)
  end,
})
vim.api.nvim_create_autocmd('TermOpen', {
  callback = function()
    vim.wo[0][0].number = false
    vim.wo[0][0].relativenumber = false
    vim.wo[0][0].signcolumn = 'no'
  end,
})

-- ------------------------------------------------------------ 6. STARTUP --
-- Open the koi pond (bottom right) with a terminal above it when Neovim starts.
-- Skipped for scripted runs (no screen attached) and diffs. Delete this block to turn it off.

vim.api.nvim_create_autocmd('VimEnter', {
  once = true,
  callback = function()
    if #vim.api.nvim_list_uis() == 0 or vim.o.diff then return end
    vim.schedule(function() require('koipond').open() end)
  end,
})
