# General keymaps (original scheme). Plugin-specific mappings live with their
# plugin modules (snacks.nix, utils.nix, lsp.nix).
{
  programs.nvf.settings.vim = {
    globals.mapleader = " ";

    keymaps = [
      # General Mappings
      {
        key = "jk";
        mode = "i";
        silent = true;
        action = "<ESC>";
        desc = "Switch to Normal mode";
      }
      {
        key = "<C-s>";
        mode = [
          "n"
          "i"
        ];
        action = "<cmd>write<cr>";
        silent = true;
        desc = "Write current file";
      }
      {
        key = "<leader>w";
        mode = "n";
        action = "<cmd>write<cr>";
        silent = true;
        desc = "Write current file";
      }
      {
        key = "<leader>q";
        mode = "n";
        action = "<cmd>quit<cr>";
        silent = true;
        desc = "Quit";
      }
      {
        key = "<leader>nh";
        mode = "n";
        action = "<cmd>nohlsearch<cr>";
        silent = true;
        desc = "Clear search highlight";
      }
      {
        key = "s";
        mode = "n";
        silent = true;
        action = "<cmd>lua require('flash').jump()<cr>";
        desc = "Flash";
      }
      {
        key = "K";
        mode = "n";
        silent = true;
        action = "<cmd>lua vim.lsp.buf.hover()<cr>";
        desc = "LSP Hover";
      }
      {
        key = "<C-]>";
        mode = "n";
        silent = true;
        action = "<cmd>bnext<cr>";
        desc = "Next Buffer";
      }
      {
        key = "<leader>x";
        mode = "n";
        silent = true;
        action = "<cmd>bdelete<cr>";
        desc = "Delete Buffer";
      }
      {
        key = "<C-w>";
        mode = "n";
        silent = true;
        action = "<cmd>bdelete<cr>";
        desc = "Delete Buffer";
      }

      {
        key = "<C-[>";
        mode = "n";
        silent = true;
        action = "<cmd>bprev<cr>";
        desc = "Prev Buffer";
      }

      # Tmux navigator
      {
        key = "<C-h>";
        mode = "n";
        silent = true;
        action = "<cmd>TmuxNavigateLeft<cr>";
      }
      {
        key = "<C-j>";
        mode = "n";
        silent = true;
        action = "<cmd>TmuxNavigateDown<cr>";
      }
      {
        key = "<C-k>";
        mode = "n";
        silent = true;
        action = "<cmd>TmuxNavigateUp<cr>";
      }
      {
        key = "<C-l>";
        mode = "n";
        silent = true;
        action = "<cmd>TmuxNavigateRight<cr>";
      }
      {
        key = "<leader>e";
        mode = "n";
        action = "<cmd>lua vim.diagnostic.open_float()<cr>";
        silent = true;
        desc = "Show diagnostics";
      }

      {
        key = "<C-h>";
        mode = "i";
        silent = true;
        action = "<Left>";
        noremap = true;
      }
      {
        key = "<C-j>";
        mode = "i";
        silent = true;
        action = "<Down>";
        noremap = true;
      }
      {
        key = "<C-k>";
        mode = "i";
        silent = true;
        action = "<Up>";
        noremap = true;
      }
      {
        key = "<C-l>";
        mode = "i";
        silent = true;
        action = "<Right>";
        noremap = true;
      }

      # Disable Arrow Keys in Normal Mode
      {
        key = "<Up>";
        mode = [
          "n"
          "i"
          "v"
        ];
        silent = true;
        action = "<Nop>";
        desc = "Disable Up Arrow";
      }
      {
        key = "<Down>";
        mode = [
          "n"
          "i"
          "v"
        ];
        silent = true;
        action = "<Nop>";
        desc = "Disable Down Arrow";
      }
      {
        key = "<Left>";
        mode = [
          "n"
          "i"
          "v"
        ];
        silent = true;
        action = "<Nop>";
        desc = "Disable Left Arrow";
      }
      {
        key = "<Right>";
        mode = [
          "n"
          "i"
          "v"
        ];
        silent = true;
        action = "<Nop>";
        desc = "Disable Right Arrow";
      }

      # UI
      {
        key = "<leader>uw";
        mode = "n";
        silent = true;
        action = "<cmd>set wrap!<cr>";
        desc = "Toggle word wrapping";
      }
      {
        key = "<leader>ul";
        mode = "n";
        silent = true;
        action = "<cmd>set linebreak!<cr>";
        desc = "Toggle linebreak";
      }
      {
        key = "<leader>us";
        mode = "n";
        silent = true;
        action = "<cmd>set spell!<cr>";
        desc = "Toggle spellcheck";
      }
      {
        key = "<leader>uc";
        mode = "n";
        silent = true;
        action = "<cmd>set cursorline!<cr>";
        desc = "Toggle cursorline";
      }
      {
        key = "<leader>un";
        mode = "n";
        silent = true;
        action = "<cmd>set number!<cr>";
        desc = "Toggle line numbers";
      }
      {
        key = "<leader>ur";
        mode = "n";
        silent = true;
        action = "<cmd>set relativenumber!<cr>";
        desc = "Toggle relative line numbers";
      }
      {
        key = "<leader>ut";
        mode = "n";
        silent = true;
        action = "<cmd>set showtabline=2<cr>";
        desc = "Show tabline";
      }
      {
        key = "<leader>uT";
        mode = "n";
        silent = true;
        action = "<cmd>set showtabline=0<cr>";
        desc = "Hide tabline";
      }

      # Windows
      {
        key = "<leader>ws";
        mode = "n";
        silent = true;
        action = "<cmd>split<cr>";
        desc = "Split";
      }
      {
        key = "<leader>wv";
        mode = "n";
        silent = true;
        action = "<cmd>vsplit<cr>";
        desc = "VSplit";
      }
      {
        key = "<leader>wd";
        mode = "n";
        silent = true;
        action = "<cmd>close<cr>";
        desc = "Close";
      }

      # LSP actions (additive — these had no mapping in the original scheme)
      {
        key = "<leader>ca";
        mode = "n";
        silent = true;
        action = "<cmd>lua vim.lsp.buf.code_action()<cr>";
        desc = "Code action";
      }
      {
        key = "<leader>cr";
        mode = "n";
        silent = true;
        action = "<cmd>lua vim.lsp.buf.rename()<cr>";
        desc = "Rename symbol";
      }
      {
        key = "<leader>cf";
        mode = "n";
        silent = true;
        action = ''
          <cmd>lua require("conform").format({ async = true, lsp_format = "fallback" })<cr>'';
        desc = "Format buffer";
      }
      {
        key = "<leader>cd";
        mode = "n";
        silent = true;
        action = "<cmd>lua vim.diagnostic.open_float()<cr>";
        desc = "Line diagnostics";
      }
      {
        key = "]d";
        mode = "n";
        silent = true;
        action = "<cmd>lua vim.diagnostic.jump({ count = 1, float = true })<cr>";
        desc = "Next diagnostic";
      }
      {
        key = "[d";
        mode = "n";
        silent = true;
        action = "<cmd>lua vim.diagnostic.jump({ count = -1, float = true })<cr>";
        desc = "Previous diagnostic";
      }

      {
        key = "<leader>rs";
        mode = "n";
        lua = true;
        action = ''
          function()
            local buf_clients = vim.lsp.get_clients({ bufnr = 0 })
            for _, client in ipairs(buf_clients) do
              client:stop()
            end
            vim.defer_fn(function()
              vim.cmd("edit!")
            end, 200)
          end
        '';
        silent = true;
        desc = "Restart LSP";
      }
    ];
  };
}
