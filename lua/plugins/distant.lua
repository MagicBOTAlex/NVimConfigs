return {
  "chipsenkbeil/distant.nvim",
  branch = "v0.3",
  -- The Neovim plugin is useless without the `distant` CLI, and the CLI is not
  -- available via mason. Only load the plugin when it is actually installed.
  cond = function()
    return vim.fn.executable("distant") == 1
  end,
  config = function()
    require("distant"):setup()
  end,
}
