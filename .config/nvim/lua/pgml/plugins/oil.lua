return {
	src = "stevearc/oil.nvim",
	init = function()
		local oil = require("oil")
		local actions = require("oil.actions")

		oil.setup({
			default_file_explorer = true,
			view_options = { show_hidden = true },
			use_default_keymaps = false,
			-- netrw-style keys; d/o/p/v/t are left to Vim so the listing can be edited in place (:w applies)
			keymaps = {
				["g?"] = actions.show_help,
				["<CR>"] = actions.select,
				["-"] = actions.parent,
				["<C-h>"] = { actions.select, opts = { horizontal = true } },
				["<C-s>"] = { actions.select, opts = { vertical = true } },
				["<C-t>"] = { actions.select, opts = { tab = true } },
				["<C-p>"] = actions.preview,
				["<C-l>"] = actions.refresh,
				["gh"] = actions.toggle_hidden,
				["s"] = actions.change_sort,
				["gx"] = actions.open_external,
				["cd"] = actions.cd,
				["%"] = {
					desc = "New file",
					callback = function()
						local dir = oil.get_current_dir() ---@type string?
						vim.ui.input({ prompt = "Enter filename: " }, function(name) ---@param name string?
							if dir and name and name ~= "" then
								vim.cmd.edit(vim.fn.fnameescape(dir .. name))
							end
						end)
					end,
				},
				["D"] = {
					desc = "Delete file/empty directory",
					callback = function()
						local dir = oil.get_current_dir()
						local entry = oil.get_cursor_entry()
						if not dir or not entry then
							return
						end
						local path = dir .. entry.name
						if vim.fn.confirm("Confirm deletion of " .. path, "&Yes\n&No", 2) ~= 1 then
							return
						end
						if vim.fn.delete(path, entry.type == "directory" and "d" or "") ~= 0 then
							vim.notify("Unable to delete " .. path, vim.log.levels.ERROR)
						end
						actions.refresh.callback()
					end,
				},
				["R"] = {
					desc = "Rename/move",
					callback = function()
						local dir = oil.get_current_dir()
						local entry = oil.get_cursor_entry()
						if not dir or not entry then
							return
						end
						local path = dir .. entry.name
						vim.ui.input({ prompt = "Moving " .. path .. " to : ", default = path, completion = "file" }, function(new_path) ---@param new_path string?
							if new_path and new_path ~= "" and new_path ~= path then
								if vim.fn.rename(path, new_path) ~= 0 then
									vim.notify("Unable to rename " .. path, vim.log.levels.ERROR)
								end
								actions.refresh.callback()
							end
						end)
					end,
				},
			},
		})
	end,
}
