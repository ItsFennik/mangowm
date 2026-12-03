-- minimal nvim: no LazyVim, no plugin manager. Built-in vim.pack + feed.nvim RSS.
-- old configs: ~/.local/share/backups/nvim-lazyvim-* and nvim-lazy-plugins-*

vim.env.PATH = vim.fn.expand("~/.local/bin") .. ":" .. vim.env.PATH

vim.g.mapleader = " "
vim.g.netrw_banner = 0

local o = vim.opt
o.number = true
o.relativenumber = true
o.signcolumn = "yes"
o.termguicolors = true
o.expandtab = true
o.shiftwidth = 2
o.tabstop = 2
o.smartindent = true
o.wrap = false
o.scrolloff = 8
o.ignorecase = true
o.smartcase = true
o.splitright = true
o.splitbelow = true
o.mouse = "a"
o.clipboard = "unnamedplus"
o.undofile = true
o.updatetime = 250
o.confirm = true
o.laststatus = 3
o.fillchars = { eob = " " }
o.statusline = " %f %m %= %y  %l:%c "

-- match the current Island/foot palette (aurora, e-ink, …)
local function island_theme()
  local state = vim.fn.expand("~/.local/state/island/theme")
  local id = vim.trim((vim.fn.readfile(state)[1]) or "")
  if id == "" then return false end
  local file = vim.fn.expand("~/.config/quickshell/island/themes/" .. id .. ".json")
  local ok, lines = pcall(vim.fn.readfile, file)
  if not ok or not lines[1] then return false end
  local ok2, p = pcall(vim.json.decode, table.concat(lines, "\n"))
  if not ok2 or type(p) ~= "table" then return false end

  local hl = vim.api.nvim_set_hl
  local bg = p.bg or "#0a0f14"
  local surface = p.surface or p.bg_alt or bg
  local overlay = p.overlay or p.bg_alt or bg

  hl(0, "Normal", { fg = p.fg, bg = "none" })
  hl(0, "NormalNC", { fg = p.fg_dim, bg = "none" })
  hl(0, "NormalFloat", { fg = p.fg, bg = "none" })
  hl(0, "EndOfBuffer", { fg = p.fg_faint, bg = "none" })
  hl(0, "NonText", { fg = p.fg_faint, bg = "none" })
  hl(0, "Whitespace", { fg = p.fg_faint, bg = "none" })
  hl(0, "LineNr", { fg = p.fg_faint, bg = "none" })
  hl(0, "CursorLineNr", { fg = p.accent, bold = true, bg = "none" })
  hl(0, "SignColumn", { fg = p.fg_faint, bg = "none" })
  hl(0, "Comment", { fg = p.fg_faint, italic = true })
  hl(0, "Visual", { bg = overlay })
  hl(0, "Search", { fg = p.accent_fg, bg = p.accent })
  hl(0, "IncSearch", { fg = p.accent_fg, bg = p.yellow })
  hl(0, "MatchParen", { fg = p.accent, bg = overlay, bold = true })
  hl(0, "StatusLine", { fg = p.fg, bg = surface })
  hl(0, "StatusLineNC", { fg = p.fg_faint, bg = p.bg_alt or bg })
  hl(0, "WinSeparator", { fg = p.fg_faint, bg = "none" })
  hl(0, "Pmenu", { fg = p.fg, bg = surface })
  hl(0, "PmenuSel", { fg = p.accent_fg, bg = p.accent })
  hl(0, "PmenuSbar", { bg = overlay })
  hl(0, "PmenuThumb", { bg = p.fg_faint })
  hl(0, "FloatBorder", { fg = p.accent, bg = "none" })
  hl(0, "DashboardNormal", { fg = p.fg, bg = surface })
  hl(0, "DashboardTitle", { fg = p.fg, bold = true })
  hl(0, "DashboardKey", { fg = p.accent, bold = true })
  hl(0, "DashboardMeta", { fg = p.fg_dim })
  hl(0, "DashboardRule", { fg = p.fg_faint })
  hl(0, "DashboardFooter", { fg = p.fg_dim })
  hl(0, "Title", { fg = p.accent, bold = true })
  hl(0, "Directory", { fg = p.blue })
  hl(0, "String", { fg = p.green })
  hl(0, "Character", { fg = p.green })
  hl(0, "Number", { fg = p.yellow })
  hl(0, "Boolean", { fg = p.yellow })
  hl(0, "Constant", { fg = p.cyan })
  hl(0, "Identifier", { fg = p.fg })
  hl(0, "Function", { fg = p.blue, bold = true })
  hl(0, "Statement", { fg = p.magenta })
  hl(0, "Keyword", { fg = p.magenta, bold = true })
  hl(0, "Operator", { fg = p.cyan })
  hl(0, "Type", { fg = p.yellow })
  hl(0, "Special", { fg = p.cyan })
  hl(0, "PreProc", { fg = p.blue })
  hl(0, "Error", { fg = p.red })
  hl(0, "ErrorMsg", { fg = p.red })
  hl(0, "WarningMsg", { fg = p.yellow })
  hl(0, "DiffAdd", { fg = p.green, bg = surface })
  hl(0, "DiffChange", { fg = p.yellow, bg = surface })
  hl(0, "DiffDelete", { fg = p.red, bg = surface })
  hl(0, "DiagnosticError", { fg = p.red })
  hl(0, "DiagnosticWarn", { fg = p.yellow })
  hl(0, "DiagnosticInfo", { fg = p.blue })
  hl(0, "DiagnosticHint", { fg = p.cyan })
  hl(0, "LspReferenceText", { bg = overlay })
  hl(0, "LspReferenceRead", { bg = overlay })
  hl(0, "LspReferenceWrite", { bg = overlay })

  -- Telescope floats on the foot glass; no solid panel behind it.
  hl(0, "TelescopeNormal", { fg = p.fg, bg = "none" })
  hl(0, "TelescopeBorder", { fg = p.accent, bg = "none" })
  hl(0, "TelescopePromptNormal", { fg = p.fg, bg = "none" })
  hl(0, "TelescopePromptBorder", { fg = p.accent, bg = "none" })
  hl(0, "TelescopePromptTitle", { fg = p.accent, bold = true, bg = "none" })
  hl(0, "TelescopeResultsNormal", { fg = p.fg, bg = "none" })
  hl(0, "TelescopeResultsBorder", { fg = p.accent, bg = "none" })
  hl(0, "TelescopeResultsTitle", { fg = p.accent, bold = true, bg = "none" })
  hl(0, "TelescopePreviewNormal", { fg = p.fg, bg = "none" })
  hl(0, "TelescopePreviewBorder", { fg = p.accent, bg = "none" })
  hl(0, "TelescopePreviewTitle", { fg = p.accent, bold = true, bg = "none" })
  hl(0, "TelescopeSelection", { fg = p.fg, bg = overlay })
  hl(0, "TelescopeSelectionCaret", { fg = p.accent, bg = overlay })
  hl(0, "TelescopeMatching", { fg = p.accent, bold = true })
  hl(0, "TelescopePromptPrefix", { fg = p.accent })

  vim.g.colors_name = "island"
  return true
