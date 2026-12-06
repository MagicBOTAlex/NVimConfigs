return {
  {
    "lommix/godot.nvim",
    lazy = true,
    -- Trigger loading automatically when opening Godot files
    ft = { "gdscript", "gdscript3", "csharp" },
    config = function()
      -- godot.nvim enables the GDScript LSP unconditionally and runs setup()
      -- as soon as it is required. Stub its LSP setup so we control when it is
      -- enabled (the LSP is a TCP client for a running Godot editor).
      require("godot.lsp").setup = function() end
      require("godot").setup({
        bin = "godot-mono",
      })

      vim.lsp.enable("gdscript", false)
      local warned = false
      vim.api.nvim_create_autocmd("FileType", {
        group = vim.api.nvim_create_augroup("GodotLspGuard", { clear = true }),
        pattern = { "gdscript", "gdscript3" },
        callback = function()
          if vim.lsp.is_enabled("gdscript") then
            return
          end
          local port = tonumber(vim.env.GDScript_Port or "6005")
          local socket = vim.uv.new_tcp()
          socket:connect("127.0.0.1", port, function(err)
            socket:close()
            if err then
              if not warned then
                warned = true
                vim.notify(
                  ("Godot LSP is not running on 127.0.0.1:%d (open the project in the Godot editor)."):format(port),
                  vim.log.levels.INFO,
                  { title = "godot.nvim" }
                )
              end
              return
            end
            vim.lsp.enable("gdscript", true)
          end)
        end,
      })
    end,
  },
}
