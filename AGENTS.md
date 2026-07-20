# Agent Notes

## Project Overview

Personal Neovim configuration packaged as a Nix flake using [nix-wrapper-modules](https://github.com/BirdeeHub/nix-wrapper-modules). Plugins are managed by Nix and lazy-loaded via [lz.n](https://github.com/nvim-neorocks/lz.n), configured in Lua.

## Repository Structure

| Path | Purpose |
|------|---------|
| `flake.nix` / `module.nix` | Nix flake outputs and module definition; plugin specs, runtime packages, and wrapper config live here |
| `init.lua` | Entry point: enables bytecode cache, sets up `_G.nixInfo` fallback, requires core modules, loads plugins via `lz.n` |
| `lua/options.lua` | Vim options, diagnostics config |
| `lua/keymaps.lua` | Global keymaps (leader = space) |
| `lua/autocmds.lua` | Autocommand groups (yank highlight, spell/wrap for text files, readonly outside cwd) |
| `lua/lsp.lua` | Native `vim.lsp.config` definitions and `vim.lsp.enable` calls (no lspconfig) |
| `lua/plugins/*.lua` | Per-plugin `lz.n` spec tables: each returns `{ "plugin.name", ...keys/events/after }` |

## Key Conventions

- **Plugin manager**: Nix builds plugins; `lz.n` handles lazy-loading. Do not add plugins to `init.lua` or a package manager block.
- **Plugin spec format**: Return a table with the plugin name string, plus `keys`, `event`, `after`, `priority`, etc. See existing files in `lua/plugins/`.
- **LSP**: Use `vim.lsp.config("server", { ... })` and `vim.lsp.enable({ ... })`. Do not use `nvim-lspconfig`.
- **Formatting**: StyLua (`stylua.toml`: 2-space indent). Run `stylua .` before committing.
- **Linting**: `luacheck` with globals `vim` and `Snacks` declared in `.luacheckrc`.
- **VCS**: This repo uses **Jujutsu** (`.jj/`). Do not run raw `git` mutations; use `jj` instead.
- **Dev shell**: `direnv` + `shell.nix` provides `lua-language-server`, `luacheck`, `stylua`.

## Nix Integration

- `module.nix` defines `config.specs.*` blocks (e.g. `lzn`, `general`) that list plugins and runtime packages.
- `_G.nixInfo` is injected at runtime to read Nix-provided values; when running outside Nix it falls back to defaults.
- If adding a new plugin, add it to the appropriate `specs` block in `module.nix` and create its Lua spec in `lua/plugins/<name>.lua`.
