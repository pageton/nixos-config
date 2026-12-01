# zellij-tui — TUI session manager for Zellij (github:pageton/zellij-tui).
# Lists/creates/attaches/kills sessions and exec's straight into
# `zellij attach` on selection. Spawned by Mod+Return via
# home/niri/bindings.nix (alacritty --command zellij-tui).
#
# Upstream ships a Home Manager module (nix/home-manager.nix), but its
# homeManagerModules output cannot evaluate: the flake curries the module
# with `import ./nix/home-manager.nix self` while the module head takes
# `self` alongside config/lib/pkgs in one attrset, so the import fails with
# "called without required argument". Until that is fixed upstream, vendor
# the module's two effects here: install the binary, write config.toml.
{
  inputs,
  pkgs,
  system,
  ...
}:

{
  home.packages = [ inputs.zellij-tui.packages.${system}.zellij-tui ];

  xdg.configFile."zellij-tui/config.toml".text = ''
    # Pin the same Zellij Home Manager installs instead of a runtime PATH
    # lookup (~/.nix-profile/bin/zellij would also resolve).
    zellij_path = "${pkgs.zellij}/bin/zellij"
    auto_attach = true
  '';
}