end

vim.cmd.colorscheme("habamax")
vim.api.nvim_set_hl(0, "DashboardNormal", { fg = "#e2ecf0", bg = "#161f28" })
vim.api.nvim_set_hl(0, "DashboardTitle", { fg = "#e2ecf0", bold = true })
vim.api.nvim_set_hl(0, "DashboardKey", { fg = "#5ef0a8", bold = true })
vim.api.nvim_set_hl(0, "DashboardMeta", { fg = "#96a8b3" })
vim.api.nvim_set_hl(0, "DashboardRule", { fg = "#566673" })
vim.api.nvim_set_hl(0, "DashboardFooter", { fg = "#96a8b3" })
island_theme()
vim.api.nvim_create_user_command("IslandTheme", function()
  if not island_theme() then
    vim.notify("Island theme not found; keeping habamax", vim.log.levels.WARN)
  end
end, { desc = "Re-apply the current Island palette" })

-- two plugins, installed by Neovim itself into site/pack/core/opt
vim.pack.add({
  { src = "https://github.com/neo451/feed.nvim" },
  { src = "https://github.com/nvim-treesitter/nvim-treesitter", version = "main" },
  { src = "https://github.com/nvim-lua/plenary.nvim" },
  { src = "https://github.com/nvim-telescope/telescope.nvim" },
  { src = "https://github.com/nvim-tree/nvim-web-devicons" },
})

