---@type LazySpec
return {
	"wintermute-cell/gitignore.nvim",
	keys = {
		{
			"<leader>gi",
			function()
				require("gitignore").generate({})
			end,
			desc = "Gitignore | Generate",
		},
	},
	config = function()
		require("gitignore")
	end,
}
