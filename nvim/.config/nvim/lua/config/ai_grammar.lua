-- AI grammar/writing helper.
--
-- Sends the current visual selection to `scripts/fix-grammar.sh` (which calls a
-- cheap Anthropic model) and replaces the selection with the corrected text.
-- The call is asynchronous, so Neovim stays responsive while the model works.
--
-- Requires ANTHROPIC_API_KEY in the environment (set it in ~/.zshrc.secrets).
local M = {}

local SCRIPT = vim.fn.stdpath("config") .. "/scripts/fix-grammar.sh"

local LABELS = {
  grammar = "Fixing grammar",
  improve = "Improving writing",
}

local NAMESPACE = vim.api.nvim_create_namespace("ai_grammar")

-- Read the live visual selection (we are still in visual mode when the keymap
-- fires, so the '< and '> marks are stale; use the 'v' and '.' positions).
-- Returns a 0-based, end-exclusive region: start_row, start_col, end_row, end_col.
local function selection_region()
  local mode = vim.fn.mode()
  if mode ~= "v" and mode ~= "V" then
    return nil, mode == "\22" and "blockwise selections are not supported" or "not in visual mode"
  end

  local anchor = vim.fn.getpos("v")
  local cursor = vim.fn.getpos(".")
  local start_row, start_col = anchor[2] - 1, anchor[3] - 1
  local end_row, end_col = cursor[2] - 1, cursor[3] - 1

  if start_row > end_row or (start_row == end_row and start_col > end_col) then
    start_row, start_col, end_row, end_col = end_row, end_col, start_row, start_col
  end

  local last_line = vim.api.nvim_buf_get_lines(0, end_row, end_row + 1, false)[1] or ""

  if mode == "V" then
    return { start_row, 0, end_row, #last_line }
  end

  -- Charwise: 'selection' defaults to "inclusive", so extend past the last
  -- character (which may be multi-byte) to make the region end-exclusive.
  if vim.o.selection ~= "exclusive" then
    local ok, extra = pcall(vim.str_utf_end, last_line, end_col + 1)
    end_col = end_col + 1 + (ok and extra or 0)
  end
  end_col = math.min(end_col, #last_line)

  return { start_row, start_col, end_row, end_col }
end

---Run the grammar helper over the current visual selection.
---@param mode "grammar"|"improve"
function M.run(mode)
  if not vim.system then
    vim.notify("AI grammar: requires Neovim 0.10+", vim.log.levels.ERROR)
    return
  end

  local region, err = selection_region()

  -- Leave visual mode so the highlight clears while the request is in flight.
  vim.api.nvim_feedkeys(vim.api.nvim_replace_termcodes("<Esc>", true, false, true), "n", false)

  if not region then
    vim.notify("AI grammar: " .. err, vim.log.levels.WARN)
    return
  end

  local start_row, start_col, end_row, end_col = unpack(region)
  local lines = vim.api.nvim_buf_get_text(0, start_row, start_col, end_row, end_col, {})
  local text = table.concat(lines, "\n")

  if text:match("^%s*$") then
    vim.notify("AI grammar: selection is empty", vim.log.levels.WARN)
    return
  end

  local bufnr = vim.api.nvim_get_current_buf()
  -- Track the region with an extmark so unrelated edits made while we wait
  -- don't make us overwrite the wrong text.
  local mark = vim.api.nvim_buf_set_extmark(bufnr, NAMESPACE, start_row, start_col, {
    end_row = end_row,
    end_col = end_col,
    right_gravity = false,
    end_right_gravity = true,
  })

  vim.notify("AI grammar: " .. LABELS[mode] .. "...", vim.log.levels.INFO)

  vim.system({ SCRIPT, mode }, { stdin = text, text = true }, function(result)
    vim.schedule(function()
      if not vim.api.nvim_buf_is_valid(bufnr) then
        return
      end

      local pos = vim.api.nvim_buf_get_extmark_by_id(bufnr, NAMESPACE, mark, { details = true })
      vim.api.nvim_buf_del_extmark(bufnr, NAMESPACE, mark)

      if result.code ~= 0 then
        local message = vim.trim(result.stderr or "")
        if message == "" then
          message = "the helper script exited with code " .. result.code
        end
        vim.notify("AI grammar: " .. message, vim.log.levels.ERROR)
        return
      end

      local corrected = (result.stdout or ""):gsub("\r\n", "\n"):gsub("\n+$", "")
      if corrected == "" then
        vim.notify("AI grammar: the model returned nothing", vim.log.levels.ERROR)
        return
      end

      if corrected == text then
        vim.notify("AI grammar: no changes needed", vim.log.levels.INFO)
        return
      end

      if not pos[1] then
        vim.notify("AI grammar: the selected text moved away, aborting", vim.log.levels.WARN)
        return
      end

      if not vim.bo[bufnr].modifiable then
        vim.notify("AI grammar: buffer is not modifiable", vim.log.levels.ERROR)
        return
      end

      local ok, set_err = pcall(
        vim.api.nvim_buf_set_text,
        bufnr,
        pos[1],
        pos[2],
        pos[3].end_row,
        pos[3].end_col,
        vim.split(corrected, "\n", { plain = true })
      )
      if not ok then
        vim.notify("AI grammar: could not replace the text (" .. tostring(set_err) .. ")", vim.log.levels.ERROR)
        return
      end

      vim.notify("AI grammar: done", vim.log.levels.INFO)
    end)
  end)
end

vim.keymap.set("x", "<leader>gg", function()
  M.run("grammar")
end, { desc = "AI: Fix grammar in selection" })

vim.keymap.set("x", "<leader>gi", function()
  M.run("improve")
end, { desc = "AI: Improve writing in selection" })

return M
