# LSP: native vim.lsp + snacks pickers for navigation, trouble for diagnostics.
# Signature help is rendered by noice (see utils.nix) — no second popup plugin.
{ pkgs, ... }: {
  programs.nvf.settings.vim = {
    diagnostics = {
      enable = true;
      config = {
        signs = {
          text = {
            # Intentionally blank — rely on sign highlight color only, not text
            "vim.diagnostic.severity.Error" = " ";
            "vim.diagnostic.severity.Warn" = " ";
            "vim.diagnostic.severity.Hint" = " ";
            "vim.diagnostic.severity.Info" = " ";
          };
        };
        underline = true;
        update_in_insert = false; # avoid LSP slowdown in large files during typing
        virtual_text = true;
      };
      nvim-lint.enable = true;
    };

    syntaxHighlighting = true;

    treesitter = {
      enable = true;
      autotagHtml = true;
      context.enable = true;
      highlight.enable = true;
      grammars = with pkgs.vimPlugins.nvim-treesitter.builtGrammars; [
        latex
        scss
        vue
      ];
    };

    lsp = {
      enable = true;
      formatOnSave = true;
      inlayHints.enable = true;
      lspconfig.enable = true;
      trouble.enable = true; # <leader>lwd / <leader>ld / <leader>lr / <leader>xq… (module defaults)

      servers.nil.settings.nil.nix.autoArchive = true;
      servers.gopls = {
        single_file_support = false; # gopls requires a go.mod — disables LSP for standalone .go files
        settings = {
          gopls = {
            analyses = {
              unusedparams = true;
              shadow = false;
              unusedwrite = true;
              unusedvariable = true;
              ST1000 = false;
            };
            staticcheck = true;
            gofumpt = true;
            codelenses = {
              generate = true;
              regenerate_cgo = true;
              run_govulncheck = false;
              test = true;
              tidy = true;
              upgrade_dependency = true;
              vendor = true;
            };
            usePlaceholders = true;
            completeFunctionCalls = true;
            semanticTokens = true;
            directoryFilters = [
              "-**/vendor"
              "-**/node_modules"
            ];
          };
        };
      };

      # Embedded language LSPs (SQL in Go strings, JS in HTML, …)
      otter-nvim = {
        enable = true;
        setupOpts = {
          buffers.set_filetype = true;
          lsp.diagnostic_update_event = [
            "BufWritePost"
            "InsertLeave"
          ];
        };
      };

      presets.tailwindcss-language-server.enable = true;
    };

    formatter.conform-nvim.enable = true;
  };
}
