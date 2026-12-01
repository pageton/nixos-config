# Zellij Terminal Multiplexer

5 files. Zellij config, layouts, plugins, and the zellij-tui session manager.

## Files

| File          | Purpose                                          |
| ------------- | ------------------------------------------------ |
| `default.nix` | Import hub                                       |
| `config.nix`  | Zellij settings + keybinds                       |
| `layouts.nix` | Layout definitions (default, dev, herdr, monitoring) |
| `plugins.nix` | WASM plugin definitions and xdg.configFile entries |
| `tui.nix`     | zellij-tui session manager (package + config.toml) |

## Conventions

- Config is written via `xdg.configFile` (HM `programs.zellij` for settings,
  plain `xdg.configFile` for layouts/plugins/zellij-tui)
- Colors come from `constants.color` (zjstatus theme)
- Spawned by Mod+Return via `home/niri/bindings.nix`

## Dependencies

- Imported by: `home/programs/terminal/default.nix`
- Receives: `constants`, `pkgs` via specialArgs; `tui.nix` also uses
  `inputs`, `system` (zellij-tui flake package)
