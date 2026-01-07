-- Basic Settings
vim.opt.number = true
vim.opt.relativenumber = true
vim.opt.expandtab = true
vim.opt.shiftwidth = 4
vim.opt.tabstop = 4
vim.opt.smartindent = true
vim.opt.wrap = false
vim.opt.termguicolors = true
vim.opt.signcolumn = "yes"
vim.opt.scrolloff = 999
vim.opt.showmatch = true
vim.opt.splitright = true
vim.opt.hlsearch = true
vim.opt.ignorecase = true
vim.opt.incsearch = true
vim.opt.smartcase = true
vim.opt.autoread = true


-- Set leader key
vim.g.mapleader = " "
vim.g.maplocalleader = " "

-- Bootstrap lazy.nvim
local lazypath = vim.fn.stdpath("data") .. "/lazy/lazy.nvim"
if not vim.loop.fs_stat(lazypath) then
  vim.fn.system({
    "git",
    "clone",
    "--filter=blob:none",
    "https://github.com/folke/lazy.nvim.git",
    "--branch=stable",
    lazypath,
  })
end
vim.opt.rtp:prepend(lazypath)

-- Plugin Setup
require("lazy").setup({
  -- Treesitter
  {
    "nvim-treesitter/nvim-treesitter",
    build = ":TSUpdate",
    config = function()
      require("nvim-treesitter.configs").setup({
        ensure_installed = { "c", "lua", "go", "cpp", "python", "javascript", "typescript" },
        sync_install = false,
        auto_install = true,
        highlight = {
          enable = true,
          additional_vim_regex_highlighting = false,
        },
        indent = {
          enable = true,
        },
      })
    end,
  },

  -- Mason (LSP installer)
  {
    "williamboman/mason.nvim",
    config = function()
      require("mason").setup()
    end,
  },

  -- Install LSP servers via Mason
  {
    "WhoIsSethDaniel/mason-tool-installer.nvim",
    dependencies = { "williamboman/mason.nvim" },
    config = function()
      require("mason-tool-installer").setup({
        ensure_installed = {
          "gopls",
          "clangd",
        },
        auto_update = false,
        run_on_start = true,
      })
    end,
  },

  -- Completion
  {
    "hrsh7th/nvim-cmp",
    dependencies = {
      "hrsh7th/cmp-nvim-lsp",
      "hrsh7th/cmp-buffer",
      "hrsh7th/cmp-path",
      "L3MON4D3/LuaSnip",
      "saadparwaiz1/cmp_luasnip",
    },
    config = function()
      local cmp = require("cmp")
      local luasnip = require("luasnip")

      cmp.setup({
        snippet = {
          expand = function(args)
            luasnip.lsp_expand(args.body)
          end,
        },
        mapping = cmp.mapping.preset.insert({
          ["<C-b>"] = cmp.mapping.scroll_docs(-4),
          ["<C-f>"] = cmp.mapping.scroll_docs(4),
          ["<C-Space>"] = cmp.mapping.complete(),
          ["<C-e>"] = cmp.mapping.abort(),
          ["<CR>"] = cmp.mapping.confirm({ select = true }),
          ["<Tab>"] = cmp.mapping(function(fallback)
            if cmp.visible() then
              cmp.select_next_item()
            elseif luasnip.expand_or_jumpable() then
              luasnip.expand_or_jump()
            else
              fallback()
            end
          end, { "i", "s" }),
          ["<S-Tab>"] = cmp.mapping(function(fallback)
            if cmp.visible() then
              cmp.select_prev_item()
            elseif luasnip.jumpable(-1) then
              luasnip.jump(-1)
            else
              fallback()
            end
          end, { "i", "s" }),
        }),
        sources = cmp.config.sources({
          { name = "nvim_lsp" },
          { name = "luasnip" },
        }, {
          { name = "buffer" },
          { name = "path" },
        }),
      })
    end,
  },

  -- LSP Signature Help
  {
    "ray-x/lsp_signature.nvim",
    event = "VeryLazy",
    config = function()
      require("lsp_signature").setup({
        bind = true,
        handler_opts = {
          border = "rounded"
        },
        floating_window = true,
        hint_enable = true,
        hi_parameter = "LspSignatureActiveParameter",
      })
    end,
  },
})

-- LSP Setup using new vim.lsp.config API
local capabilities = require("cmp_nvim_lsp").default_capabilities()

-- Global LSP keymaps
vim.api.nvim_create_autocmd("LspAttach", {
  group = vim.api.nvim_create_augroup("UserLspConfig", {}),
  callback = function(ev)
    local opts = { buffer = ev.buf }
    vim.keymap.set("n", "gD", vim.lsp.buf.declaration, opts)
    vim.keymap.set("n", "gd", vim.lsp.buf.definition, opts)
    vim.keymap.set("n", "K", vim.lsp.buf.hover, opts)
    vim.keymap.set("n", "gi", vim.lsp.buf.implementation, opts)
    vim.keymap.set("n", "<C-k>", vim.lsp.buf.signature_help, opts)
    vim.keymap.set("n", "<leader>e", vim.diagnostic.open_float, opts)
    vim.keymap.set("n", "<leader>rn", vim.lsp.buf.rename, opts)
    vim.keymap.set("n", "<F2>", vim.lsp.buf.rename, opts)
    vim.keymap.set({ "n", "v" }, "<leader>ca", vim.lsp.buf.code_action, opts)
    vim.keymap.set("n", "gr", vim.lsp.buf.references, opts)
    vim.keymap.set("n", "<leader>f", function()
      vim.lsp.buf.format({ async = true })
    end, opts)
  end,
})

