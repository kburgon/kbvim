# CLAUDE.md

This file provides guidance to Claude Code (claude.ai/code) when working with code in this repository.

## Overview

kbvim is a personal Neovim configuration (targets Neovim 12.x) loaded via `NVIM_APPNAME=kbvim`, so it lives in `~/.config/kbvim` alongside any default `nvim` config. Plugins are managed by lazy.nvim. There is no build, lint, or test suite.

## Running / Checking

- Launch with this config: `./debug.sh` (equivalent to `NVIM_APPNAME=kbvim nvim`).
- Headless load check (surfaces Lua errors at startup): `NVIM_APPNAME=kbvim nvim --headless +qa`
- Install/update plugins headlessly: `NVIM_APPNAME=kbvim nvim --headless "+Lazy! sync" +qa`
- Treesitter parsers are installed manually per language with `:TSInstall <lang>`.
- `lazy-lock.json` is gitignored, so plugin versions are not pinned in the repo.

## Architecture

- `init.lua` loads `var_settings` first (it sets `mapleader`, which must happen before any mappings), then `keymaps`, then bootstraps lazy.nvim.
- **Plugin auto-discovery:** `init.lua` iterates over files directly in `lua/plugins/` and `require`s each one; every module's return value is passed as one lazy.nvim plugin spec. Adding a plugin = adding a new `lua/plugins/<name>.lua` that returns a spec (a bare repo string like `return 'hrsh7th/cmp-path'`, or a table `M` with `M.config()`). Subdirectories (e.g. `lua/plugins/base/`) are not scanned, so `plugin_base.lua` is unused scaffolding.
- **Naming:** plugin files are named after the repo with `.` replaced by `_` (e.g. `telescope_nvim.lua`, `oil_nvim.lua`).
- **LSP:** configured in `lua/plugins/mason_nvim.lua` using the native `vim.lsp.enable` / `vim.lsp.config` APIs (not lspconfig's `setup()`). Mason uses an extra registry (`Crashdummyy/mason-registry`) to provide Roslyn for C# via `roslyn.nvim`.
- **Completion:** `lua/plugins/nvim-cmp.lua` sets up nvim-cmp sources (each `cmp-*` source is its own one-line plugin file) and also defines the buffer-local LSP keymaps in an `LspAttach` autocmd.
- **Keymaps are spread across files:** global ones in `lua/keymaps.lua`, plugin-specific ones inside each plugin's `M.config()` (notably `telescope_nvim.lua` and `roo_nvim.lua`), and LSP ones in the `LspAttach` autocmd. Check all three before adding a mapping to avoid collisions (e.g. `gr`/`gi`/`gd` are bound both by Telescope and by `LspAttach`).
- Window navigation uses a Colemak-style `<leader>` + `u/e/n/i` (up/down/left/right) layout.
- `init.lua` also starts an RPC server at `/tmp/nvim-tmux-$USER/<tmux pane id>.sock` when run inside tmux, so external tools (`~/.claude/bin/nvim-attach`) can find the instance.
- `lua/git_actions_config.lua` holds custom git helpers invoked from keymaps (uses vim-fugitive's `:G`).
