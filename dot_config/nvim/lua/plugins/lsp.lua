local function clangd_config(filetypes)
  return {
    extends = 'clangd',
    filetypes = filetypes,
    cmd = {
      'clangd',
      '--background-index',
      '--clang-tidy',
      '--header-insertion=iwyu',
      '--completion-style=detailed',
      '--function-arg-placeholders',
      '--fallback-style=llvm',
    },
    init_options = {
      usePlaceholders = true,
      completeUnimported = true,
      clangdFileStatus = true,
    },
    on_clear_imports = function(bufnr)
      vim.keymap.set('n', '<leader>co', function()
        vim.lsp.buf.code_action({
          apply = true,
          filter = function(action)
            return action.title == 'Fix all include-cleaner findings'
          end,
        })
      end, { buffer = bufnr, desc = 'Clear unused includes' })
    end,
  }
end

local servers = {
  lua_ls = {
    root_markers = { '.luarc.json', '.luarc.jsonc', '.git', 'init.lua' },
    single_file_support = false,
    settings = {
      Lua = {
        diagnostics = { globals = { 'vim' } },
      },
    },
  },

  vtsls = {
    settings = {
      vtsls = {
        format = { enable = false },
      },
    },
    on_clear_imports = function(bufnr)
      vim.keymap.set('n', '<leader>co', function()
        vim.lsp.buf.code_action({
          apply = true,
          context = {
            only = { 'source.organizeImports' },
            diagnostics = {},
          },
        })
      end, { buffer = bufnr, desc = 'Clear unused imports' })
    end,
  },

  emmet_language_server = {
    filetypes = {
      'css',
      'html',
      'javascriptreact',
      'less',
      'sass',
      'scss',
      'typescriptreact',
      'vue',
    },
  },

  clangd_c = clangd_config({ 'c' }),

  clangd_cpp = clangd_config({ 'cpp' }),

  basedpyright = {
    cmd = {
      vim.fn.stdpath('data') .. '/mason/bin/basedpyright-langserver',
      '--stdio',
    },
    settings = {
      basedpyright = {
        analysis = {
          extraPaths = { 'src' },
          autoImportCompletions = true,
          indexing = true,
          diagnosticMode = 'workspace',
          autoSearchPaths = true,
          useLibraryCodeForTypes = true,
          typeCheckingMode = 'basic',
        },
      },
    },
    on_clear_imports = function(bufnr)
      vim.keymap.set('n', '<leader>co', function()
        vim.lsp.buf.code_action({
          apply = true,
          context = { only = { 'source.organizeImports' } },
        })
      end, { buffer = bufnr, desc = 'Clear unused imports' })
    end,
  },
}

return {
  {
    'KostkaBrukowa/definition-or-references.nvim',
    opts = {},
    init = function()
      vim.api.nvim_set_hl(0, 'qfLineNr', { fg = '#7aa2f7', bold = true })
      vim.api.nvim_set_hl(0, 'TroublePos', { fg = '#7aa2f7', bold = true })
    end,
  },
  {
    'mason-org/mason.nvim',
    config = function()
      require('mason').setup({
        ui = {
          icons = {
            package_installed = '✓',
            package_pending = '➜',
            package_uninstalled = '✗',
          },
        },
      })
    end,
  },

  {
    'neovim/nvim-lspconfig',
    config = function()
      local def_or_ref = require('definition-or-references')

      vim.api.nvim_create_autocmd('LspAttach', {
        callback = function(event)
          vim.keymap.set('n', 'gd', function()
            def_or_ref.definition_or_references()
          end, { buffer = event.buf, desc = 'Go to definition or references' })
          vim.keymap.set('n', 'gD', vim.lsp.buf.declaration, { buffer = event.buf, desc = 'Go to declaration' })
          vim.keymap.set('n', 'gi', vim.lsp.buf.implementation, { buffer = event.buf, desc = 'Go to implementation' })
          vim.keymap.set('n', 'go', vim.lsp.buf.type_definition, { buffer = event.buf, desc = 'Go to type definition' })
          vim.keymap.set('n', 'gr', vim.lsp.buf.references, { buffer = event.buf, desc = 'List references' })
          vim.keymap.set('n', 'K', vim.lsp.buf.hover, { buffer = event.buf, desc = 'Hover documentation' })
          vim.keymap.set('n', '<C-k>', vim.lsp.buf.signature_help, { buffer = event.buf, desc = 'Signature help' })
          vim.keymap.set('n', '<leader>rn', vim.lsp.buf.rename, { buffer = event.buf, desc = 'Rename symbol' })
          vim.keymap.set(
            { 'n', 'v' },
            '<leader>ca',
            vim.lsp.buf.code_action,
            { buffer = event.buf, desc = 'Code actions' }
          )

          local client = vim.lsp.get_client_by_id(event.data.client_id)
          if not client then
            return
          end

          local server_name = client.name

          if server_name == 'clangd_c' or server_name == 'clangd_cpp' then
            server_name = 'clangd'
          end

          local server_config = servers[server_name]

          if server_config and server_config.on_clear_imports then
            server_config.on_clear_imports(event.buf)
          end
        end,
      })

      vim.env.PATH = vim.fn.stdpath('data') .. '/mason/bin:' .. vim.env.PATH

      local capabilities = require('blink.cmp').get_lsp_capabilities()

      for server_name, config in pairs(servers) do
        local base = config.extends
            and vim.lsp.config[config.extends]
            or {}

        local opts = vim.tbl_deep_extend('force', {}, base, config)

        opts.extends = nil
        opts.name = server_name
        opts.capabilities = vim.tbl_deep_extend(
          'force', {}, capabilities, opts.capabilities or {}
        )

        vim.lsp.config(server_name, opts)
        vim.lsp.enable(server_name)
      end
    end,
  },
}
