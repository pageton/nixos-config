# Neovim Keybindings

`Leader` = `Space` | Arrow keys are disabled in all modes.
Key-hint popup: mini.clue (`g`, `z`, `<C-w>`, registers, leader groups).

---

### General

| Key | Mode | Description |
|-----|------|-------------|
| `jk` | i | Switch to Normal mode |
| `Ctrl-s` | n, i | Write current file |
| `Leader w` | n | Write current file |
| `Leader q` | n | Quit |
| `Leader nh` | n | Clear search highlight |
| `s` | n | Flash jump |
| `K` | n | LSP hover |
| `Leader rs` | n | Restart LSP |

### Navigation

| Key | Mode | Description |
|-----|------|-------------|
| `Ctrl-]` | n | Next buffer |
| `Ctrl-[` | n | Previous buffer |
| `Ctrl-h` | n | Tmux navigate left |
| `Ctrl-j` | n | Tmux navigate down |
| `Ctrl-k` | n | Tmux navigate up |
| `Ctrl-l` | n | Tmux navigate right |

### Insert Mode Navigation

| Key | Mode | Description |
|-----|------|-------------|
| `Ctrl-h` | i | Move cursor left |
| `Ctrl-j` | i | Move cursor down |
| `Ctrl-k` | i | Move cursor up |
| `Ctrl-l` | i | Move cursor right |

### Buffers

| Key | Mode | Description |
|-----|------|-------------|
| `Leader x` | n | Delete buffer |
| `Ctrl-w` | n | Delete buffer |
| `Leader ,` | n | Switch buffers (snacks picker) |
| `Leader bc` | n | Pick buffer |
| `Leader bn` | n | Next buffer (bufferline) |
| `Leader bp` | n | Previous buffer (bufferline) |
| `Leader bmn` | n | Move buffer next |
| `Leader bmp` | n | Move buffer previous |
| `Leader bsd` | n | Sort buffers by directory |
| `Leader bse` | n | Sort buffers by extension |
| `Leader bsi` | n | Sort buffers by ID |

### Windows

| Key | Mode | Description |
|-----|------|-------------|
| `Leader ws` | n | Horizontal split |
| `Leader wv` | n | Vertical split |
| `Leader wd` | n | Close window |

### Code / LSP

| Key | Mode | Description |
|-----|------|-------------|
| `gd` | n | Goto definition (snacks) |
| `gD` | n | Goto declaration |
| `gI` | n | Goto implementation |
| `gy` | n | Goto type definition |
| `gr` | n | References (snacks) |
| `Leader ca` | n | Code action |
| `Leader cr` | n | Rename symbol |
| `Leader cf` | n | Format buffer (conform → LSP fallback) |
| `Leader e` | n | Show diagnostics (float) |
| `Leader cd` | n | Line diagnostics (float) |
| `]d` / `[d` | n | Next / previous diagnostic |
| `Leader ss` | n | Document symbols |
| `Leader sS` | n | Workspace symbols |
| `Leader lwd` | n | Workspace diagnostics (trouble) |
| `Leader ld` | n | Document diagnostics (trouble) |
| `Leader lr` | n | LSP references (trouble) |
| `Leader xq` | n | Quickfix (trouble) |
| `Leader xl` | n | Location list (trouble) |
| `Leader xs` | n | Symbols (trouble) |
| `Leader D` | n | Buffer diagnostics (snacks picker) |

### Git

| Key | Mode | Description |
|-----|------|-------------|
| `Leader gl` | n | Lazygit (toggleterm) |
| `]c` / `[c` | n | Next / previous hunk |
| `Leader hs` | n | Stage hunk |
| `Leader hu` | n | Undo stage hunk |
| `Leader hr` | n | Reset hunk |
| `Leader hS` | n | Stage buffer |
| `Leader hR` | n | Reset buffer |
| `Leader hP` | n | Preview hunk |
| `Leader hb` | n | Blame line |
| `Leader hd` | n | Diff buffer |
| `Leader hD` | n | Diff project |
| `Leader tb` | n | Toggle blame |
| `Leader tD` | n | Toggle deleted lines |
| `Leader gb` | n | Branches (snacks picker) |
| `Leader gs` | n | Git status (snacks picker) |
| `Leader gf` | n | File history (snacks picker) |
| `Leader gL` | n | Log (snacks picker) |
| `Leader gS` | n | Git stash (snacks picker) |
| `Leader gd` | n | Git diff hunks (snacks picker) |

### Find (snacks pickers)

| Key | Mode | Description |
|-----|------|-------------|
| `Leader SPC` | n | Smart find files |
| `Leader ff` | n | Find files |
| `Leader fg` | n | Find git files |
| `Leader fr` | n | Recent files |
| `Leader fb` | n | Buffers |
| `Leader fc` | n | Config files |
| `Leader fp` | n | Projects |
| `Leader fe` | n | Emoji picker |
| `Leader fn` | n | Notification history |
| `bb` | n | File explorer (snacks) |
| `Leader e` | n | Yazi file manager |
| `-` | n | Oil (edit directory as buffer) |
| `Leader z` | n | Toggle Zen mode |

### Search (snacks pickers)

| Key | Mode | Description |
|-----|------|-------------|
| `Leader /` | n | Grep |
| `Leader sg` | n | Grep |
| `Leader sw` | n | Grep word / visual selection |
| `Leader sb` | n | Buffer lines |
| `Leader sB` | n | Grep open buffers |
| `Leader st` | n | Todo comments |
| `Leader sk` | n | Keymaps |
| `Leader sr` | n | Reset search highlight |
| `Leader :` | n | Command history |

### Todos

| Key | Mode | Description |
|-----|------|-------------|
| `Leader tdt` | n | Todos in trouble |
| `Leader tdq` | n | Todos in quickfix |

### UI Toggles

| Key | Mode | Description |
|-----|------|-------------|
| `Leader uw` | n | Toggle word wrap |
| `Leader ul` | n | Toggle linebreak |
| `Leader us` | n | Toggle spellcheck |
| `Leader uc` | n | Toggle cursorline |
| `Leader un` | n | Toggle line numbers |
| `Leader ur` | n | Toggle relative numbers |
| `Leader ut` | n | Show tabline |
| `Leader uT` | n | Hide tabline |

### Terminal

| Key | Mode | Description |
|-----|------|-------------|
| `Ctrl-t` | n | Toggle terminal |
| `Leader gl` | n | Lazygit |

### Completion (blink.cmp)

| Key | Mode | Description |
|-----|------|-------------|
| `Tab` / `Shift-Tab` | i | Next / previous item |
| `Ctrl-Space` | i | Trigger completion |
| `Ctrl-b` / `Ctrl-f` | i | Scroll docs |
| `Ctrl-e` | i | Close menu |
| `CR` | i | Confirm (no auto-select) |
| `Alt-Tab` | i | Accept Neocodeium suggestion |

### Comments

| Key | Mode | Description |
|-----|------|-------------|
| `Ctrl-/` | n | Toggle current line comment |
| `gcc` | n | Toggle line comment (motion) |