local ok_ts, ts = pcall(require, "nvim-treesitter")
if ok_ts then
  ts.install({ "xml", "html", "markdown", "markdown_inline" })
end

local feeds = {
  { "https://neovim.io/news.xml", name = "Neovim" },
  { "https://blogs.gentoo.org/feed/", name = "Gentoo" },
  { "https://lwn.net/headlines/rss", name = "LWN" },
  { "https://www.phoronix.com/rss.php", name = "Phoronix" },
}
local feed_ready = false
local function feed(cmd)
  if not feed_ready then
    local ok, mod = pcall(require, "feed")
    if not ok then
      vim.notify("feed.nvim is not installed yet, restart nvim", vim.log.levels.WARN)
      return
    end
    mod.setup({ feeds = feeds })
    feed_ready = true
  end
  vim.cmd(cmd)
end

local map = vim.keymap.set

-- Telescope file finder, matching the picker from tonybanters/nvim.
-- The float uses Telescope* highlights from island_theme(), so it sits on the
-- foot glass instead of drawing a solid panel.
local ok_telescope, telescope = pcall(require, "telescope")
if ok_telescope then
  local actions = require("telescope.actions")
  telescope.setup({
    defaults = {
      mappings = {
        i = {
          ["<C-k>"] = actions.move_selection_previous,
          ["<C-j>"] = actions.move_selection_next,
          ["<C-q>"] = actions.smart_send_to_qflist + actions.open_qflist,
        },
      },
    },
  })

  local builtin = require("telescope.builtin")
  map("n", "<leader>ff", builtin.find_files, { desc = "Find files" })
  map("n", "<leader>fo", builtin.oldfiles, { desc = "Recent files" })
  map("n", "<leader>fq", builtin.quickfix, { desc = "Quickfix" })
  map("n", "<leader>fh", builtin.help_tags, { desc = "Help tags" })
  map("n", "<leader>fm", function()
    builtin.man_pages({ sections = { "ALL" } })
  end, { desc = "Man pages" })
  map("n", "<leader>fb", builtin.buffers, { desc = "Buffers" })
  map("n", "<leader>fg", function()
    builtin.grep_string({ search = vim.fn.input("Grep > ") })
  end, { desc = "Grep" })
  map("n", "<leader>fc", function()
    builtin.grep_string({ search = vim.fn.expand("%:t:r") })
  end, { desc = "Find current file" })
  map("n", "<leader>fs", function()
    builtin.grep_string({})
  end, { desc = "Find current string" })
  map("n", "<leader>fi", function()
    builtin.find_files({ cwd = vim.fn.stdpath("config") })
  end, { desc = "Find config files" })
else
  vim.notify("Telescope is not installed yet, restart nvim", vim.log.levels.WARN)
end

map("n", "<leader>w", ":w<CR>", { desc = "Save" })
map("n", "<leader>q", ":q<CR>", { desc = "Quit" })
map("n", "<leader>e", ":Ex<CR>", { desc = "Files (netrw)" })
map("n", "<Esc>", ":nohlsearch<CR>", { desc = "Clear search" })
map("n", "<leader>r", function() feed("Feed index") end, { desc = "RSS reader" })
map("n", "<leader>R", function() feed("Feed update") end, { desc = "RSS update" })
map("n", "<leader>rs", function()
  vim.ui.input({ prompt = "RSS search: " }, function(q)
    if q and q ~= "" then feed("Feed " .. q) end
  end)
end, { desc = "RSS search" })
for _, key in ipairs({ "h", "j", "k", "l" }) do
  map("n", "<C-" .. key .. ">", "<C-w>" .. key)
end

