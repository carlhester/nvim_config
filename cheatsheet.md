# Neovim Custom Keymaps Cheatsheet

## Buffer Navigation
- `Space Space` - Toggle to alternate buffer
- `Space bn` - Next buffer
- `Space bp` - Previous buffer
- `Space bd` - Delete buffer

## Jump List Navigation
- `Space i` - Jump backward (inward) in jump list
- `Space o` - Jump forward (outward) in jump list

## Window/Pane Navigation
- `Space h` - Move to left pane
- `Space j` - Move to below pane
- `Space k` - Move to above pane
- `Space l` - Move to right pane

## Window/Tab Management
- `Ctrl-w T` - Move current pane to new tab
- `:tab split` - Copy current buffer to new tab
- `gt` - Next tab
- `gT` - Previous tab
- `{count}gt` - Go to tab number {count}

## Build & Test
- `Space b` - Save, test, and auto-commit if passing
- `Space t` - Save and run tests
- `Space m` - Save, build and run ./app
- `Space c` - Clean build artifacts

## LSP (when attached)
- `gD` - Go to declaration
- `gd` - Go to definition
- `K` - Hover documentation
- `gi` - Go to implementation
- `Ctrl-k` - Signature help
- `Space e` - Open diagnostic float
- `Space rn` or `F2` - Rename symbol
- `Space ca` - Code action
- `gr` - Go to references
- `Space f` - Format file

## Diagnostics & Quickfix
- `Space d` - Show diagnostics in quickfix
- `Space q` - Toggle quickfix window
- `[q` - Previous quickfix item
- `]q` - Next quickfix item

## Terminal
- `Esc` - Exit terminal mode (in terminal)

## This Cheatsheet
- `Space ?` - Open this cheatsheet
