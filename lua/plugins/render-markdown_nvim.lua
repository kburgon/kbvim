local M = {
	'MeanderingProgrammer/render-markdown.nvim',
	dependencies = { 'nvim-treesitter/nvim-treesitter', 'nvim-tree/nvim-web-devicons' },
	ft = { 'markdown' },
}

function M.config()
	require('render-markdown').setup({
		-- In-process LSP that offers completions for checkboxes and callouts (picked up by cmp-nvim-lsp)
		completions = { lsp = { enabled = true } },
	})
end

return M
