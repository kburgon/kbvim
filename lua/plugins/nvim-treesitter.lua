local function config()
	vim.api.nvim_create_autocmd('FileType', {
		-- These are Neovim filetype names (see :set filetype?), not file extensions
		pattern = {
			'cs',
			'html',
			'lua',
			'cpp', -- also .h files
			'c',
			'python',
			'go',
			'javascript',
			'typescript',
			'javascriptreact',
			'typescriptreact',
			'css',
			'scss',
			'markdown',
			'sh', -- also .bash files
			'bash',
			'zsh',
			'xml'
		},
		callback = function ()
			-- pcall: fall back to regex syntax when the parser isn't installed (:TSInstall <lang>)
			pcall(vim.treesitter.start)
		end
	})
end

return {
	'nvim-treesitter/nvim-treesitter',
	branch = 'main',
	build = ":TSUpdate",
	config = config
}
