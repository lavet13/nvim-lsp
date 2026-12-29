vim.opt.guicursor = ""

vim.opt.nu = true
vim.opt.relativenumber = true

vim.opt.tabstop = 2
vim.opt.softtabstop = 2
vim.opt.shiftwidth = 2
vim.opt.expandtab = true
vim.opt.conceallevel = 0

vim.opt.smartindent = true

vim.opt.wrap = false

vim.opt.swapfile = false
vim.opt.backup = false

if vim.fn.has("win32") == 0 then
	vim.opt.undodir = os.getenv("HOME") .. "/.vim/undodir"
end
vim.opt.undofile = true

-- Windows: `:!`, `:terminal` and `:r !` run Git Bash instead of cmd.exe
if vim.fn.has("win32") == 1 then
	local bash = require("lavet13.git-bash")
	if bash then
		vim.o.shell = '"' .. bash .. '"' -- quoted: "Program Files" has a space
		vim.o.shellcmdflag = "-c" -- how bash takes a command; cmd.exe wants "/s /c"
		vim.o.shellquote = "" -- no extra quotes around the command…
		vim.o.shellxquote = "" -- …nor around the command with its redirection
	end
end

vim.opt.hlsearch = false
vim.opt.incsearch = true

vim.opt.termguicolors = true

vim.opt.scrolloff = 8
vim.opt.signcolumn = "yes"
vim.opt.isfname:append("@-@")

vim.opt.updatetime = 50

vim.opt.colorcolumn = "80"

vim.o.ignorecase = true
vim.o.smartcase = true

vim.o.winborder = "rounded"
