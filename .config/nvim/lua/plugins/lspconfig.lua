-- SUPPORTED LANGUAGES: https://github.com/neovim/nvim-lspconfig/blob/master/doc/server_configurations.md

local LANGUAGE_SERVERS = {
	"cssls",
	"dockerls",
	"gopls",
	"html",
	"jsonls",
	"lua_ls",
	"pyright",
	"ruff",
	"rubocop",
	"ruby_lsp",
	"tailwindcss",
	"ts_ls",
	"vue_ls",
	"yamlls",
}

local M = {
	"neovim/nvim-lspconfig",
	dependencies = {
		"nvim-treesitter/nvim-treesitter",
	},
	event = "BufReadPost",
}

function M.config()
	local lsp = require("lspconfig")

	for _, server in ipairs(LANGUAGE_SERVERS) do
		vim.lsp.config(
			server,
			{
				capabilities = capabilities,
			}
		)
	end

	vim.lsp.config(
		"cssls",
		{
			settings = {
				css = {
					lint = {
						-- Tailwind adds at-rules such as @theme and @plugin
						unknownAtRules = "ignore",
					},
				},
			},
		}
	)

	vim.lsp.config(
		"lua_ls",
		{
			settings = {
				Lua = {
					completion = {
						callSnippet = "Replace",
					},
				},
			},
		}
	)

	vim.lsp.config(
		"pyright",
		{
			capabilities = capabilities,
			settings = {
				pyright = {
					-- Ruff sorts imports
					disableOrganizeImports = true,
				},
			},
		}
	)

	vim.lsp.config(
		"ts_ls",
		{
			capabilities = capabilities,
			filetypes = { "typescript", "vue" },
			on_attach = function()
				vim.lsp.enable({"vue_ls"})
			end,
			init_options = {
				plugins = {
					{
						name = "@vue/typescript-plugin",
						location = vim.fn.expand("$MASON/packages")
							.. "/vue-language-server"
							.. "/node_modules/@vue/language-server",
						languages = { "typescript", "vue" },
					},
				},
			},
		}
	)

	vim.lsp.enable(LANGUAGE_SERVERS)

	vim.keymap.set(
		"n",
		"K",
			function()
				vim.lsp.buf.hover()
			end,
		{ desc = "LSP: Hover" }
	)
end

return M
