-- Wrap long lines at word boundaries in markdown only
vim.opt_local.wrap = true
vim.opt_local.linebreak = true
-- 2-space indent and tabs in markdown, whatever other plugins set
vim.opt_local.shiftwidth = 2
vim.opt_local.softtabstop = 2
vim.opt_local.tabstop = 2
vim.opt_local.expandtab = true
-- fold by heading (za toggles a section); start with all folds open
vim.opt_local.foldmethod = "expr"
vim.opt_local.foldexpr = "v:lua.vim.treesitter.foldexpr()"
vim.opt_local.foldlevel = 99
-- journal.md opens with every entry closed
if vim.fn.expand("%:t") == "journal.md" then vim.opt_local.foldlevel = 0 end
