# Autocommands: import organization, whitespace hygiene, per-filetype indent.
{
  programs.nvf.settings.vim.luaConfigRC = {
    # Organize imports on save for Go (gopls code action, applied synchronously)
    organize-imports-go = ''
      vim.api.nvim_create_autocmd("BufWritePre", {
        pattern = "*.go",
        group = vim.api.nvim_create_augroup("OrganizeImportsGo", { clear = true }),
        callback = function()
          if vim.fn.getfsize(vim.fn.expand("%:p")) > 500000 then return end

          local clients = vim.lsp.get_clients({ bufnr = 0, name = "gopls" })
          if #clients == 0 then return end

          local client = clients[1]
          local params = vim.lsp.util.make_range_params(0, client.offset_encoding)
          params.context = { only = { "source.organizeImports" } }
          local result = vim.lsp.buf_request_sync(0, "textDocument/codeAction", params, 1000)
          for cid, res in pairs(result or {}) do
            for _, r in pairs(res.result or {}) do
              if r.edit then
                local c = vim.lsp.get_client_by_id(cid)
                vim.lsp.util.apply_workspace_edit(r.edit, c and c.offset_encoding or "utf-16")
              end
            end
          end
        end,
      })
    '';

    # Organize imports on save for TS/JS
    organize-imports-ts = ''
      vim.api.nvim_create_autocmd("BufWritePre", {
        pattern = { "*.ts", "*.tsx", "*.js", "*.jsx" },
        group = vim.api.nvim_create_augroup("OrganizeImportsTs", { clear = true }),
        callback = function()
          if #vim.lsp.get_clients({ bufnr = 0 }) == 0 then return end
          pcall(function()
            vim.lsp.buf.code_action({
              context = { only = { "source.organizeImports" } },
              apply = true,
            })
          end)
        end,
      })
    '';

    # Trim trailing whitespace and trailing blank lines on save.
    # Markdown is exempt: trailing double-space is a hard line break.
    trim-whitespace = ''
      vim.api.nvim_create_autocmd("BufWritePre", {
        group = vim.api.nvim_create_augroup("TrimWhitespace", { clear = true }),
        callback = function()
          if vim.bo.filetype == "markdown" then return end
          if vim.fn.empty(vim.fn.expand("%:p")) == 1 then return end
          local saved = vim.fn.winsaveview()
          vim.cmd([[%s/\s\+$//e]])
          vim.cmd([[%s/\n\+\%$//e]])
          vim.fn.winrestview(saved)
        end,
      })
    '';

    # gofmt/gofumpt emit hard tabs — match editing indent so typing doesn't
    # fight the formatter (global default is 2-space soft indent).
    go-indent = ''
      vim.api.nvim_create_autocmd("FileType", {
        pattern = "go",
        group = vim.api.nvim_create_augroup("GoIndent", { clear = true }),
        callback = function()
          vim.opt_local.expandtab = false
          vim.opt_local.shiftwidth = 4
          vim.opt_local.softtabstop = 4
          vim.opt_local.tabstop = 4
        end,
      })
    '';

    # Brief highlight of yanked region
    highlight-yank = ''
      vim.api.nvim_create_autocmd("TextYankPost", {
        group = vim.api.nvim_create_augroup("HighlightYank", { clear = true }),
        callback = function()
          vim.hl.on_yank({ timeout = 200 })
        end,
      })
    '';
  };
}
