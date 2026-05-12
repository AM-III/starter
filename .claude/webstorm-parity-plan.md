# Plan: WebStorm Feature Parity in Neovim + LazyVim

## Context

Fresh LazyVim install with no extras or custom config. The goal is to replicate WebStorm's core developer experience for a TypeScript/JavaScript + React + Vue stack, including language intelligence, formatting/linting, debugging, testing, database tooling, and project navigation. No AI tools requested.

LazyVim already provides: file explorer (neo-tree), fuzzy finder (fzf-lua/telescope), LSP framework (nvim-lspconfig + mason), completion (nvim-cmp), statusline (lualine), git decorations (gitsigns), and syntax highlighting (treesitter).

---

## Step 1 — Enable LazyVim Extras (`lazyvim.json`)

Edit `lazyvim.json` to add to the `"extras"` array:

```json
{
  "extras": [
    "lazyvim.lang.typescript",
    "lazyvim.lang.vue",
    "lazyvim.lang.json",
    "lazyvim.lang.css",
    "lazyvim.lang.html",
    "lazyvim.formatting.prettier",
    "lazyvim.linting.eslint",
    "lazyvim.dap.core",
    "lazyvim.test.core",
    "lazyvim.editor.aerial",
    "lazyvim.util.rest",
    "lazyvim.util.spectre",
    "lazyvim.git.fugitive",
    "lazyvim.util.inc-rename"
  ]
}
```

**What each extra provides:**

