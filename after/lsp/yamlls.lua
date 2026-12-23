---@type vim.lsp.Config
return {
	filetypes = {
		"yaml",
	},
	before_init = function(_, config)
		---@type table
		---@diagnostic disable-next-line: undefined-field
		local schemas = config.settings.yaml.schemas
		local patterns = schemas.kubernetes
		if type(patterns) == "string" then
			patterns = { patterns }
		elseif type(patterns) ~= "table" then
			patterns = {}
		end
		if not vim.list_contains(patterns, "kubectl-edit-*.yaml") then
			table.insert(patterns, "kubectl-edit-*.yaml")
		end
		schemas.kubernetes = patterns
	end,
	root_dir = function(bufnr, on_dir)
		-- local fname = vim.api.nvim_buf_get_name(bufnr)
		-- if fname:match(".*compose.*%.ya?ml") then
		--   return
		-- end
		local parent = vim.fs.dirname(vim.api.nvim_buf_get_name(bufnr))
		if vim.endswith(parent, "/.github/workflows") or vim.endswith(parent, "/.forgejo/workflows") or vim.endswith(parent, "/.gitea/workflows") then
			return
		end
		on_dir()
	end,
	---@module 'lspconfig'
	---@type lspconfig.settings.yamlls
	settings = {
		yaml = {
			customTags = {
				"!reference sequence",
			},
			schemaStore = {
				enable = false,
				url = "",
			},
			schemas = require("schemastore").yaml.schemas({
				extra = {
					{
						fileMatch = ".github/actions/*",
						description = "GitHub Actions - actions",
						name = "GitHub Actions - actions",
						url = "https://www.schemastore.org/github-action.json",
					},
				},
			}),
			kubernetesCRDStore = {
				enable = true,
				url = "https://schemas.fluxoperator.dev/catalog",
			},
		},
		redhat = {
			telemetry = {
				enabled = false,
			},
		},
	},
}
