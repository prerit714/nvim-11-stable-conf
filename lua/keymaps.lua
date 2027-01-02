-- <C-l>, the built-in key for clearing multicursors, is a window-focus map
-- below, so <Esc> clears them instead. Cursors are extmarks in this namespace.
local multicursor_ns = vim.api.nvim_create_namespace("nvim.multicursor")

vim.keymap.set("n", "<Esc>", function()
  vim.cmd.nohlsearch()
  vim.api.nvim_buf_clear_namespace(0, multicursor_ns, 0, -1)
end, { desc = "Clear search highlight and multicursors" })

vim.keymap.set(
  "n",
  "<leader>q",
  vim.diagnostic.setloclist,
  { desc = "Open diagnostic [Q]uickfix list" }
)

vim.keymap.set(
  "t",
  "<Esc><Esc>",
  "<C-\\><C-n>",
  { desc = "Exit terminal mode" }
)

vim.keymap.set(
  "n",
  "<C-h>",
  "<C-w><C-h>",
  { desc = "Move focus to the left window" }
)
vim.keymap.set(
  "n",
  "<C-l>",
  "<C-w><C-l>",
  { desc = "Move focus to the right window" }
)
vim.keymap.set(
  "n",
  "<C-j>",
  "<C-w><C-j>",
  { desc = "Move focus to the lower window" }
)
vim.keymap.set(
  "n",
  "<C-k>",
  "<C-w><C-k>",
  { desc = "Move focus to the upper window" }
)

vim.api.nvim_create_autocmd({ "TextYankPost", "TextPutPost" }, {
  desc = "Highlight yanked and pasted text",
  group = vim.api.nvim_create_augroup(
    "kickstart-highlight-yank",
    { clear = true }
  ),
  callback = function()
    vim.hl.hl_op()
  end,
})

vim.keymap.set("i", "jk", "<Esc>", {
  silent = true,
  desc = "Exit insert mode",
})

vim.keymap.set("i", "kj", "<Esc>", {
  silent = true,
  desc = "Exit insert mode",
})

---Toggle soft line wrapping for the current window and notify.
---@return nil
local toggle_wrap = function()
  vim.wo.wrap = not vim.wo.wrap
  if vim.wo.wrap then
    vim.notify("[toggle_wrap] word wrap enabled", vim.log.levels.INFO)
  else
    vim.notify("[toggle_wrap] word wrap disabled", vim.log.levels.INFO)
  end
end

vim.keymap.set("n", "<leader>tw", toggle_wrap, { desc = "[T]oggle [W]rap" })

-- Neovide-only: adjust the font size (zoom) at runtime with Ctrl + + / Ctrl + -.
-- vim.g.neovide is set only when running inside Neovide, so these mappings do
-- not exist in the terminal or other GUIs. Zoom is done via the scale factor so
-- it works regardless of which guifont (if any) is configured.
if vim.g.neovide then
  vim.g.neovide_scale_factor = vim.g.neovide_scale_factor or 1.0

  ---Scale the Neovide font size by multiplying the current scale factor.
  ---@param delta number Multiplier applied to `vim.g.neovide_scale_factor`.
  ---@return nil
  local function change_scale_factor(delta)
    vim.g.neovide_scale_factor = vim.g.neovide_scale_factor * delta
  end

  local modes = { "n", "i", "v" }

  -- `+` is Shift+`=`, so also bind `<C-=>` for keyboards/layouts where pressing
  -- Ctrl with the unshifted key is more convenient.
  for _, lhs in ipairs({ "<C-+>", "<C-=>" }) do
    vim.keymap.set(modes, lhs, function()
      change_scale_factor(1.1)
    end, { desc = "Neovide: increase font size" })
  end

  vim.keymap.set(modes, "<C-->", function()
    change_scale_factor(1 / 1.1)
  end, { desc = "Neovide: decrease font size" })
end