| Extra | WebStorm equivalent |
|---|---|
| `lang.typescript` | JS/TS IntelliSense, vtsls LSP, Mason installs eslint/prettier/ts tools |
| `lang.vue` | Vue SFC support, volar LSP |
| `lang.json` | JSON + schemastore (autocomplete in package.json, tsconfig, etc.) |
| `lang.css` | CSS/SCSS/Less LSP + Tree-sitter |
| `lang.html` | HTML LSP + Tree-sitter |
| `formatting.prettier` | Auto-format on save via Prettier |
| `linting.eslint` | ESLint diagnostics via nvim-lint |
| `dap.core` | Breakpoints, step-through, variable watches (nvim-dap + nvim-dap-ui) |
| `test.core` | Test runner panel (neotest) |
| `editor.aerial` | Structure/Outline panel — like WebStorm's "Structure" window |
| `util.rest` | HTTP client for .http files (kulala.nvim) |
| `util.spectre` | Project-wide find & replace (like WebStorm's "Replace in Path") |
| `git.fugitive` | Merge conflict resolution, blame, full git history |
| `util.inc-rename` | Live-preview symbol rename (improves `<leader>cr`) |

---

## Step 2 — Prettier & ESLint Config (`lua/plugins/formatting.lua`)

LazyVim's base install includes `conform.nvim` (formatting) and `nvim-lint` (linting). The `formatting.prettier` and `linting.eslint` extras wire them up, but you need a file to control which filetypes use Prettier and how ESLint runs.

```lua
-- lua/plugins/formatting.lua
return {
  -- Prettier: configure filetypes + options
  {
    "stevearc/conform.nvim",
    opts = {
      formatters_by_ft = {
        javascript = { "prettier" },
        javascriptreact = { "prettier" },
        typescript = { "prettier" },
        typescriptreact = { "prettier" },
        vue = { "prettier" },
        css = { "prettier" },
        scss = { "prettier" },
        less = { "prettier" },
        html = { "prettier" },
        json = { "prettier" },
        jsonc = { "prettier" },
        yaml = { "prettier" },
        markdown = { "prettier" },
      },
    },
  },
  -- ESLint: ensure Mason installs it and lint on save
  {
    "mfussenegger/nvim-lint",
    opts = {
      linters_by_ft = {
        javascript = { "eslint_d" },
        javascriptreact = { "eslint_d" },
        typescript = { "eslint_d" },
        typescriptreact = { "eslint_d" },
        vue = { "eslint_d" },
      },
    },
  },
  -- Mason: ensure prettier and eslint_d are installed
  {
    "williamboman/mason.nvim",
    opts = function(_, opts)
      opts.ensure_installed = opts.ensure_installed or {}
      vim.list_extend(opts.ensure_installed, {
        "prettier",
        "eslint_d",
      })
    end,
  },
}
```

**Notes:**
- `eslint_d` is a long-running daemon that makes ESLint nearly instant (vs. cold-starting `eslint` every save). LazyVim's `linting.eslint` extra uses `eslint` by default; this config switches to `eslint_d`.
- Prettier respects your project's `.prettierrc` / `prettier.config.js` automatically — no extra Neovim config needed.
- ESLint respects your project's `eslint.config.js` / `.eslintrc` automatically.
- The `lang.typescript` extra also installs the `eslint` LSP server (real-time inline errors as you type, separate from nvim-lint which runs on save). Both can coexist.

---

## Step 3 — JS/TS DAP Adapter (`lua/plugins/dap-js.lua`)

The `dap.core` extra installs nvim-dap but doesn't include the JS/TS debug adapter. Create this file:

```lua
-- lua/plugins/dap-js.lua
return {
  {
    "mxsdev/nvim-dap-vscode-js",
    dependencies = { "mfussenegger/nvim-dap" },
    opts = {
      debugger_path = vim.fn.stdpath("data") .. "/lazy/vscode-js-debug",
      adapters = { "pwa-node", "pwa-chrome", "pwa-msedge", "node-terminal", "pwa-extensionHost" },
    },
  },
  {
    "microsoft/vscode-js-debug",
    build = "npm install --legacy-peer-deps && npx gulp vsDebugServerBundle && mv dist out",
    version = "1.*",
  },
  {
    "mfussenegger/nvim-dap",
    opts = function()
      local dap = require("dap")
      for _, language in ipairs({ "typescript", "javascript", "typescriptreact", "javascriptreact" }) do
        dap.configurations[language] = {
          {
            type = "pwa-node",
            request = "launch",
            name = "Launch file",
            program = "${file}",
            cwd = "${workspaceFolder}",
          },
          {
            type = "pwa-node",
            request = "attach",
            name = "Attach",
            processId = require("dap.utils").pick_process,
            cwd = "${workspaceFolder}",
          },
          {
            type = "pwa-chrome",
            request = "launch",
            name = "Launch Chrome",
            url = "http://localhost:3000",
            webRoot = "${workspaceFolder}",
          },
        }
      end
    end,
  },
}
```

---

## Step 4 — Neotest Adapters (`lua/plugins/test.lua`)

`test.core` adds neotest but no language adapters. Add Jest and Vitest support:

```lua
-- lua/plugins/test.lua
return {
  {
    "nvim-neotest/neotest",
    dependencies = {
      "marilari88/neotest-vitest",
      "haydenmeade/neotest-jest",
    },
    opts = function(_, opts)
      opts.adapters = opts.adapters or {}
      vim.list_extend(opts.adapters, {
        require("neotest-vitest"),
        require("neotest-jest")({
          jestCommand = "npx jest",
          jestConfigFile = "jest.config.ts",
          env = { CI = "true" },
          cwd = function()
            return vim.fn.getcwd()
          end,
        }),
      })
    end,
  },
}
```

---

## Step 5 — Database Tools (`lua/plugins/database.lua`)

vim-dadbod is not a LazyVim extra — configure it manually:

```lua
-- lua/plugins/database.lua
return {
  {
    "tpope/vim-dadbod",
    cmd = { "DB", "DBUI", "DBUIToggle", "DBUIAddConnection" },
  },
  {
    "kristijanhusak/vim-dadbod-ui",
    dependencies = { "tpope/vim-dadbod" },
    cmd = { "DBUI", "DBUIToggle", "DBUIAddConnection", "DBUIFindBuffer" },
    keys = {
      { "<leader>Du", "<cmd>DBUIToggle<cr>", desc = "Toggle DB UI" },
      { "<leader>Da", "<cmd>DBUIAddConnection<cr>", desc = "Add DB connection" },
    },
    init = function()
      vim.g.db_ui_use_nerd_fonts = 1
    end,
  },
  {
    "kristijanhusak/vim-dadbod-completion",
    dependencies = { "tpope/vim-dadbod" },
    ft = { "sql", "mysql", "plsql" },
  },
}
```

---

## Step 6 — Options (`lua/config/options.lua`)

Tweaks that make Neovim behave more like WebStorm:

```lua
-- lua/config/options.lua
local opt = vim.opt

-- Better search experience
opt.ignorecase = true
opt.smartcase = true

-- Persistent undo (like WebStorm's local history)
opt.undofile = true
opt.undolevels = 10000

-- Show whitespace characters (like WebStorm's "Show Whitespaces")
opt.list = true
opt.listchars = { tab = "→ ", trail = "·", nbsp = "␣" }

```

---

## Key Mappings Reference (LazyVim defaults you'll use most)

These already work out of the box — no config needed:

| Action | Key | WebStorm equivalent |
|---|---|---|
| File explorer | `<leader>e` | Project panel |
| Find files | `<leader><space>` | Double Shift (Search Everywhere) |
| Live grep (search in project) | `<leader>/` | Find in Path |
| Find & replace in project | `<leader>sr` | Replace in Path (via spectre) |
| Go to definition | `gd` | Ctrl+B / F12 |
| Find references | `gr` | Alt+F7 |
| Rename symbol | `<leader>cr` | Shift+F6 |
| Code action | `<leader>ca` | Alt+Enter |
| Format file | `<leader>cf` | Ctrl+Alt+L |
| Toggle outline | `<leader>cs` | Alt+7 (Structure) |
| Next diagnostic | `]d` | F2 |
| Git diff | `<leader>gd` | Ctrl+D |
| Open lazygit | `<leader>gg` | Ctrl+K (Git popup) |
| Run nearest test | `<leader>tr` | Ctrl+Shift+F10 |
| Debug: toggle breakpoint | `<leader>db` | Ctrl+F8 |
| Debug: continue | `<leader>dc` | F9 |
| Debug: step over | `<leader>dO` | F8 |
| Database UI | `<leader>Du` | (new) |

---

## Verification

After launching Neovim:
1. Run `:Lazy` — confirm all plugins install without errors
2. Run `:Mason` — verify LSP servers appear: `vtsls`, `volar`, `html`, `cssls`, `eslint`
3. Open a `.ts` file → hover (`K`) should show type info, `gd` should navigate
4. Open a `.vue` file → syntax highlights, completions work
5. Run `<leader>tr` in a project with Vitest/Jest tests
6. Run `<leader>db` to set a breakpoint, `<leader>dc` to start debug session
7. Run `<leader>Du` to open the database UI
8. Open a `.http` file to test the REST client

---

## Critical Files

- `lazyvim.json` — extras list (Step 1)
- `lua/plugins/formatting.lua` — Prettier + ESLint config (Step 2, new file)
- `lua/plugins/dap-js.lua` — JS/TS debugger (Step 3, new file)
- `lua/plugins/test.lua` — neotest adapters (Step 4, new file)
- `lua/plugins/database.lua` — dadbod (Step 5, new file)
- `lua/config/options.lua` — editor options (Step 6)
