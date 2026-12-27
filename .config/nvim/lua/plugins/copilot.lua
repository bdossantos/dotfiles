-- GitHub Copilot configuration
-- Enable Copilot for YAML file types

return {
  {
    "zbirenbaum/copilot.lua",
    commit = "7eb62241188f9145a7e39fe8d1624c8c68c5bcda",
    opts = {
      filetypes = {
        yaml = true,
        yml = true,
      },
    },
  },
}
