vim.g.mapleader = " "

vim.o.number = true
vim.o.cursorline = true
vim.o.scrolloff = 8
vim.o.showmode = false

vim.o.expandtab = true
vim.o.shiftwidth = 4
vim.o.tabstop = 4

vim.o.ignorecase = true
vim.o.smartcase = true
vim.o.splitright = true
vim.o.splitbelow = true
vim.o.undofile = true
vim.o.clipboard = "unnamedplus"

vim.cmd.colorscheme("otop")

vim.keymap.set("n", "<Esc>", "<Cmd>nohlsearch<CR>")

local modes = {
  n = { "NORMAL", "OtopModeNormal" },
  i = { "INSERT", "OtopModeInsert" },
  v = { "VISUAL", "OtopModeVisual" },
  V = { "V-LINE", "OtopModeVisual" },
  ["\22"] = { "V-BLOCK", "OtopModeVisual" },
  R = { "REPLACE", "OtopModeReplace" },
  c = { "COMMAND", "OtopModeCommand" },
  t = { "TERMINAL", "OtopModeInsert" },
}

function _G.otop_statusline()
  if vim.g.statusline_winid ~= vim.api.nvim_get_current_win() then
    return " %f %m"
  end
  local mode = modes[vim.fn.mode():sub(1, 1)] or modes.n
  local branch = vim.b.otop_branch
  return table.concat({
    "%#", mode[2], "# ", mode[1], " %#StatusLine# %f %m",
    branch and ("%#OtopStatusBranch# \u{e0a0} " .. branch) or "",
    "%=%#OtopStatusDim#%{&filetype}   %l:%c   %p%% ",
  })
end
vim.o.statusline = "%!v:lua.otop_statusline()"

vim.api.nvim_create_autocmd({ "BufEnter", "FocusGained", "DirChanged" }, {
  callback = function(args)
    local buf = args.buf
    local dir = vim.fs.dirname(vim.api.nvim_buf_get_name(buf))
    if vim.bo[buf].buftype ~= "" or not dir or vim.fn.isdirectory(dir) == 0 then
      return
    end
    vim.system({ "git", "-C", dir, "branch", "--show-current" }, { text = true }, function(out)
      local name = out.code == 0 and vim.trim(out.stdout) or ""
      vim.schedule(function()
        if vim.api.nvim_buf_is_valid(buf) then
          vim.b[buf].otop_branch = name ~= "" and name or nil
          vim.cmd.redrawstatus()
        end
      end)
    end)
  end,
})
