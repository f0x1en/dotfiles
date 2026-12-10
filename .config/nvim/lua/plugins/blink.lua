-- completion: file paths (relative to the current file, e.g. ![](./ ),
-- plus obsidian.nvim's [[note]] / #tag items through its built-in LSP
return {
  "saghen/blink.cmp",
  version = "1.*", -- release tag: downloads the prebuilt fuzzy matcher
  event = "InsertEnter",
  opts = {
    keymap = { preset = "default" },
    sources = { default = { "lsp", "path", "buffer" } },
  },
}