-- Configure gopls for Go
vim.lsp.config.gopls = {
  cmd = { "gopls" },
  filetypes = { "go", "gomod", "gowork", "gotmpl" },
  root_markers = { "go.work", "go.mod", ".git" },
  capabilities = capabilities,
  settings = {
    gopls = {
      analyses = {
        unusedparams = true,
      },
      staticcheck = true,
      gofumpt = true,
    },
  },
}

-- Configure clangd for C/C++
vim.lsp.config.clangd = {
  cmd = {
    "clangd",
    "--background-index",
    "--clang-tidy",
    "--header-insertion=iwyu",
    "--completion-style=detailed",
    "--function-arg-placeholders=true",
  },
  filetypes = { "c", "cpp", "objc", "objcpp", "cuda" },
  root_markers = { ".clangd", ".clang-tidy", ".clang-format", "compile_commands.json", "compile_flags.txt", "configure.ac", ".git" },
  capabilities = capabilities,
}

-- Enable LSP servers
vim.lsp.enable("gopls")
vim.lsp.enable("clangd")

-- Build and Test Configuration (Option 1)
-- Set makeprg to run tests by default
vim.opt.makeprg = "make test"

-- Custom keybindings (Option 2)
-- Build and Test keybindings
vim.keymap.set("n", "<leader>b", function()
  vim.lsp.buf.format({ async = true })
  vim.cmd("wa")

  -- Run tests and capture exit code
  local test_result = vim.fn.system("make test")
  local test_exit_code = vim.v.shell_error

  -- Always show test results
  print(test_result)

  if test_exit_code == 0 then
    -- Check for warnings
    local warnings_result = vim.fn.system("make check-warnings")
    local warnings_exit_code = vim.v.shell_error

    if warnings_exit_code ~= 0 then
      print("⚠ Warnings detected - not committing")
      print(warnings_result)
      return
    end
    -- Get current branch
    local current_branch = vim.fn.system("git branch --show-current"):gsub("%s+", "")

    -- Switch to local-dev branch (create if doesn't exist)
    if current_branch ~= "local-dev" then
      local branch_exists = vim.fn.system("git show-ref --verify --quiet refs/heads/local-dev")
      if vim.v.shell_error ~= 0 then
        vim.fn.system("git checkout -b local-dev")
      else
        vim.fn.system("git checkout local-dev")
      end
    end

    -- Stage tracked files
    vim.fn.system("git add -u")

    -- Check if there are changes to commit
    local diff_output = vim.fn.system("git diff --cached --quiet")
    if vim.v.shell_error ~= 0 then
      -- Create commit
      local commit_msg = [[Auto-commit: tests passing]]
      vim.fn.system(string.format("git commit -m %s", vim.fn.shellescape(commit_msg)))
      print("✓ Committed")
    end
  end
end, { desc = "Save, test, and auto-commit if passing" })

vim.keymap.set("n", "<leader>d", function()
  vim.diagnostic.setqflist()
  vim.cmd("copen")
end, { desc = "Show diagnostics in quickfix" })

vim.keymap.set("n", "<leader>m", function()
  vim.cmd("write")
  vim.cmd("!make && ./app")
end, { desc = "Save, build and run ./app" })

vim.keymap.set("n", "<leader>t", function()
  vim.cmd("write")
  vim.cmd("!make test")
end, { desc = "Save and run tests" })

vim.keymap.set("n", "<leader>c", ":!make clean<CR>", { desc = "Clean build artifacts" })

-- Quickfix navigation (useful for jumping to errors from :make)
vim.keymap.set("n", "[q", ":cprev<CR>", { desc = "Previous quickfix item" })
vim.keymap.set("n", "]q", ":cnext<CR>", { desc = "Next quickfix item" })

-- Toggle quickfix window
vim.keymap.set("n", "<leader>q", function()
  local qf_exists = false
  for _, win in pairs(vim.fn.getwininfo()) do
    if win["quickfix"] == 1 then
      qf_exists = true
    end
  end
  if qf_exists then
    vim.cmd("cclose")
  else
    vim.cmd("copen")
  end
end, { desc = "Toggle quickfix window" })

-- Exit terminal mode with Escape
vim.keymap.set('t', '<Esc>', '<C-\\><C-n>', { desc = 'Exit terminal mode' })

-- Window/pane navigation
vim.keymap.set('n', '<leader>h', '<C-w>h', { desc = 'Move to left pane' })
vim.keymap.set('n', '<leader>j', '<C-w>j', { desc = 'Move to below pane' })
vim.keymap.set('n', '<leader>k', '<C-w>k', { desc = 'Move to above pane' })
vim.keymap.set('n', '<leader>l', '<C-w>l', { desc = 'Move to right pane' })

-- Buffer navigation
vim.keymap.set('n', '<leader>bn', ':bnext<CR>', { desc = 'Next buffer' })
vim.keymap.set('n', '<leader>bp', ':bprevious<CR>', { desc = 'Previous buffer' })
vim.keymap.set('n', '<leader>bd', ':bdelete<CR>', { desc = 'Delete buffer' })
vim.keymap.set('n', '<leader><leader>', '<C-^>', { desc = 'Toggle to alternate buffer' })

-- Jump list navigation
vim.keymap.set('n', '<leader>i', '<C-i>', { desc = 'Jump inward/backward' })
vim.keymap.set('n', '<leader>o', '<C-o>', { desc = 'Jump outward/forward' })


-- Cheatsheet
vim.keymap.set('n', '<leader>?', ':e ~/.config/nvim/cheatsheet.md<CR>', { desc = 'Open cheatsheet' })
