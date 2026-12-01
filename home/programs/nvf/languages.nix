{ lib, ... }: {
  programs.nvf.settings.vim = {
    languages = {
      enableDAP = true;
      enableExtraDiagnostics = true;
      enableFormat = true;
      enableTreesitter = true;

      rust.enable = true;
      zig.enable = true;
      go = {
        enable = true;
        extraDiagnostics.enable = false;
      };
      clang.enable = true;
      python.enable = true;
      markdown = {
        enable = true;
        format.enable = false;
        extensions.markview-nvim.enable = true;
        extraDiagnostics.enable = true;
      };
      typescript = {
        enable = true;
        extensions.ts-error-translator.enable = true;
      };
      css.enable = true;
      svelte.enable = true;
      html.enable = true;
      bash.enable = true;
      nix.enable = true;
      lua.enable = true;
      typst.enable = true;
    };

    # Upstream bug (nvf go.nix): the nvim-dap-go lazy spec uses
    # setupModule = "nvim-dap", which generates `require("nvim-dap").setup(...)`
    # — that module doesn't exist (the plugin's module is `dap`, and nvim-dap-go
    # itself is set up via `require("dap-go").setup(...)`). This made every
    # startup fail the plugin's 'after' hook with "module 'nvim-dap' not found".
    # Drop this override once nvf fixes the module.
    lazy.plugins.nvim-dap-go.setupModule = lib.mkForce "dap-go";
  };
}
