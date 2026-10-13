local M = {
	"nvim-lualine/lualine.nvim",
	event = { "VeryLazy" },
	main = "lualine",
	opts = {
		sections = {
			lualine_a = {
				{
					"mode",
					fmt = function(mode)
						local icons = {
							NORMAL = "",
							INSERT = "󰏫",
							VISUAL = "󰈈",
							["V-LINE"] = "󰈈",
							["V-BLOCK"] = "󰈈󰒅",
							SELECT = "󰒉",
							["S-LINE"] = "󰒉",
							["S-BLOCK"] = "󰒉󰒅",
							REPLACE = "󰓡",
							["V-REPLACE"] = "󰈈󰓡",
							COMMAND = "",
							EX = "",
							TERMINAL = "",
						}
						return icons[mode] or mode:sub(1, 1)
					end,
				},
			},
			lualine_b = { "branch" },
			lualine_c = {
				{
					"vim.fn.expand('%:~:.')",
					cond = function()
						return vim.bo.buftype == "" and vim.api.nvim_buf_get_name(0) ~= ""
					end,
				},
			},
			lualine_x = {},
			lualine_y = {},
			lualine_z = {
				function()
					return require("pinned_pane").is_pinned() and "󰐃" or ""
				end,
				function()
					return vim.wo.winfixbuf and '' or ''
				end,
			},
		},
		inactive_sections = {
			lualine_c = { "filename" },
			lualine_x = {
				function()
					return require("pinned_pane").is_pinned() and "󰐃" or ""
				end,
				"location",
			},
		},
	},
}

return M
