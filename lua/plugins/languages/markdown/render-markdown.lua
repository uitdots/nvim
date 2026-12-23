local ft = {
	"Avante",
	"AvanteInput",
	"codecompanion",
	"codecompanion_chat_input",
	"markdown",
	"vimwiki",
}

---@type LazySpec
return {
	"MeanderingProgrammer/render-markdown.nvim",
	ft = ft,
	cmd = "RenderMarkdown",
	init = function()
		vim.treesitter.language.register("markdown", "vimwiki")
	end,
	---@module 'render-markdown'
	---@type render.md.UserConfig
	opts = {
		enabled = false,
		preset = "obsidian",
		pipe_table = {
			preset = "round",
		},
		completions = {
			blink = {
				enabled = true,
			},
			lsp = {
				enabled = true,
			},
		},
		anti_conceal = {
			enabled = true,
			disabled_modes = { "n", "v" },
		},
		win_options = {
			concealcursor = {
				rendered = "nv",
			},
		},
	},
	keys = {
		{
			"<leader>wv",
			"<cmd>RenderMarkdown buf_toggle<cr>",
			desc = "Render Markdown | Toggle (local)",
			ft = ft,
			silent = true,
		},
		{
			"<leader>wV",
			"<cmd>RenderMarkdown toggle<cr>",
			desc = "Render Markdown | Toggle",
			ft = ft,
			silent = true,
		},
	},
	dependencies = {
		"nvim-treesitter/nvim-treesitter",
		"nvim-tree/nvim-web-devicons",
	},
}
