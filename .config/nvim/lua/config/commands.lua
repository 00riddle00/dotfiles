-- vim: set ft=lua tw=79 nu ai et ts=2 sw=2:
-------------------------------------------------------------------------------
-- Author: 00riddle00 (Tomas Giedraitis)
-- Date:   2026-12-16 19:02:58 EET
-- Path:   ~/.config/nvim/lua/config/commands.lua
-- URL:    https://github.com/00riddle00/dotfiles
-------------------------------------------------------------------------------

local Util = require("config.util")

local command = Util.user_command

-- Change the working directory to the current file's directory.
command("CD", "cd %:p:h", { bar = true })

-- Write the current buffer.
command("W", "write", { bar = true })

-- Write the current buffer to a path and then open that file.
command("WE", function(opts)
  vim.cmd("write " .. opts.args)
  vim.cmd("edit " .. opts.args)
end, { nargs = 1 })

-- Arrange all windows vertically.
command("VER", "windo wincmd H", {})
-- Arrange all windows horizontally.
command("HOR", "windo wincmd K", {})

-- Show full Git blame information for the current line.
command("GB", "lua require('gitsigns').blame_line({ full = true })", {})

-- Reopen the current file using Unix line endings.
command("FFunix", "e ++ff=unix", { bar = true })
-- Reopen the current file using DOS line endings.
command("FFdos", "e ++ff=dos", { bar = true })

-- Convert the current buffer to a binary dump.
command("Bin", "%!xxd -b -c 8", {})
-- Convert the current buffer to an uppercase hexadecimal dump.
command("Hex", "%!xxd -c 16 -g 1 -u", {})
-- Revert an xxd hexadecimal dump back to its original binary contents.
command("HexRevert", "%!xxd -c 16 -r", {})
-- Alias for :HexRevert.
command("ReHex", "HexRevert", {})
-- Convert the current buffer to a canonical hexadecimal dump.
command("HexDump", "%!hexdump -C", {})

-- Sort by Markdown H1 headings.
--   "@" character should not appear in a file before running replace
--   "\n" with "@" (except the newlines appearing before "# ").
--   Sorts the file, then restores newlines.
command("SortPa", function()
  vim.cmd("%s/\\n\\(# \\)\\@!/@/g")
  vim.cmd("sort")
  vim.cmd("%s/@/\\r/g")
end, { bar = true })

-- Run any command and capture its output in a new scratch buffer.
-- Usage:
--   :Bufferize messages, :Bufferize map, :Bufferize highlight, etc.
-- Output lands in a scratch buffer you can search, yank from, and close with q
-- or :bd.
command("Bufferize", function(opts)
  local output = vim.api.nvim_exec2(opts.args, { output = true })
  vim.cmd("new")
  vim.bo.buftype = "nofile"
  vim.bo.swapfile = false
  vim.bo.bufhidden = "wipe"
  vim.api.nvim_buf_set_lines(0, 0, -1, false, vim.split(output.output, "\n"))
end, { nargs = "+", complete = "command" })

-- Refresh the Date and Path fields in the custom file header format.
command("UpdateHeader", function()
  local buf = vim.api.nvim_get_current_buf()
  local fname = vim.api.nvim_buf_get_name(buf)

  if fname == "" or vim.bo[buf].buftype ~= "" then
    vim.notify("Not a regular file buffer.", vim.log.levels.ERROR)
    return
  end

  if vim.fn.executable("update-header") ~= 1 then
    vim.notify("update-header not found in PATH.", vim.log.levels.ERROR)
    return
  end

  -- Pass only the header region through stdin to preserve unsaved changes.
  local limit = math.min(30, vim.api.nvim_buf_line_count(buf))
  local lines = vim.api.nvim_buf_get_lines(buf, 0, limit, false)
  local input = table.concat(lines, "\n") .. "\n"

  local result = vim
    .system({
      "update-header",
      "--stdin",
      "--path",
      fname,
    }, {
      stdin = input,
    })
    :wait()

  if result.code ~= 0 then
    vim.notify(vim.trim(result.stderr), vim.log.levels.ERROR)
    return
  end

  if result.stdout ~= input then
    -- Remove the newline appended when serializing the buffer lines.
    local updated = vim.split(result.stdout:sub(1, -2), "\n", {
      plain = true,
    })

    vim.api.nvim_buf_set_lines(buf, 0, limit, false, updated)
  end
end, {
  bar = true,
  desc = "Refresh header Date and Path (lines 1–30)",
})
