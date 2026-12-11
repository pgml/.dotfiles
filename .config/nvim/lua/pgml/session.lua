local session_dir = vim.fn.stdpath("state") .. "/sessions"
local session_file = nil
local read_stdin = false

vim.opt.sessionoptions = { "buffers", "curdir", "folds", "tabpages", "winsize" }

local function session_root()
	if read_stdin then
		return nil
	end

	local argc = vim.fn.argc()
	if argc == 0 then
		return vim.fn.getcwd()
	end

	local arg = vim.fn.argv(0):gsub("^oil://", "") ---@type string
	if argc == 1 and vim.fn.isdirectory(arg) == 1 then
		return vim.fn.fnamemodify(arg, ":p")
	end

	return nil
end

local function path_for(root)
	local name = root:gsub("/+$", ""):gsub("/", "%%")
	return session_dir .. "/" .. name .. ".vim"
end

-- oil takes over a directory argument (already renamed to oil:// here) and fills it
-- asynchronously, racing the session restore. When that directory has a session,
-- start in it with no arguments and an unnamed buffer instead, like plain `nvim`.
local dir_arg = vim.fn.argc() == 1 and vim.fn.argv(0):gsub("^oil://", "") or "" ---@type string
if vim.fn.isdirectory(dir_arg) == 1 and vim.fn.filereadable(path_for(vim.fn.fnamemodify(dir_arg, ":p"))) == 1 then
	vim.cmd.cd(vim.fn.fnameescape(dir_arg))
	vim.cmd("%argdelete")
	vim.cmd("silent 0file")
end

local function save()
	pcall(vim.cmd, "wshada")

	if not session_file then
		return
	end

	vim.fn.mkdir(session_dir, "p")
	pcall(vim.cmd, "mksession! " .. vim.fn.fnameescape(session_file))
end

local function remove_stale_buffers()
	for _, buf in ipairs(vim.api.nvim_list_bufs()) do
		local name = vim.api.nvim_buf_get_name(buf)
		local stale = name:match("^oil://") ~= nil
			or (name ~= ""
				and vim.bo[buf].buftype == ""
				and (vim.fn.isdirectory(name) == 1 or vim.fn.filereadable(name) == 0))

		if stale and not vim.bo[buf].modified then
			pcall(vim.api.nvim_buf_delete, buf, { force = true })
		end
	end
end

local group = vim.api.nvim_create_augroup("pgml_session", { clear = true })

vim.api.nvim_create_autocmd("StdinReadPre", {
	group = group,
	callback = function()
		read_stdin = true
	end,
})

vim.api.nvim_create_autocmd("VimEnter", {
	group = group,
	nested = true,
	callback = function()
		local root = session_root()
		if not root then
			return
		end

		local file = path_for(root)
		if vim.fn.filereadable(file) == 1 then
			vim.cmd("silent! source " .. vim.fn.fnameescape(file))
			remove_stale_buffers()
		end

		session_file = file
	end,
})

vim.api.nvim_create_autocmd({ "BufEnter", "BufLeave", "CursorHold", "FocusLost", "VimLeavePre" }, {
	group = group,
	callback = save,
})

vim.api.nvim_create_autocmd("BufReadPost", {
	group = group,
	callback = function(args)
		local mark = vim.api.nvim_buf_get_mark(args.buf, '"')
		if mark[1] > 0 and mark[1] <= vim.api.nvim_buf_line_count(args.buf) then
			pcall(vim.api.nvim_win_set_cursor, 0, mark)
		end
	end,
})