-- dashboard: a floating buffer, no plugin
-- Direction: Island aurora card, ENERGY 1 / RHYTHM 2 / MOTION 1.
-- The meta column, version, rules, and host/time footer add hierarchy and real context.
local function dashboard()
  if vim.fn.argc() ~= 0 or #vim.api.nvim_list_uis() == 0 then return end
  local cur = vim.api.nvim_get_current_buf()
  if vim.api.nvim_buf_get_name(cur) ~= "" or vim.bo[cur].buftype ~= "" then return end
  if vim.api.nvim_buf_line_count(cur) > 1 then return end

  -- Direction: Island aurora card, ENERGY 1 / RHYTHM 2 / MOTION 1.
  -- Real context only: version, host, time, and the actual target of each action.
  local width = math.min(56, math.max(40, vim.o.columns - 6))
  local height = 12
  local inner = width - 2
  local user = vim.env.USER or "larry"
  local host = vim.fn.hostname()
  local v = vim.version()
  local version = string.format("v%d.%d.%d", v.major, v.minor, v.patch)
  local stamp = os.date("%a %H:%M")

  local function fit(s, n)
    if #s <= n then return s end
    return s:sub(1, math.max(0, n))
  end
  local function row(left, right)
    right = fit(right or "", inner - 2)
    left = fit(left, inner - #right - 1)
    local gap = math.max(1, inner - #left - #right)
    return left .. string.rep(" ", gap) .. right
  end
  local rule = "  " .. string.rep("─", inner - 2)

  local lines = {
    "",
    row("  nvim", version),
    rule,
    "",
    row("  r   RSS feeds", "feed.nvim"),
    row("  e   files", "netrw"),
    row("  n   new file", "buffer"),
    row("  c   config", "init.lua"),
    row("  q   quit", ""),
    rule,
    row("  " .. user .. "@" .. host, stamp),
    "",
  }

  local buf = vim.api.nvim_create_buf(false, true)
  vim.api.nvim_buf_set_lines(buf, 0, -1, false, lines)
  vim.bo[buf].modifiable = false
  vim.bo[buf].bufhidden = "wipe"
  vim.bo[buf].filetype = "dashboard"

  local mark = vim.api.nvim_buf_add_highlight
  mark(buf, -1, "DashboardTitle", 1, 2, 6)
  mark(buf, -1, "DashboardRule", 2, 0, -1)
  for r = 4, 8 do mark(buf, -1, "DashboardKey", r, 2, 3) end
  mark(buf, -1, "DashboardRule", 9, 0, -1)
  mark(buf, -1, "DashboardFooter", 10, 0, -1)

  local meta = {
    [1] = version,
    [4] = "feed.nvim",
    [5] = "netrw",
    [6] = "buffer",
    [7] = "init.lua",
  }
  for r, text in pairs(meta) do
    mark(buf, -1, "DashboardMeta", r, inner - #text, inner)
  end

  local base = vim.api.nvim_get_current_win()
  local saved = {
    number = vim.wo[base].number,
    relativenumber = vim.wo[base].relativenumber,
    signcolumn = vim.wo[base].signcolumn,
    laststatus = vim.o.laststatus,
    ruler = vim.o.ruler,
  }
  vim.wo[base].number = false
  vim.wo[base].relativenumber = false
  vim.wo[base].signcolumn = "no"
  vim.o.laststatus = 0
  vim.o.ruler = false

  local win = vim.api.nvim_open_win(buf, true, {
    relative = "editor",
    style = "minimal",
    border = "rounded",
    width = width,
    height = height,
    row = math.max(0, math.floor((vim.o.lines - height) / 2)),
    col = math.max(0, math.floor((vim.o.columns - width) / 2)),
    title = " minimal ",
    title_pos = "center",
  })
  vim.wo[win].winblend = 0
  vim.wo[win].wrap = false
  vim.wo[win].winhl = "Normal:DashboardNormal,NormalFloat:DashboardNormal,FloatBorder:FloatBorder"

  local function restore()
    if vim.api.nvim_win_is_valid(base) then
      vim.wo[base].number = saved.number
      vim.wo[base].relativenumber = saved.relativenumber
      vim.wo[base].signcolumn = saved.signcolumn
    end
    vim.o.laststatus = saved.laststatus
    vim.o.ruler = saved.ruler
  end
  local function close()
    pcall(vim.api.nvim_win_close, win, true)
    restore()
  end
  local function key(k, fn)
    vim.keymap.set("n", k, function() close(); fn() end, { buffer = buf, nowait = true })
  end
  key("r", function() feed("Feed index") end)
  key("e", function() vim.cmd("Ex") end)
  key("n", function() vim.cmd("enew") end)
  key("c", function()
    vim.cmd("edit " .. vim.fn.fnameescape(vim.fn.stdpath("config") .. "/init.lua"))
  end)
  key("q", function() vim.cmd("qa") end)
end

vim.api.nvim_create_autocmd("VimEnter", {
  once = true,
  callback = function() vim.schedule(dashboard) end,
})
