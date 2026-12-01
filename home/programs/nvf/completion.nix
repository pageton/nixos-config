# Completion via blink.cmp (successor of nvim-cmp) with LuaSnip snippets.
{
  programs.nvf.settings.vim = {
    # LuaSnip + friendly-snippets: loads VSCode-style snippets; blink picks them
    # up through its "luasnip" snippet preset automatically.
    snippets.luasnip.enable = true;

    autocomplete.blink-cmp = {
      enable = true;

      # C-b/C-f scroll docs, Tab/S-Tab cycle, C-Space trigger, CR confirm.
      # Everything else (C-e close) stays at module defaults.
      mappings = {
        scrollDocsUp = "<C-b>";
        scrollDocsDown = "<C-f>";
      };

      setupOpts = {
        cmdline.sources = [ "cmdline" "path" ];

        completion = {
          documentation = {
            auto_show = true;
            auto_show_delay_ms = 150;
          };
          ghost_text.enabled = true;
        };
      };
    };
  };
}
