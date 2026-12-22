---@type LazySpec
return {
	"rachartier/tiny-code-action.nvim",
	init = function()
		local map = vim.keymap.set
		local autocmd = vim.api.nvim_create_autocmd
		local exclude_lsps = require("configs.lsp.autocmds").exclude_lsps

		autocmd("LspAttach", {
			callback = function(args)
				local bufnr = args.buf
				local client = vim.lsp.get_client_by_id(args.data.client_id)
				if not client or exclude_lsps[client.name] then
					return
				end

				map("n", "gra", require("tiny-code-action").code_action, { desc = "LSP | Code Action", buffer = bufnr })
			end,
		})

		autocmd("User", {
			pattern = { "TinyCodeActionWindowEnterMain", "TinyCodeActionWindowEnterPreview" },
			callback = function(args)
				local ok, render_markdown = pcall(require, "render-markdown")
				if ok then
					render_markdown.render({
						buf = args.buf,
						force = true,
					})
				end
			end,
		})
	end,
	opts = {
		backend = "vim", ---@type "vim" | "delta" | "difftastic" | "diffsofancy"
		picker = {
			"buffer",
			opts = {
				hotkeys = true,
				custom_keys = {
					{ key = "o", pattern = "[oO]rganize [iI]mport.*" },
					{ key = "i", pattern = "[aA]dd [iI]mport.*" },
				},
			},
		},
	},
	dependencies = {
		{
			"MeanderingProgrammer/render-markdown.nvim",
			optional = true,
		},
	},
}
