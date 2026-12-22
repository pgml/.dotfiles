return {
	src = "saghen/blink.cmp",
	version = vim.version.range("1.*"),
	init = function()
		require("blink.cmp").setup({
			-- No completion inside comments (treesitter or regex syntax).
			enabled = function()
				local row, col = unpack(vim.api.nvim_win_get_cursor(0))
				col = math.min(col, #vim.api.nvim_get_current_line())
				for _, id in ipairs(vim.fn.synstack(row, col)) do
					if vim.fn.synIDattr(vim.fn.synIDtrans(id), "name") == "Comment" then
						return false
					end
				end
				return not vim.tbl_contains(vim.treesitter.get_captures_at_cursor(0), "comment")
			end,
			keymap = {
				preset = "default",
				["<CR>"] = { "select_and_accept", "fallback" },
				["<Tab>"] = { "select_next", "snippet_forward", "fallback" },
				["<S-Tab>"] = { "select_prev", "snippet_backward", "fallback" },
				["<C-k>"] = false,
			},
			completion = {
				list = { selection = { preselect = true, auto_insert = false } },
				accept = { auto_brackets = { enabled = false } },
				documentation = { auto_show = true, auto_show_delay_ms = 0 },
				menu = {
					draw = {
						treesitter = { "lsp" },
						columns = { { "label", "label_description", gap = 1 }, { "kind_icon" } },
						components = { label = { width = { fill = true, max = 50 } } },
					},
				},
			},
			signature = { enabled = true },
			sources = {
				default = { "lsp", "path" },
				providers = {
					lsp = { fallbacks = {} },
					path = { fallbacks = {} },
				},
			},
			cmdline = { enabled = false },
			appearance = {
				kind_icons = {
					Text = "󰉿",
					Method = "󰆧",
					Function = "󰊕",
					Constructor = "",
					Field = "󰜢",
					Variable = "󰀫",
					Class = "󰠱",
					Interface = "",
					Module = "",
					Property = "󰜢",
					Unit = "󰑭",
					Value = "󰎠",
					Enum = "",
					Keyword = "󰌋",
					Snippet = "",
					Color = "󰏘",
					File = "󰈙",
					Reference = "󰈇",
					Folder = "󰉋",
					EnumMember = "",
					Constant = "󰏿",
					Struct = "󰙅",
					Event = "",
					Operator = "󰆕",
					TypeParameter = "",
				},
			},
		})
	end,
}
