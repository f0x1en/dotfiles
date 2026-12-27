return {
  {
    "mikesmithgh/kitty-scrollback.nvim",
    lazy = true,
    cmd = { "KittyScrollbackGenerateKittens", "KittyScrollbackCheckHealth", "KittyScrollbackGenerateCommandLineEditing" },
    event = { "User KittyScrollbackLaunch" },
    config = function()
      require("kitty-scrollback").setup()
      -- Only loaded in the scrollback view: plain y/Y copy to the clipboard, no leader
      vim.keymap.set({ "n", "x" }, "y", '"+y')
      vim.keymap.set("n", "Y", '"+y$')
      vim.keymap.set("x", "Y", '"+Y')
    end,
  },
}
