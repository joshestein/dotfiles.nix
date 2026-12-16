return {
  { -- Highlight, edit, and navigate code
    'nvim-treesitter/nvim-treesitter',
    branch = 'main',
    lazy = false, -- does not support lazy-loading
    build = ':TSUpdate',
    config = function()
      local treesitter = require 'nvim-treesitter'

      treesitter.install { 'bash', 'c', 'html', 'lua', 'markdown', 'markdown_inline', 'python', 'vim', 'vimdoc' }

      local function start(buf, lang)
        if not vim.api.nvim_buf_is_valid(buf) or not pcall(vim.treesitter.start, buf, lang) then
          return
        end
        if lang == 'ruby' then
          -- Ruby depends on vim's regex highlighting system for indent rules
          vim.bo[buf].syntax = 'on'
        elseif vim.treesitter.query.get(lang, 'indents') then
          vim.bo[buf].indentexpr = "v:lua.require'nvim-treesitter'.indentexpr()"
        end
      end

      vim.api.nvim_create_autocmd('FileType', {
        desc = 'Start treesitter, and install the parser if it is missing',
        group = vim.api.nvim_create_augroup('treesitter-start', { clear = true }),
        callback = function(event)
          local lang = vim.treesitter.language.get_lang(event.match)
          if not lang then
            return
          end
          if vim.treesitter.language.add(lang) then
            start(event.buf, lang)
          elseif vim.list_contains(treesitter.get_available(), lang) then
            treesitter.install(lang):await(vim.schedule_wrap(function()
              start(event.buf, lang)
            end))
          end
        end,
      })
    end,
  },
}
