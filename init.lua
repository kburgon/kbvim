require'var_settings' -- Note: this must run first to capture the leader key
require'keymaps'

-- Experimental message/cmdline UI (Neovim 0.12+, see :help ui2); pcall in case the module moves
pcall(function() require('vim._core.ui2').enable({}) end)

-- When running inside tmux, listen on a socket named after the tmux pane
-- (/tmp/nvim-tmux-$USER/<pane id without %>.sock) so external tools such as
-- Claude Code can find this instance and open files in it.
if vim.env.TMUX and vim.env.TMUX_PANE then
	local sock_dir = '/tmp/nvim-tmux-' .. (vim.env.USER or 'user')
	local sock = sock_dir .. '/' .. (vim.env.TMUX_PANE:gsub('%%', '')) .. '.sock'

	if not vim.tbl_contains(vim.fn.serverlist(), sock) then
		vim.fn.mkdir(sock_dir, 'p', tonumber('700', 8))
		local owned_by_other = false
		if vim.uv.fs_stat(sock) then
			-- Another live Neovim in this pane (e.g. nested) keeps it; a dead socket is removed
			local ok, chan = pcall(vim.fn.sockconnect, 'pipe', sock, { rpc = true })
			if ok and chan > 0 then
				vim.fn.chanclose(chan)
				owned_by_other = true
			else
				os.remove(sock)
			end
		end
		if not owned_by_other then
			pcall(vim.fn.serverstart, sock)
		end
	end
end

-- Clone Lazy.nvim if not found
local lazypath = vim.fn.stdpath("data") .. "/lazy/lazy.nvim"
if not vim.loop.fs_stat(lazypath) then
	vim.fn.system({
		"git",
		"clone",
		"--filter=blob:none",
		"https://github.com/folke/lazy.nvim.git",
		"--branch=stable",
		lazypath
	})
end

vim.opt.rtp:prepend(lazypath)

-- Fetch all Lazy plugin configurations and compile into one plugin list
local plugin_dir = vim.fn.stdpath("config") .. "/lua/plugins"
local lazy_plugins = {}

for name, file_type in vim.fs.dir(plugin_dir) do
	if file_type == "file" and name:match("%.lua$") then
		local module_name = name:gsub("%.lua$", "")
		local module = require("plugins." .. module_name)
		table.insert(lazy_plugins, module)
	end
end

require('lazy').setup(lazy_plugins)
