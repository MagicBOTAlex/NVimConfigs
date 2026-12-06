-- Options are automatically loaded before lazy.nvim startup
-- Default options that are always set: https://github.com/LazyVim/LazyVim/blob/main/lua/lazyvim/config/options.lua
-- Add any additional options here

-- .NET-based LSPs (roslyn-language-server, marksman) are self-contained
-- apphosts, but they still need to locate the .NET runtime. On NixOS the
-- runtime only lives in the nix store, so point DOTNET_ROOT at the real
-- binary. Invariant globalization avoids the missing-ICU crash on NixOS.
local dotnet = vim.fn.exepath("dotnet")
if dotnet ~= "" then
  local real = (vim.uv or vim.loop).fs_realpath(dotnet)
  if real then
    vim.env.DOTNET_ROOT = vim.fs.dirname(real)
  end
  vim.env.DOTNET_SYSTEM_GLOBALIZATION_INVARIANT = "1"
end
