local M = {
	'nvim-lualine/lualine.nvim',
	dependencies = { 'nvim-tree/nvim-web-devicons' },
}

function M.config()
	require('lualine').setup {
		options = {
			component_separators = { left = '󰇙', right = '󰇙' },
			section_separators = { left = '', right = '' },
		},
		sections = {
			lualine_a = {'mode', 'searchcount', 'selectioncount'},
			lualine_b = {'branch', 'diff', 'diagnostics'},
			lualine_c = {'filename'},
			lualine_x = {'encoding', 'fileformat', 'filetype'},
			lualine_y = {'progress'},
			lualine_z = {'location'}
		},
		inactive_sections = {
			lualine_a = {},
			lualine_b = {},
			lualine_c = {'filename'},
			lualine_x = {'location'},
			lualine_y = {},
			lualine_z = {}
		},
		tabline = {
			lualine_a = {
				{ 'buffers', mode = 4 } -- 4: buffer number + name
			},
			lualine_z = {'tabs'}
		},
		winbar = {},
		inactive_winbar = {},
		extensions = {}
	}
end

return M
