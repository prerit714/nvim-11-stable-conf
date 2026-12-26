vim.o.number = true

vim.o.mouse = "a"

vim.o.showmode = false

-- No dedicated command line row: `:` and `/` are typed over the statusline.
vim.o.cmdheight = 0

vim.schedule(function()
  vim.o.clipboard = "unnamedplus"
end)

vim.o.breakindent = true

vim.o.undofile = true

vim.o.ignorecase = true
vim.o.smartcase = true

vim.o.signcolumn = "yes"

vim.o.updatetime = 250

vim.o.timeoutlen = 300

vim.o.splitright = true
vim.o.splitbelow = true

-- Side-by-side diffs (fugitive :Gdiffsplit, merge splits) with the histogram
-- algorithm, which aligns moved/reordered code better than the default.
vim.opt.diffopt:append({ "vertical", "algorithm:histogram" })

vim.o.list = true
vim.opt.listchars = { tab = "> ", trail = "-", nbsp = "+" }

vim.o.inccommand = "split"

vim.o.cursorline = true

vim.o.scrolloff = 10
-- 'wrap' is off, so keep some context left/right of the cursor too.
vim.o.sidescrolloff = 8

vim.o.confirm = true

vim.cmd([[
  highlight Normal guibg=NONE ctermbg=NONE
  highlight NonText guibg=NONE ctermbg=NONE
  highlight SignColumn guibg=NONE ctermbg=NONE
  highlight NormalFloat guibg=NONE ctermbg=NONE
  highlight FloatBorder guibg=NONE ctermbg=NONE
]])

vim.o.wrap = false
vim.o.colorcolumn = "80"

-- Neovide-only font. "NFM" is the monospaced Nerd Font variant, which keeps
-- every cell the same width. The config itself stays glyph-free
-- (have_nerd_font = false).
if vim.g.neovide then
  vim.o.guifont = "FiraCode Nerd Font Mono:h12"
end

---@diagnostic disable-next-line: param-type-mismatch
vim.api.nvim_create_autocmd("VimResized", {
  pattern = "*",
  callback = function()
    vim.cmd("wincmd =")
  end,
})

-- 'autoread' is on by default, but Neovim only compares timestamps on a few
-- events (shell commands, FocusGained, :checktime). Run :checktime more often
-- so edits made by the AI CLIs in the floating terminals show up promptly.
local auto_reload_group =
  vim.api.nvim_create_augroup("AutoReload", { clear = true })

vim.api.nvim_create_autocmd({
  "FocusGained",
  "BufEnter",
  "CursorHold",
  "CursorHoldI",
  "TermClose",
  "TermLeave",
}, {
  group = auto_reload_group,
  pattern = "*",
  callback = function()
    -- :checktime is not allowed in the command-line window.
    if vim.fn.getcmdwintype() ~= "" then
      return
    end
    if vim.bo.buftype ~= "" then
      return
    end
    vim.cmd("checktime")
  end,
  desc = "Reload buffers changed outside Neovim",
})

vim.api.nvim_create_autocmd("FileChangedShellPost", {
  group = auto_reload_group,
  pattern = "*",
  callback = function()
    vim.notify("File reloaded from disk", vim.log.levels.INFO)
  end,
  desc = "Notify when a buffer is reloaded from disk",
})

vim.keymap.set(
  "n",
  "<leader>d",
  vim.diagnostic.open_float,
  { silent = true, desc = "Show line [D]iagnostics" }
)

local indent_group =
  vim.api.nvim_create_augroup("FileTypeIndent", { clear = true })

vim.filetype.add({
  extension = {
    prisma = "prisma",
  },
})

---@type table<string, table<string, boolean|integer>>
local filetype_settings = {
  javascript = {
    expandtab = true,
    shiftwidth = 2,
    tabstop = 2,
    softtabstop = 2,
  },
  typescript = {
    expandtab = true,
    shiftwidth = 2,
    tabstop = 2,
    softtabstop = 2,
  },
  typescriptreact = {
    expandtab = true,
    shiftwidth = 2,
    tabstop = 2,
    softtabstop = 2,
  },
  css = { expandtab = true, shiftwidth = 2, tabstop = 2, softtabstop = 2 },
  scss = { expandtab = true, shiftwidth = 2, tabstop = 2, softtabstop = 2 },
  json = { expandtab = true, shiftwidth = 2, tabstop = 2, softtabstop = 2 },
  yaml = { expandtab = true, shiftwidth = 2, tabstop = 2, softtabstop = 2 },
  vue = { expandtab = true, shiftwidth = 2, tabstop = 2, softtabstop = 2 },
  svelte = { expandtab = true, shiftwidth = 2, tabstop = 2, softtabstop = 2 },
  prisma = { expandtab = true, shiftwidth = 2, tabstop = 2, softtabstop = 2 },

  python = { expandtab = true, shiftwidth = 4, tabstop = 4, softtabstop = 4 },

  lua = { expandtab = true, shiftwidth = 2, tabstop = 2, softtabstop = 2 },

  go = { expandtab = false, shiftwidth = 4, tabstop = 4, softtabstop = 4 },
  templ = { expandtab = false, shiftwidth = 4, tabstop = 4, softtabstop = 4 },

  c = { expandtab = true, shiftwidth = 2, tabstop = 2, softtabstop = 2 },
  cpp = { expandtab = true, shiftwidth = 2, tabstop = 2, softtabstop = 2 },

  rust = { expandtab = true, shiftwidth = 4, tabstop = 4, softtabstop = 4 },

  java = { expandtab = true, shiftwidth = 2, tabstop = 2, softtabstop = 2 },

  sh = { expandtab = true, shiftwidth = 2, tabstop = 2, softtabstop = 2 },
  bash = { expandtab = true, shiftwidth = 2, tabstop = 2, softtabstop = 2 },
  zsh = { expandtab = true, shiftwidth = 2, tabstop = 2, softtabstop = 2 },

  ruby = { expandtab = true, shiftwidth = 2, tabstop = 2, softtabstop = 2 },

  php = { expandtab = true, shiftwidth = 4, tabstop = 4, softtabstop = 4 },

  markdown = { expandtab = true, shiftwidth = 4, tabstop = 4, softtabstop = 4 },

  make = { expandtab = false, shiftwidth = 4, tabstop = 4, softtabstop = 0 },

  xml = { expandtab = true, shiftwidth = 4, tabstop = 4, softtabstop = 4 },
  html = { expandtab = true, shiftwidth = 2, tabstop = 2, softtabstop = 2 },

  groovy = { expandtab = true, shiftwidth = 4, tabstop = 4, softtabstop = 4 },
}

---Apply a table of buffer-local indentation options for the current buffer.
---@param settings table<string, boolean|integer> Option name -> value pairs.
---@return nil
local function set_indent_settings(settings)
  for option, value in pairs(settings) do
    vim.opt_local[option] = value
  end
end

for filetype, settings in pairs(filetype_settings) do
  vim.api.nvim_create_autocmd("FileType", {
    group = indent_group,
    pattern = filetype,
    callback = function()
      set_indent_settings(settings)
    end,
    desc = string.format("Set indentation for %s files", filetype),
  })
end
