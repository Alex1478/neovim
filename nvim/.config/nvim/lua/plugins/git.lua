return {
  {
    "akinsho/git-conflict.nvim",
    version = "*",
    config = function()
      require("git-conflict").setup({
        default_mappings = true,
        -- Must stay false: upstream's GitConflictDetected handler calls
        -- `vim.diagnostic.disable()`, removed in Neovim 0.12. The error aborts the
        -- callback before it installs the buffer mappings (co/ct/cb/c0/]x/[x).
        -- We do the diagnostic toggling ourselves below with the modern API.
        disable_diagnostics = false,
        list_opener = "copen",
        highlights = {
          current = "DiffAdd",
          incoming = "DiffChange",
        },
        debug = false,
      })

      local group = vim.api.nvim_create_augroup("GitConflictDiagnostics", { clear = true })
      vim.api.nvim_create_autocmd("User", {
        group = group,
        pattern = "GitConflictDetected",
        callback = function()
          vim.diagnostic.enable(false, { bufnr = vim.api.nvim_get_current_buf() })
        end,
      })
      vim.api.nvim_create_autocmd("User", {
        group = group,
        pattern = "GitConflictResolved",
        callback = function()
          vim.diagnostic.enable(true, { bufnr = vim.api.nvim_get_current_buf() })
        end,
      })
    end,
  },
  {
    "sindrets/diffview.nvim",
    config = function()
      require("diffview").setup({
        enhanced_diff_hl = true,
        view = {
          merge_tool = {
            layout = "diff3_mixed", -- 3-way split
            disable_diagnostics = true,
          },
        },
      })
      -- Optional keymaps
      vim.keymap.set("n", "<leader>jo", ":DiffviewOpen<CR>", { desc = "Git open Diffview" })
      vim.keymap.set("n", "<leader>jc", ":DiffviewClose<CR>", { desc = "Git close Diffview" })
    end,
  },
  {
    "lewis6991/gitsigns.nvim",
    config = function()
      require('gitsigns').setup()
      vim.keymap.set("n", "<leader>jp", ":Gitsigns preview_hunk<CR>", { desc = "Git preview hunk" })
      vim.keymap.set("n", "<leader>jt", ":Gitsigns toggle_current_line_blame<CR>", { desc = "Git toggle current line blame" })
    end
  },
}
