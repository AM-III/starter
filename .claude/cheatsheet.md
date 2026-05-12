# Neovim Cheatsheet

`<leader>` is **Space**. `C` = Ctrl, `S` = Shift, `A` = Alt.

---

## Navigation

| Key | Action |
|---|---|
| `<leader><space>` | Find files (fuzzy) |
| `<leader>/` | Live grep (search in project) |
| `<leader>e` | Toggle file explorer (neo-tree) |
| `<leader>E` | File explorer at current file |
| `<leader>ff` | Find files |
| `<leader>fr` | Recent files |
| `<leader>fb` | Buffers |
| `<leader>,` | Switch buffer |
| `H` / `L` | Previous / next buffer |
| `<C-h/j/k/l>` | Move between splits |

---

## Code Intelligence (LSP)

| Key | Action |
|---|---|
| `gd` | Go to definition |
| `gr` | Find all references |
| `gD` | Go to declaration |
| `gI` | Go to implementation |
| `gy` | Go to type definition |
| `K` | Hover documentation |
| `gK` | Signature help |
| `<leader>ca` | Code action |
| `<leader>cr` | Rename symbol (live preview) |
| `<leader>cf` | Format file |
| `<leader>cd` | Line diagnostics popup |
| `]d` / `[d` | Next / prev diagnostic |
| `]e` / `[e` | Next / prev error |
| `]w` / `[w` | Next / prev warning |

---

## Search & Replace

| Key | Action |
|---|---|
| `<leader>sr` | Open Spectre (project-wide find & replace) |
| `<leader>/` | Live grep in project |
| `<leader>sg` | Grep string under cursor |
| `<leader>sw` | Search word under cursor |
| `*` | Search word under cursor (buffer) |

---

## File Explorer (neo-tree)

| Key | Action |
|---|---|
| `<leader>e` | Toggle explorer |
| `a` | New file / directory |
| `d` | Delete |
| `r` | Rename |
| `y` | Copy |
| `x` | Cut |
| `p` | Paste |
| `?` | Show help |

---

## Git

| Key | Action |
|---|---|
| `<leader>gg` | Open Lazygit |
| `<leader>gd` | Diff file |
| `<leader>gb` | Git blame line |
| `<leader>gB` | Browse on GitHub |
| `<leader>gs` | Git status |
| `<leader>gc` | Git commits |
| `]h` / `[h` | Next / prev hunk |
| `<leader>ghs` | Stage hunk |
| `<leader>ghr` | Reset hunk |
| `<leader>ghp` | Preview hunk |
| `:Git` | Fugitive command window |
| `:Gdiffsplit` | Side-by-side diff |

---

## Debugging (DAP)

| Key | Action |
|---|---|
| `<leader>db` | Toggle breakpoint |
| `<leader>dB` | Set conditional breakpoint |
| `<leader>dc` | Continue / start |
| `<leader>dC` | Run to cursor |
| `<leader>ds` | Step into |
| `<leader>dS` | Step out |
| `<leader>dO` | Step over |
| `<leader>du` | Toggle DAP UI |
| `<leader>de` | Evaluate expression |
| `<leader>da` | Run with args |
| `<leader>dt` | Terminate |

---

## Testing (neotest)

| Key | Action |
|---|---|
| `<leader>tt` | Run nearest test |
| `<leader>tT` | Run all tests in file |
| `<leader>tr` | Run last test |
| `<leader>ts` | Toggle test summary panel |
| `<leader>to` | Show test output |
| `<leader>tO` | Toggle output panel |
| `<leader>tS` | Stop test run |

---

## Outline / Structure

| Key | Action |
|---|---|
| `<leader>cs` | Toggle symbol outline (Aerial) |
| `{` / `}` | Jump prev / next symbol in outline |

---

## Database (dadbod)

| Key | Action |
|---|---|
| `<leader>Du` | Toggle DB UI |
| `<leader>Da` | Add DB connection |

Inside the DB UI, connections are saved to `~/.local/share/db_ui/`.

---

## Formatting & Linting

**Prettier** formats via `conform.nvim`. Respects `.prettierrc` / `prettier.config.js` in the project.

| Key | Action |
|---|---|
| `<leader>cf` | Format file with Prettier |
| `<leader>cF` | Format selected range (visual mode) |

**ESLint** runs on demand via `eslint_d` — does not run automatically. Results appear as inline diagnostics.

| Key | Action |
|---|---|
| `<leader>cl` | Run ESLint on current file |
| `]d` / `[d` | Next / prev diagnostic |
| `<leader>cd` | Show diagnostic message for current line |
| `<leader>ca` | Code actions (ESLint auto-fixes appear here) |
| `<leader>xx` | Trouble panel — full project error list |

Diagnose: `:ConformInfo` (Prettier), `:lua require("lint").linters_by_ft` (ESLint)

**Config file detection** — both tools search upward from the current file automatically:
- Prettier: `.prettierrc`, `.prettierrc.json`, `prettier.config.js`, or `"prettier"` in `package.json`
- ESLint: `eslint.config.js`, `.eslintrc.js`, `.eslintrc.json`, or `"eslintConfig"` in `package.json`

If ESLint seems stale after switching projects, restart the daemon: `! eslint_d restart`

---

## HTTP Client (rest.nvim)

Open any `.http` file and use:

| Key | Action |
|---|---|
| `<leader>rr` | Run request under cursor |
| `<leader>rl` | Re-run last request |

Example `.http` file:
```
GET https://api.example.com/users/1

###

POST https://api.example.com/users
Content-Type: application/json

{
  "name": "Alice"
}
```

---

## Windows & Tabs

| Key | Action |
|---|---|
| `<leader>-` | Split horizontal |
| `<leader>\|` | Split vertical |
| `<leader>wd` | Close split |
| `<leader>wm` | Maximize / restore split |
| `<C-w>=` | Equalize splits |
| `<leader><tab>l` | Last tab |
| `<leader><tab>n` | New tab |
| `<leader><tab>d` | Close tab |

---

## Editing

| Key | Action |
|---|---|
| `gcc` | Toggle line comment |
| `gc` + motion | Toggle comment |
| `<A-j>` / `<A-k>` | Move line down / up |
| `<leader>ur` | Redraw / clear search highlight |
| `u` / `<C-r>` | Undo / redo |
| `<C-s>` | Save file |

---

## Misc

| Key | Action |
|---|---|
| `<leader>qq` | Quit all |
| `<leader>xl` | Location list |
| `<leader>xq` | Quickfix list |
| `<leader>un` | Dismiss notifications |
| `:Lazy` | Plugin manager |
| `:Mason` | LSP / tool installer |
| `:LazyExtras` | Browse / enable LazyVim extras |
| `:checkhealth` | Diagnose config issues |
