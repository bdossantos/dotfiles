-- Pin all LazyVim-bundled plugins to the exact commits recorded in lazy-lock.json.
-- Only the commit field is set here; all other configuration comes from LazyVim defaults.
return {
  {
    "CopilotC-Nvim/CopilotChat.nvim",
    commit = "2b7da97d655416462d4d5c38d0eb1f1eacc900a2",
  }, -- latest: v4.7.4
  {
    "b0o/SchemaStore.nvim",
    commit = "33f83ce6bf28286dcad3283cca304c8104d04420",
  },
  {
    "fang2hou/blink-copilot",
    commit = "7ad8209b2f880a2840c94cdcd80ab4dc511d4f39",
  }, -- latest: v1.4.1
  {
    "Saghen/blink.cmp",
    branch = "v1",
    commit = "e0d51adba95174760e2e1454fe39543d96194118",
  }, -- latest: v1.10.2
  {
    "akinsho/bufferline.nvim",
    commit = "655133c3b4c3e5e05ec549b9f8cc2894ac6f51b3",
  }, -- latest: v4.9.1
  {
    "catppuccin/nvim",
    name = "catppuccin",
    commit = "edefef779ab08ce1a4a404713e3012b0d202bd35",
  }, -- latest: v2.0.0
  {
    "p00f/clangd_extensions.nvim",
    commit = "78c2ecd659d54972be17aa6ba2deac3c53223b80",
  },
  {
    "Civitasv/cmake-tools.nvim",
    commit = "9b6b06f80d22c16080cc2efd06c63e9fe852e609",
  },
  { "monaqa/dial.nvim", commit = "f2634758455cfa52a8acea6f142dcd6271a1bf57" }, -- latest: v0.5.1
  {
    "stevearc/dressing.nvim",
    commit = "2d7c2db2507fa3c4956142ee607431ddb2828639",
  }, -- latest: v3.1.1
  {
    "rafamadriz/friendly-snippets",
    commit = "7a1c9f7897a4eb078b157a04c7af81e5869215b1",
  },
  {
    "lewis6991/gitsigns.nvim",
    commit = "2f3c87732513b4a849e87936b9d077288167f94b",
  }, -- latest: v2.1.0
  {
    "MagicDuck/grug-far.nvim",
    commit = "91b7e58b6ffc6ddad5acb7a7c1df21257724449e",
  },
  {
    "qvalentin/helm-ls.nvim",
    commit = "20df43509b02a3ce3c6b3eee254d6e2bffa9a370",
  },
  { "folke/lazydev.nvim", commit = "ff2cbcba459b637ec3fd165a2be59b7bbaeedf0d" }, -- latest: v1.10.0
  {
    "nvim-lualine/lualine.nvim",
    commit = "221ce6b2d999187044529f49da6554a92f740a96",
  },
  {
    "iamcco/markdown-preview.nvim",
    commit = "a923f5fc5ba36a3b17e289dc35dc17f66d0548ee",
  }, -- latest: v0.0.10
  {
    "mason-org/mason-lspconfig.nvim",
    commit = "761d376b5fbe6b21f659432ffadc1205c660176c",
  }, -- latest: v2.3.0
  {
    "mason-org/mason.nvim",
    commit = "2a6940af80375532e5e9e7c1f2fc6319a1b7a69d",
  }, -- latest: v2.3.1
  { "nvim-mini/mini.ai", commit = "813d10a43d5d4eda4816e6a27eb6bf6250f75ea8" },
  {
    "nvim-mini/mini.icons",
    commit = "5d58117d176c133f4cb5585ec8cb3450881c89a0",
  },
  {
    "nvim-mini/mini.pairs",
    commit = "e332261859814c307e72458222070f84b6d6f4e8",
  },
  { "folke/noice.nvim", commit = "7bfd942445fb63089b59f97ca487d605e715f155" }, -- latest: v4.10.0
  {
    "MunifTanjim/nui.nvim",
    commit = "10fc361835c856ba4233ef5ea135b919bf3dce97",
  }, -- latest: 0.4.0
  {
    "mfussenegger/nvim-ansible",
    commit = "8bd3df762669ea31bc81d66f1afb1420cbaa939b",
  },
  {
    "mfussenegger/nvim-lint",
    commit = "232133d6aac0863e839abd81260c37da4c03f051",
  },
  {
    "neovim/nvim-lspconfig",
    commit = "6e6b6d1c762fb8c1ea0af1029c87103e65141922",
  }, -- latest: v2.13.0
  {
    "nvim-treesitter/nvim-treesitter",
    commit = "194492ac65136f5ad94e1815624cc8c2c59851c1",
  },
  {
    "nvim-treesitter/nvim-treesitter-textobjects",
    commit = "5c7b0263797dfd1bd6202f2b219f3b53a80b2187",
  },
  {
    "windwp/nvim-ts-autotag",
    commit = "dbecc3dacf47cfb6a68c444fc2243034986a61ee",
  },
  {
    "folke/persistence.nvim",
    commit = "b20b2a7887bd39c1a356980b45e03250f3dce49c",
  }, -- latest: v3.1.0
  {
    "nvim-lua/plenary.nvim",
    commit = "74b06c6c75e4eeb3108ec01852001636d85a932b",
  },
  {
    "MeanderingProgrammer/render-markdown.nvim",
    commit = "d0eec75532054052517b493f70d9e804fb40a35c",
  }, -- latest: v8.15.0
  { "folke/snacks.nvim", commit = "c3c86b1f7bd0b5da81f04d6a36b137ae50f2f44e" }, -- latest: v2.32.0
  {
    "nvim-telescope/telescope-fzf-native.nvim",
    commit = "b25b749b9db64d375d782094e2b9dce53ad53a40",
  },
  {
    "ANGkeith/telescope-terraform-doc.nvim",
    commit = "66987fac94d12704fdfd90b857f4f648e31251c9",
  },
  {
    "cappyzawa/telescope-terraform.nvim",
    commit = "072c97023797ca1a874668aaa6ae0b74425335df",
  },
  {
    "nvim-telescope/telescope.nvim",
    commit = "1e1bab730218eaf97fce743be3f56e51075928ac",
  }, -- latest: v0.2.2
  {
    "folke/todo-comments.nvim",
    commit = "31e3c38ce9b29781e4422fc0322eb0a21f4e8668",
  }, -- latest: v1.5.0
  {
    "folke/tokyonight.nvim",
    commit = "d22bc9dfa46761758f9e6a92cec6b490a78f49f8",
  }, -- latest: v4.14.1
  { "folke/trouble.nvim", commit = "2013559c707ee997a205b29fb21cdde058bb9ad7" }, -- latest: v3.7.1
  {
    "folke/ts-comments.nvim",
    commit = "a59d6092213447450191122c9346f309161504cb",
  }, -- latest: v1.5.0
  {
    "linux-cultist/venv-selector.nvim",
    commit = "cc4bb3975de8835291f9bb45889e96c6b2795fc4",
  },
  { "tpope/vim-dadbod", commit = "6d1d41da4873a445c5605f2005ad2c68c99d8770" },
  {
    "kristijanhusak/vim-dadbod-completion",
    commit = "8c65c6b02e8434e5360fc78097e489c05e899697",
  },
  {
    "kristijanhusak/vim-dadbod-ui",
    commit = "0295f0360f9f6eace055a4897e1b288ac1a6722d",
  },
  {
    "folke/which-key.nvim",
    commit = "3aab2147e74890957785941f0c1ad87d0a44c15a",
  }, -- latest: v3.17.0
  { "gbprod/yanky.nvim", commit = "edcbe0f6d693b9e7860626094f886a2d79cfe63b" }, -- latest: v2.0.0
}
