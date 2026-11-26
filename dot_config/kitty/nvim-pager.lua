local api = vim.api

-- Get the content read from stdin including ANSI escape sequences
local orig_buf = api.nvim_get_current_buf()
local lines = api.nvim_buf_get_lines(orig_buf, 0, -1, false)

-- Remove trailing empty lines
while #lines > 0 do
  local plain = lines[#lines]:gsub("\27%[[%d;:]*m", "")
  if plain:match("^%s*$") then
    table.remove(lines)
  else
    break
  end
end

-- Create a buffer for display and show it in the current window
local term_buf = api.nvim_create_buf(true, false)
api.nvim_win_set_buf(0, term_buf)
vim.bo[term_buf].scrollback = 100000

-- Open it as a terminal buffer and send the content (colors are rendered here)
local chan = api.nvim_open_term(term_buf, {})
api.nvim_chan_send(chan, table.concat(lines, "\r\n"))

-- Hide whitespace markers, spell checking, line numbers, etc.
vim.wo.list = false
vim.wo.spell = false
vim.wo.number = false
vim.wo.relativenumber = false
vim.wo.signcolumn = "no"
vim.wo.foldcolumn = "0"

vim.wo.winbar = "%#IncSearch# Output Viewer %*%=%l / %L "

-- Delete the original buffer since it is no longer needed
api.nvim_buf_delete(orig_buf, { force = true })

vim.keymap.set("n", "q", "<Cmd>qa!<CR>", { buffer = term_buf })

-- Move to the last line
vim.schedule(function()
  vim.cmd("normal! G")
end)
