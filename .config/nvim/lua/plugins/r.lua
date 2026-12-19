-- vim: set ft=lua tw=79 nu ai et ts=2 sw=2:
--------------------------------------------------------------------------------
-- Author: 00riddle00 (Tomas Giedraitis)
-- Date:   2026-12-19 15:23:21 EET
-- Path:   ~/.config/nvim/lua/plugins/r.lua
-- URL:    https://github.com/00riddle00/dotfiles
--------------------------------------------------------------------------------

return {
  "R-nvim/R.nvim",
  lazy = false,
  opts = {
    R_args = { "--quiet", "--no-save" },
  },
}
