-- Termux is Linux but can't run glibc/.NET binaries, so keep .NET-based
-- tooling disabled there (the config is shared between all platforms).
local is_termux = vim.env.PREFIX ~= nil and vim.env.PREFIX:find("com.termux", 1, true) ~= nil

return {
  {
    "nvim-treesitter/nvim-treesitter",
    opts = {
      ensure_installed = {
        "bash",
        "c",
        "cpp",
        "javascript",
        "typescript",
        "html",
        "css",
        "svelte",
        "c_sharp",
      },
      highlight = {
        enable = true,
      },
      indent = {
        enable = true,
      },
      autotag = {
        enable = true,
      },
    },
  },

  {
    "neovim/nvim-lspconfig",
    opts = {
      inlay_hints = { enabled = true },
      servers = {
        tailwindcss = {
          settings = {
            tailwindCSS = {
              experimental = {
                classRegex = {
                  { [[class[:]?%s*[:=]?%s*["'`]([^"'`}]*)["'`}]], 1 },
                },
              },
            },
          },
        },

        svelte = {},

        -- nil_ls is a cargo package; only use it when cargo/nil is available
        -- so mason doesn't repeatedly fail installing it.
        nil_ls = {
          enabled = vim.fn.executable("nil") == 1 or vim.fn.executable("cargo") == 1,
        },

        marksman = {
          -- .NET binary: NixOS doesn't expose ICU and Termux can't run it at all.
          enabled = not is_termux,
          cmd_env = {
            DOTNET_SYSTEM_GLOBALIZATION_INVARIANT = "1",
          },
        },

        -- omnisharp = {
        --   -- Explicitly tell lspconfig to use the dotnet-driven assembly runner
        --   cmd = { "/home/botlap/.local/share/nvim/mason/bin/OmniSharp" },
        --   enable_roslyn_analyzers = true,
        --   organize_imports_on_format = true,
        --   enable_import_completion = true,
        -- },
        omnisharp = { enabled = false },

        -- 2. Disable csharp_ls so it doesn't clash with omnisharp
        csharp_ls = {
          enabled = false,
        },

        basedpyright = {
          settings = {
            basedpyright = {
              analysis = {
                autoImportCompletions = true,
                diagnosticSeverityOverrides = {
                  reportUninitializedInstanceVariable = "none",
                  reportUnknownParameterType = "none",
                  reportUnknownMemberType = "none",
                  reportUnknownVariableType = "none",
                  reportUnknownArgumentType = "none",
                  reportUnusedCallResult = "none",
                  reportUnusedVariable = "none",
                  reportAny = "none",
                  reportMissingParameterType = "none",
                },
              },
            },
          },
        },

        clangd = {
          mason = false,
          cmd = {
            "clangd",
            "--background-index",
            "--clang-tidy",
            "--query-driver=**/*gcc*,**/*g++*,**/*clang*,*xtensa*",
            "--fallback-style=Google",
          },
          root_dir = function(fname)
            local util = require("lspconfig.util")
            return util.root_pattern("compile_commands.json", "compile_flags.txt", "platformio.ini", ".clangd", ".git")(
              fname
            ) or vim.fs.dirname(fname) or vim.uv.cwd()
          end,
          capabilities = {
            offsetEncoding = { "utf-16" },
          },
        },
      },
      setup = {
        svelte = function(_, opts)
          require("lspconfig").svelte.setup(opts)
          vim.g.vim_svelte_plugin_use_typescript = 1
          return true
        end,
        clangd = function(_, opts)
          require("lspconfig").clangd.setup(opts)
          return true -- Prevents LazyVim default handler from double-running
        end,
      },
    },
    diagnostics = {
      virtual_text = {
        severity = vim.diagnostic.severity.ERROR,
      },
      signs = {
        severity = vim.diagnostic.severity.ERROR,
      },
      underline = {
        severity = vim.diagnostic.severity.ERROR,
      },
    },
  },
  {
    "seblyng/roslyn.nvim",
    ft = "cs",
    enabled = vim.fn.executable("dotnet") == 1,
    opts = {},
  },
  {
    "mason-org/mason.nvim",
    event = "UIEnter",
    dependencies = {
      "WhoIsSethDaniel/mason-tool-installer.nvim",
    },
    config = true,
    opts = function(_, opts)
      opts.registries = opts.registries or {}
      table.insert(opts.registries, "github:Crashdummyy/mason-registry")
      table.insert(opts.registries, "github:mason-org/mason-registry")
    end,
  },
  {
    "WhoIsSethDaniel/mason-tool-installer.nvim",
    config = function()
      local ensure_installed = {
        "bash-language-server",
        "css-lsp",
        "cpplint",
        -- "cpptools",
        "cssmodules-language-server",
        -- "elixir-ls",
        -- "emmet-language-server",
        -- "emmet-ls",
        "eslint-lsp",
        -- "html-lsp",
        "json-lsp",
        "lua-language-server",
        "pylsp",
        -- "ruff",
        -- "nextls",
        -- "basedpyright",
        "svelte-language-server",
        "prettier",
        "prisma-language-server",
        "rust-analyzer",
        "tailwindcss-language-server",
        "typescript-language-server",
        -- "nixfmt",
        "statix",
        "golangci-lint",
      }

      -- Roslyn is a .NET tool (and omnisharp is disabled), so only install it
      -- where dotnet actually exists (NixOS/Linux, not Termux).
      if vim.fn.executable("dotnet") == 1 then
        table.insert(ensure_installed, "roslyn")
      end

      require("mason-tool-installer").setup({
        ensure_installed = ensure_installed,
        auto_update = true,
      })
    end,
  },
}
