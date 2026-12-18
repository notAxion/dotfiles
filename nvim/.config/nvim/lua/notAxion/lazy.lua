-- Bootstrap lazy.nvim
local lazypath = vim.fn.stdpath("data") .. "/lazy/lazy.nvim"
if not (vim.uv or vim.loop).fs_stat(lazypath) then
  local lazyrepo = "https://github.com/folke/lazy.nvim.git"
  local out = vim.fn.system({ "git", "clone", "--filter=blob:none", "--branch=stable", lazyrepo, lazypath })
  if vim.v.shell_error ~= 0 then
    vim.api.nvim_echo({
      { "Failed to clone lazy.nvim:\n", "ErrorMsg" },
      { out, "WarningMsg" },
      { "\nPress any key to exit..." },
    }, true, {})
    vim.fn.getchar()
    os.exit(1)
  end
end
vim.opt.rtp:prepend(lazypath)

require("lazy").setup({

  {
    "nvim-telescope/telescope.nvim",
    tag = "v0.2.1",
    -- or                            , branch = '0.1.x',
    dependencies = {
      { "nvim-lua/plenary.nvim" },
      { "nvim-telescope/telescope-fzf-native.nvim", build = "make" },
      { "ronandalton/telescope-recent-files.nvim" },
    },
    config = function()
      require("telescope").setup({
        pickers = {
          oldfiles = {
            file_ignore_patterns = { "timesyncd%.conf" },
          },
        },
        extensions = {
          fzf = {},
        },
      })

      require("telescope").load_extension("fzf")
      require("telescope").load_extension("recent-files")
    end,
  },

  -- 'morhetz/gruvbox',
  "ellisonleao/gruvbox.nvim",
  -- 'navarasu/onedark.nvim',
  -- 'nanotech/jellybeans.vim',
  -- 'sickill/vim-monokai',
  -- 'fatih/molokai',

  -- git wrapper magic
  "tpope/vim-fugitive",

  { -- Highlight, edit, and navigate code
    "nvim-treesitter/nvim-treesitter",
    lazy = false,
    build = ":TSUpdate",
    -- build = function()
    --   pcall(require("nvim-treesitter.install").update({ with_sync = true }))
    -- end,
  },
  {
    "nvim-treesitter/nvim-treesitter-context",
    opts = {
      multiline_threshold = 5,
    },
  },

  -- to show inline git changes
  -- "mhinz/vim-signify",
  {
    "petertriho/nvim-scrollbar",
    -- branch = "refactor/v2",
    opts = {
      scrollbar = {
        overlap = {
          reserve = true,
        },
      },
    },
    -- lazy = true,
    -- dependencies = { "lewis6991/gitsigns.nvim" },
    -- opts = {
    --   providers = { gitsigns = true },
    -- },
    -- config = function ()
    -- 	require("scrollbar").setup()
    -- end
  },
  {
    "lewis6991/gitsigns.nvim",
    -- config = function()
    --   require("gitsigns").setup()
    --   -- require("scrollbar.handlers.gitsigns").setup()
    --   require("scrollbar").setup({
    --     providers = { gitsigns = true },
    --   })
    -- end,
  },

  "mbbill/undotree",
  -- "numToStr/Comment.nvim",
  "windwp/nvim-autopairs",
  {
    "aserowy/tmux.nvim",
    opts = {},
    -- config = function()
    -- 	return require("tmux").setup()
    -- end,
  },

  {
    "tadmccorkle/markdown.nvim",
    ft = "markdown", -- or 'event = "VeryLazy"'
    opts = {
      -- configuration here or empty for defaults
      mappings = false,
      -- on_attach = function(bufnr)
      --   local map = vim.keymap.set
      --   local opts = { buffer = bufnr }
      --   map({ "n", "i" }, "<M-l><M-o>", "<Cmd>MDListItemBelow<CR>", opts)
      --   map({ "n", "i" }, "<M-L><M-O>", "<Cmd>MDListItemAbove<CR>", opts)
      --   map("n", "<M-c>", "<Cmd>MDTaskToggle<CR>", opts)
      --   map("x", "<M-c>", ":MDTaskToggle<CR>", opts)
      -- end,
      on_attach = function(bufnr)
        local function buffer_map(mode, lhs, rhs, desc)
          vim.keymap.set(mode, lhs, rhs, { buffer = bufnr, desc = desc, silent = true })
        end

        -- ⭐⭐⭐ This is the new bit:
        -- Attempt to insert a list item if the current line is not empty
        local md_list = require("markdown.list")
        local function insert_list_item(direction)
          local line_contents = vim.trim(vim.fn.getline("."))
          if vim.fn.empty(line_contents) == 1 then
            return false
          end

          return direction == "above" and md_list.insert_list_item_above() or md_list.insert_list_item_below()
        end

        -- New list item below on `o` if in a list
        buffer_map("n", "o", function()
          -- ⭐⭐⭐ Example usage:
          local list_item_inserted = insert_list_item()
          if not list_item_inserted then
            vim.api.nvim_feedkeys("o", "n", false)
          end
        end, "Insert list item below")

        -- New list item above on `O` if in a list
        buffer_map("n", "O", function()
          local list_item_inserted = insert_list_item("above")
          if not list_item_inserted then
            vim.api.nvim_feedkeys("O", "n", false)
          end
        end, "Insert list item above")

        -- New list item below on `<cr>` if in a list and at the end of the line
        buffer_map("i", "<cr>", function()
          local is_eol = vim.fn.col(".") == vim.fn.col("$")
          local list_item_inserted = is_eol and insert_list_item()
          if not list_item_inserted then
            local key = vim.api.nvim_replace_termcodes("<cr>", true, false, true)
            vim.api.nvim_feedkeys(key, "n", false)
          end
        end, "Insert list item below")
      end,
    },
  },
  {
    -- INFO this is not being maintained, changing to its fork(i think)
    -- "iamcco/markdown-preview.nvim",
    "selimacerbas/markdown-preview.nvim",
    dependencies = { "selimacerbas/live-server.nvim" },
    ft = { "md" },
    config = function()
      require("markdown_preview").setup({
        -- all optional; sane defaults shown
        instance_mode = "takeover", -- "takeover" (one tab) or "multi" (tab per instance)
        port = 0, -- 0 = auto (8421 for takeover, OS-assigned for multi)
        open_browser = true,
        debounce_ms = 300,
      })
    end,
  },

  {
    "VonHeikemen/lsp-zero.nvim",
    branch = "v4.x",
    dependencies = {
      -- LSP Support
      { "neovim/nvim-lspconfig" },
      { "williamboman/mason.nvim" },
      { "williamboman/mason-lspconfig.nvim" },

      -- Formatter Support
      -- { "mhartington/formatter.nvim" },

      -- Autocompletion
      { "hrsh7th/nvim-cmp" },
      { "hrsh7th/cmp-buffer" },
      { "hrsh7th/cmp-cmdline" },
      { "hrsh7th/cmp-path" },
      { "saadparwaiz1/cmp_luasnip" },
      { "hrsh7th/cmp-nvim-lsp" },
      { "hrsh7th/cmp-nvim-lua" },

      -- Snippets
      { "L3MON4D3/LuaSnip" },
      { "rafamadriz/friendly-snippets" },

      -- useful status update for LSP
      {
        "j-hui/fidget.nvim",
        version = "v1.6.1",
      },
    },
  },

  {
    "stevearc/conform.nvim",
    event = { "BufReadPre", "BufNewFile" },
    opts = function()
      local mason_reg = require("mason-registry")

      local formatters = {}
      local formatters_by_ft = {
        --         "prettier",
        --         "shfmt",
        --         "gofmt",
        --         "goimports",
        --         "golines",
        --         "stylua",
        --         "dartformat",
        --         "ruff",
        --         "checkstyle",
        --         "google-java-format",
        go = { "goimports", "gofmt" },
        -- Conform will run the first available formatter
        javascript = { "prettierd", "prettier", stop_after_first = true },
      }

      -- add diff langue vs filetype
      local keymap = {
        ["c++"] = "cpp",
        ["c#"] = "cs",
      }

      -- add dif conform vs mason
      local name_map = {
        ["cmakelang"] = "cmake_format",
        ["deno"] = "deno_fmt",
        ["elm-format"] = "elm_format",
        ["gdtoolkit"] = "gdformat",
        ["nixpkgs-fmt"] = "nixpkgs_fmt",
        ["opa"] = "opa_fmt",
        ["php-cs-fixer"] = "php_cs_fixer",
        ["ruff"] = "ruff_format",
        ["sql-formatter"] = "sql_formatter",
        ["xmlformatter"] = "xmlformat",
      }

      for _, pkg in pairs(mason_reg.get_installed_packages()) do
        for _, type in pairs(pkg.spec.categories) do
          -- only act upon a formatter
          if type == "Formatter" then
            -- if formatter doesn't have a builtin config, create our own from a generic template
            if not require("conform").get_formatter_config(pkg.spec.name) then
              -- the key of the entry to this table
              -- is the name of the bare executable
              -- the actual value may not be the absolute path
              -- in some cases
              local bin = next(pkg.spec.bin)
              -- this should be replaced by a function
              -- that quieries the configured mason install path
              local prefix = vim.fn.stdpath("data") .. "/mason/bin/"

              formatters[pkg.spec.name] = {
                command = prefix .. bin,
                args = { "$FILENAME" },
                stdin = true,
                require_cwd = false,
              }
            end

            -- finally add the formatter to it's compatible filetype(s)
            for _, ft in pairs(pkg.spec.languages) do
              local ftl = string.lower(ft)
              local ready = mason_reg.get_package(pkg.spec.name):is_installed()
              if ready then
                if keymap[ftl] ~= nil then
                  ftl = keymap[ftl]
                end
                if name_map[pkg.spec.name] ~= nil then
                  pkg.spec.name = name_map[pkg.spec.name]
                end
                formatters_by_ft[ftl] = formatters_by_ft[ftl] or {}
                table.insert(formatters_by_ft[ftl], pkg.spec.name)
              end
            end
          end
        end
      end

      formatters_by_ft["go"] = { "goimports", "gofmt", "gofumpt", "goimports", "golines" }

      return {
        format_on_save = {
          lsp_fallback = true,
          timeout_ms = 500,
        },
        formatters = formatters,
        formatters_by_ft = formatters_by_ft,
      }
    end,
    config = function(_, opts)
      local conform = require("conform")
      print(opts)
      conform.setup(opts)
      vim.keymap.set({ "n", "v" }, "<leader>=", function()
        conform.format({
          lsp_fallback = true,
          async = false,
          timeout_ms = 500,
        })
      end, { desc = "Format file or range (in visual mode)" })
    end,
  },

  -- mason installed formatter
  -- {
  --   {
  --     "nvimtools/none-ls.nvim",
  --     config = function()
  --       local nls = require("null-ls")
  --       local fmt = nls.builtins.formatting
  --       local dgn = nls.builtins.diagnostics
  --       local augroup = vim.api.nvim_create_augroup("LspFormatting", {})
  --       nls.setup({
  --         sources = {
  --           -- # FORMATTING #
  --           fmt.google_java_format.with({ extra_args = { "--aosp" } }),
  --           -- # DIAGNOSTICS #
  --           dgn.checkstyle.with({
  --             extra_args = {
  --               "-c",
  --               -- vim.fn.expand("~/.config/checkstyle/sun_checks.xml"),
  --               vim.fn.expand("~/.config/checkstyle/google_checks.xml"),
  --             },
  --           }),
  --         },
  --         on_attach = function(client, bufnr)
  --           if client and client:supports_method("textDocument/formatting") then
  --             vim.api.nvim_clear_autocmds({ group = augroup, buffer = bufnr })
  --             vim.api.nvim_create_autocmd("BufWritePre", {
  --               group = augroup,
  --               buffer = bufnr,
  --               callback = function()
  --                 vim.lsp.buf.format({ bufnr = bufnr })
  --               end,
  --             })
  --           end
  --         end,
  --       })
  --     end,
  --   },
  --   {
  --     "jay-babu/mason-null-ls.nvim",
  --     event = { "BufReadPre", "BufNewFile" },
  --     dependencies = {
  --       "williamboman/mason.nvim",
  --       "nvimtools/none-ls.nvim",
  --     },
  --     opts = {
  --       ensure_installed = {
  --         "prettier",
  --         "shfmt",
  --         "gofmt",
  --         "goimports",
  --         "golines",
  --         "stylua",
  --         "dartformat",
  --         "ruff",
  --         "checkstyle",
  --         "google-java-format",
  --       },
  --       -- automatic_installation = false,
  --       handlers = {},
  --     },
  --   },
  -- },

  { "b0o/schemastore.nvim", lazy = true, ft = { "json", "yaml", "yml" } },

  -- breadcrumbs (statusbar/winbar shows current code context)
  {
    "SmiteshP/nvim-navic",
    dependencies = "neovim/nvim-lspconfig",
  },

  -- popup display to navigate at different levels of code
  --	{
  -- 	"SmiteshP/nvim-navbuddy",
  -- 	dependencies = {
  -- 		"neovim/nvim-lspconfig",
  -- 		"SmiteshP/nvim-navic",
  -- 		"MunifTanjim/nui.nvim",
  -- 		"numToStr/Comment.nvim",        -- Optional
  -- 		"nvim-telescope/telescope.nvim" -- Optional
  -- 	}
  -- },

  -- lsp, debug application, hot reload etc for flutter
  {
    "akinsho/flutter-tools.nvim",
    ft = { "dart" },
    dependencies = {
      "nvim-lua/plenary.nvim",
      "stevearc/dressing.nvim", -- optional for vim.ui.select
    },
  },

  -- debugging
  { "mfussenegger/nvim-dap" },
  -- 'rcarriga/nvim-dap-ui',
  {
    "rcarriga/nvim-dap-ui",
    lazy = true,
    dependencies = {
      "mfussenegger/nvim-dap",
      "nvim-neotest/nvim-nio",
    },
  },
  { "theHamsta/nvim-dap-virtual-text", lazy = true },
  -- 'nvim-telescope/telescope-dap.nvim',
  {
    "mxsdev/nvim-dap-vscode-js",
    lazy = true,
    dependencies = {
      "mfussenegger/nvim-dap",
      {
        "microsoft/vscode-js-debug",
        lazy = true,
        build = "npm install --legacy-peer-deps --ignore-scripts --omit=dev --no-save && npm install gulp --no-save && npx gulp vsDebugServerBundle && rm -r out/dist && mv dist out",
      },
    },
  },
  {
    "jay-babu/mason-nvim-dap.nvim",
    dependencies = {
      "williamboman/mason.nvim",
      "mfussenegger/nvim-dap",
    },
  },

  {
    "leoluz/nvim-dap-go",
    dependencies = "mfussenegger/nvim-dap",
    opts = {},
    -- config = function(_, opts)
    -- 	require("dap-go").setup(opts)
    -- end,
  },
  {
    "mfussenegger/nvim-dap-python",
    dependencies = "mfussenegger/nvim-dap",
    -- opts = {},
  },
  -- some neet features for go
  {
    "olexsmir/gopher.nvim",
    lazy = true,
    ft = { "go" },
    -- branch = "develop",
    opts = {
      gotag = {
        transform = "snakecase",
      },
    },
    -- a failed attempt at creating a custom command
    -- config = function(_, opts)
    --   -- 1. Initialize gopher with your usual setup options
    --   local gopher = require("gopher")
    --   gopher.setup(opts)
    --
    --   -- 2. Define the custom command inside the config section
    --   vim.api.nvim_create_user_command("GoTagAddTransform", function(opts)
    --     local args = vim.split(opts.args, "%s+", { trimempty = true })
    --     local tag = args[1]
    --     local transform = args[2]
    --
    --     if not tag or not transform then
    --       vim.notify("Usage: GoTagAddTransform <tag> <transform>", vim.log.levels.ERROR)
    --       return
    --     end
    --
    --     -- Save, swap, run, and restore
    --     local old_transform = gopher.config.gotag.transform
    --     gopher.config.gotag.transform = transform
    --     gopher.tags.add(tag)
    --     gopher.config.gotag.transform = old_transform
    --   end, {
    --     nargs = "+",
    --     desc = "Add Go tags with a temporary transform style",
    --   })
    -- end,
    build = function()
      vim.cmd([[silent! GoInstallDeps]])
    end,
  },
  -- 'mfussenegger/nvim-jdtls',
  -- "nvim-java/nvim-java",

  -- {
  -- 	"linux-cultist/venv-selector.nvim",
  -- 	dependencies = {
  -- 		"neovim/nvim-lspconfig",
  -- 		{ "nvim-telescope/telescope.nvim", tag = "v0.2.1", dependencies = { "nvim-lua/plenary.nvim" } }, -- optional: you can also use fzf-lua, snacks, mini-pick instead.
  -- 	},
  -- 	ft = "python", -- Load when opening Python files
  -- 	keys = {
  -- 		{ ",v", "<cmd>VenvSelect<cr>" }, -- Open picker on keymap
  -- 	},
  -- 	opts = { -- this can be an empty lua table - just showing below for clarity.
  -- 		search = {}, -- if you add your own searches, they go here.
  -- 		options = {}, -- if you add plugin options, they go here.
  -- 	},
  -- },

  { "ThePrimeagen/vim-be-good", lazy = true },
  {
    "stevearc/oil.nvim",
    lazy = false,
    opts = {
      default_file_explorer = true,
      view_options = {
        -- Show files and directories that start with "."
        show_hidden = true,
      },
    },
    keys = {
      { "<leader>f", "<cmd>Oil<cr>", desc = "open oil file explorer" },
      -- can't disable like this for some reason
      -- { "<C-l>", false },
      -- { "g?", false },
    },
    -- config = function()
    -- 	require("oil").setup()
    -- end,
  },
  {
    "cameron-wags/rainbow_csv.nvim",
    opts = {},
    -- config = function()
    -- 	require("rainbow_csv").setup()
    -- end,
    -- optional lazy-loading below
    -- module = {
    -- 	"rainbow_csv",
    -- 	"rainbow_csv.fns",
    -- },
    ft = {
      "csv",
      "tsv",
      "csv_semicolon",
      "csv_whitespace",
      "csv_pipe",
      "rfc_csv",
      "rfc_semicolon",
    },
  },
  {
    "folke/todo-comments.nvim",
    dependencies = { "nvim-lua/plenary.nvim" },
    config = function()
      require("todo-comments").setup({
        highlight = {
          pattern = [[.*\s<(KEYWORDS)\s*]], -- pattern or table of patterns, used for highlighting (vim regex)
        },
        search = {
          pattern = [[\b(KEYWORDS)\b]], -- might give false positives default = [[\b(KEYWORDS):]]
        },
      })
    end,
  },
  {
    "NickvanDyke/opencode.nvim",
    dependencies = {
      -- Recommended for `ask()` and `select()`.
      -- Required for `snacks` provider.
      ---@module 'snacks' <- Loads `snacks.nvim` types for configuration intellisense.
      { "folke/snacks.nvim", lazy = false, opts = { input = {}, picker = {}, terminal = {} } },
    },
    config = function()
      ---@type opencode.Opts
      vim.g.opencode_opts = {
        -- Your configuration, if any — see `lua/opencode/config.lua`, or "goto definition".
      }

      -- Required for `opts.events.reload`.
      vim.o.autoread = true

      vim.keymap.set("n", "<leader>oa", function()
        require("opencode").ask("@buffer: ", { submit = true })
      end, { desc = "Ask opencode" })
      vim.keymap.set("v", "<leader>oa", function()
        require("opencode").ask("@this: ", { submit = true })
      end, { desc = "Ask opencode" })
      -- Recommended/example keymaps.
      -- vim.keymap.set({ "n", "x" }, "<C-a>", function() require("opencode").ask("@this: ", { submit = true }) end, { desc = "Ask opencode" })
      -- vim.keymap.set({ "n", "x" }, "<C-x>", function() require("opencode").select() end, { desc = "Execute opencode action…" })
      -- vim.keymap.set({ "n", "x" }, "ga", function() require("opencode").prompt("@this") end, { desc = "Add to opencode" })
      -- vim.keymap.set({ "n", "t" }, "<C-.>", function() require("opencode").toggle() end, { desc = "Toggle opencode" })
      -- vim.keymap.set("n", "<S-C-u>", function() require("opencode").command("session.half.page.up") end, { desc = "opencode half page up" })
      -- vim.keymap.set("n", "<S-C-d>", function() require("opencode").command("session.half.page.down") end, { desc = "opencode half page down" })
      -- -- You may want these if you stick with the opinionated "<C-a>" and "<C-x>" above — otherwise consider "<leader>o".
      -- vim.keymap.set("n", "+", "<C-a>", { desc = "Increment", noremap = true })
      -- vim.keymap.set("n", "-", "<C-x>", { desc = "Decrement", noremap = true })
    end,
  },
})
