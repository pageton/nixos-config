# mini.nvim modules. mini.clue is the sole key-hint popup (which-key is
# intentionally not enabled to avoid two competing hint windows).
{
  programs.nvf.settings.vim.mini = {
    ai.enable = true; # extended text objects (a/i around/inside)
    starter.enable = true;
    icons.enable = true;
    indentscope.enable = true;
    notify.enable = true;
    pairs.enable = true;
    diff.enable = true;
    git.enable = true;
    surround.enable = true;
    clue.enable = true;
  };

  programs.nvf.settings.vim.luaConfigRC.mini-clue = ''
    local miniclue = require("mini.clue")
    miniclue.setup({
      triggers = {
        { mode = "n", keys = "<Leader>" },
        { mode = "x", keys = "<Leader>" },
        { mode = "n", keys = "g" },
        { mode = "x", keys = "g" },
        { mode = "n", keys = "'" },
        { mode = "n", keys = "`" },
        { mode = "n", keys = [["]] },
        { mode = "i", keys = "<C-r>" },
        { mode = "c", keys = "<C-r>" },
        { mode = "n", keys = "<C-w>" },
        { mode = "n", keys = "z" },
      },
      clues = {
        miniclue.gen_clues.g(),
        miniclue.gen_clues.marks(),
        miniclue.gen_clues.registers(),
        miniclue.gen_clues.windows({ submode_resize = true }),
        miniclue.gen_clues.z(),
        { mode = "n", keys = "<Leader>f", desc = "+find" },
        { mode = "n", keys = "<Leader>s", desc = "+search" },
        { mode = "n", keys = "<Leader>g", desc = "+git" },
        { mode = "n", keys = "<Leader>t", desc = "+terminal" },
        { mode = "n", keys = "<Leader>u", desc = "+ui" },
        { mode = "n", keys = "<Leader>l", desc = "+lsp" },
        { mode = "n", keys = "<Leader>x", desc = "+trouble" },
        { mode = "n", keys = "<Leader>e", desc = "yazi" },
      },
      window = { delay = 300 },
    })
  '';
}
