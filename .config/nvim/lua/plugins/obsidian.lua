return {
  "obsidian-nvim/obsidian.nvim",
  version = "*",
  ft = "markdown",
  -- obsidian.nvim errors ("Invalid configuration") when the vault folder is missing
  cond = function() return vim.uv.fs_stat(vim.fn.expand("~/vaults/Main")) ~= nil end,
  dependencies = { "nvim-lua/plenary.nvim" },
  init = function()
    -- ![[note]] previews redraw only on save; also redraw 300 ms after typing stops
    local timer = vim.uv.new_timer()
    vim.api.nvim_create_autocmd({ "TextChanged", "TextChangedI" }, {
      pattern = "*.md",
      callback = function(ev)
        timer:start(300, 0, vim.schedule_wrap(function()
          local embed = package.loaded["obsidian.embed"]
          if embed and vim.api.nvim_buf_is_valid(ev.buf) then embed.refresh(ev.buf) end
        end))
      end,
    })
  end,
  opts = {
    workspaces = {
      { name = "Main", path = "~/vaults/Main" },
    },
    -- render-markdown draws the UI; avoid double rendering
    ui = { enable = false },
    legacy_commands = false,
    -- do not add id/aliases/tags to notes on save
    frontmatter = { enabled = false },
  },
}
