-- GitHub Copilot configuration
-- Enable Copilot for YAML file types

return {
  {
    "zbirenbaum/copilot.lua",
    commit = "e32af8b7a41e3fc8f57e6735d3a75973b32bbab1",
    opts = {
      filetypes = {
        yaml = true,
        yml = true,
      },
    },
  },
}
