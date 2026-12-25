-- Plugin management via built-in vim.pack (Neovim >= 0.12).
-- See |vim.pack| and |pack.txt|.
local gh = function(x) return 'https://github.com/' .. x end

-- Ensure data dir is in 'packpath' so vim.pack can find plugins in
-- site/pack/core/opt (it is normally there, but may be missing with --clean
-- or custom XDG paths).
local data_site = vim.fn.stdpath('data') .. '/site'
if not vim.o.packpath:find(data_site, 1, true) then
  vim.opt.packpath:prepend(data_site)
end

vim.pack.add({
  -- Theme
  gh('projekt0n/github-nvim-theme'),

  -- Fuzzy finder + dependencies
  gh('nvim-lua/plenary.nvim'),
  gh('nvim-telescope/telescope.nvim'),

  -- Notes (needs telescope)
  gh('renerocksai/telekasten.nvim'),

  -- Editing helpers
  gh('numToStr/Comment.nvim'),
  gh('tpope/vim-fugitive'),
  gh('lewis6991/gitsigns.nvim'),
  gh('dense-analysis/ale'),

  -- C++ linting integration (SourceTrail)
  gh('CoatiSoftware/vim-sourcetrail'),

  -- AI completion via Ollama
  gh('David-Kunz/gen.nvim'),

  -- Vim game (optional, kept as before)
  gh('ThePrimeagen/vim-be-good'),

  -- Treesitter (native API on Neovim >= 0.12; plugin only for parsers)
  gh('nvim-treesitter/nvim-treesitter'),
})

-- Configure plugins that need setup calls.

-- Telescope: ignore noisy patterns (from previous lazy spec)
require('telescope').setup({
  defaults = {
    file_ignore_patterns = {
      '%.git',
      '%.log',
      '%.tmp',
      '%.patch',
      '%tags',
    },
  },
})

-- Telekasten: same options as before
require('telekasten').setup({
  home = vim.fn.expand('~/Notes'),
  dailies = vim.fn.expand('~/Notes/inbox'),
  weeklies = vim.fn.expand('~/Notes/inbox'),

  rename_update_links = true,
  filename_space_subst = '_',
  image_link_style = 'markdown',
  subdirs_in_links = true,

  templates = vim.fn.expand('~/.config/nvim/lua/config/templates'),
  template_new_note = vim.fn.expand('~/.config/nvim/lua/config/templates/minimal.md'),
  template_new_daily = vim.fn.expand('~/.config/nvim/lua/config/templates/minimal.md'),
  template_new_weekly = vim.fn.expand('~/.config/nvim/lua/config/templates/minimal.md'),

  tag_notation = '#tag',
})

-- gen.nvim: Ollama integration
require('gen').setup({
  model = 'codellama',
  quit_map = 'q',
  retry_map = '<c-r>',
  accept_map = '<c-cr>',
  host = 'localhost',
  port = '11434',
  display_mode = 'horizontal-split',
  show_prompt = true,
  show_model = true,
  no_auto_close = true,
  file = false,
  hidden = false,
  init = function(options) pcall(io.popen, 'ollama serve > /dev/null 2>&1 &') end,
  command = function(options)
    local body = { model = options.model, stream = true }
    return 'curl --silent --no-buffer -X POST http://' .. options.host .. ':' .. options.port .. '/api/chat -d $body'
  end,
  result_filetype = 'markdown',
  debug = false,
})

-- ALE: cppcheck linters
vim.g.ale_cpp_cppcheck_options = '--enable=all --std=c++17'
vim.g.ale_c_cppcheck_options = '--enable=all --std=c99'
vim.g.ale_linters = {
  c = { 'cppcheck' },
  cpp = { 'cppcheck' },
}

-- SourceTrail
vim.g.sourcetrail_ip = 'localhost'
vim.g.sourcetrail_to_vim_port = 6666
vim.g.vim_to_sourcetrail_port = 6667

-- Treesitter: native API (Neovim >= 0.12). The plugin only manages parsers;
-- highlighting is enabled via vim.treesitter.start().
-- Parsers are installed on demand (requires the `tree-sitter` CLI).
vim.api.nvim_create_autocmd('FileType', {
  callback = function(args)
    local lang = vim.treesitter.language.get_lang(args.match)
    if lang and vim.treesitter.language.add(lang) then
      pcall(vim.treesitter.start, args.buf)
    end
  end,
})

-- Install parsers used by this config (no-op if already installed).
require('nvim-treesitter').install({ 'c', 'lua', 'python', 'bash', 'markdown' })