-- fzf-lua overrides on top of LazyVim's editor.fzf extra
-- Uses the mise-managed fzf, fd and rg binaries directly.
-- LazyVim's editor.fzf extra already enables fzf_colors = true and binds
-- ctrl-f/ctrl-b preview scrolling and ctrl-r root/cwd toggle.

return {
  {
    "ibhagwan/fzf-lua",
    commit = "eabc3960f3b6748f4d799ab7d5774538b5150f4c",
    -- Legacy .vimrc comma shortcuts alongside LazyVim's <Space> leader mappings
    keys = {
      { ",f", LazyVim.pick("files"), desc = "Find Files (Root Dir)" },
      { ",a", LazyVim.pick("live_grep"), desc = "Grep (Root Dir)" },
      { ",g", "<cmd>FzfLua git_files<cr>", desc = "Find Files (git-files)" },
      {
        ",b",
        "<cmd>FzfLua buffers sort_mru=true sort_lastused=true<cr>",
        desc = "Buffers",
      },
    },
    opts = function(_, opts)
      local actions = require("fzf-lua.actions")

      -- AZERTY-friendly preview toggle (Ghostty keeps macos-option-as-alt = false)
      -- matching shell FZF's Ctrl-O binding
      opts.keymap = vim.tbl_deep_extend("force", opts.keymap or {}, {
        builtin = {
          ["<f2>"] = "toggle-preview",
          ["<c-o>"] = "toggle-preview",
        },
        fzf = {
          ["f2"] = "toggle-preview",
          ["ctrl-o"] = "toggle-preview",
        },
      })

      -- Include hidden dotfiles (.github/, .config/, ...) by default while
      -- keeping .git excluded; add F3/F4 toggles alongside LazyVim's alt-h/alt-i
      opts.files = vim.tbl_deep_extend("force", opts.files or {}, {
        hidden = true,
        follow = true,
        actions = {
          ["f3"] = { actions.toggle_hidden },
          ["f4"] = { actions.toggle_ignore },
        },
      })

      opts.grep = vim.tbl_deep_extend("force", opts.grep or {}, {
        hidden = true,
        actions = {
          ["f3"] = { actions.toggle_hidden },
          ["f4"] = { actions.toggle_ignore },
        },
      })

      return opts
    end,
  },
}
