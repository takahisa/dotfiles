-- Format Vim script files with the indent rules of Neovim.
--
-- Usage: nvim --clean -l scripts/format-vim.lua [check] FILE...
--
-- With "check", list the files that are not formatted and exit with status 1.

local files = { unpack(arg) }
local check = files[1] == "check"
if check then
  table.remove(files, 1)
end

vim.cmd("filetype indent on")
vim.g.vim_indent_cont = 4

local failed = false
for _, file in ipairs(files) do
  local before = vim.fn.readfile(file)
  vim.cmd("enew!")
  vim.api.nvim_buf_set_lines(0, 0, -1, true, before)
  vim.bo.filetype = "vim"
  vim.bo.expandtab = true
  vim.bo.shiftwidth = 4
  vim.cmd([[silent keepjumps normal! gg=G]])
  vim.cmd([[silent keeppatterns %s/\s\+$//e]])

  local after = vim.api.nvim_buf_get_lines(0, 0, -1, true)
  if not vim.deep_equal(before, after) then
    if check then
      failed = true
      io.stderr:write("Not formatted: " .. file .. "\n")
    else
      vim.fn.writefile(after, file)
    end
  end
end
os.exit(failed and 1 or 0)
