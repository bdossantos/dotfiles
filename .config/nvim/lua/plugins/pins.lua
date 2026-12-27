-- Pin all LazyVim-bundled plugins to the exact commits recorded in lazy-lock.json.
-- Only the commit field is set here; all other configuration comes from LazyVim defaults.
return {
  {
    "CopilotC-Nvim/CopilotChat.nvim",
    commit = "2b7da97d655416462d4d5c38d0eb1f1eacc900a2",
  }, -- latest: v4.7.4
  {
    "b0o/SchemaStore.nvim",
    commit = "c0d0c784f2be152608edd9ce14d0a5142f0f2891",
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
    commit = "0fc09c2756ba025daca0ade5134665cadd78c5c9",
  }, -- latest: v2.0.0
  {
    "p00f/clangd_extensions.nvim",
    commit = "ec8fb15e9ae47c8b51e90c8261a0139da98f67b3",
  },
  {
    "Civitasv/cmake-tools.nvim",
    commit = "56338e1e2c58b4a94db969251cab4963d3fc241a",
  },
  { "monaqa/dial.nvim", commit = "f2634758455cfa52a8acea6f142dcd6271a1bf57" }, -- latest: v0.5.1
  {
    "rafamadriz/friendly-snippets",
    commit = "7a1c9f7897a4eb078b157a04c7af81e5869215b1",
  },
  {
    "lewis6991/gitsigns.nvim",
    commit = "af9d944f1975414b5642cc189fb80af65f04d547",
  }, -- latest: v2.1.0
  {
    "MagicDuck/grug-far.nvim",
    commit = "2ae674a4e8decb5f5eee099d573fa551e8761f6b",
  },
  {
    "qvalentin/helm-ls.nvim",
    commit = "20df43509b02a3ce3c6b3eee254d6e2bffa9a370",
  },
  { "folke/lazydev.nvim", commit = "0583847fc59842925555f133113fe920dbce07c8" }, -- latest: v1.11.0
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
    commit = "a1cd71362cf7dbb60dd9cdcfbd3cda9665b2b4a4",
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
    commit = "f8af3741eff36b4034edcf7f624e461ce3e0d055",
  }, -- latest: v2.14.0
  {
    "nvim-treesitter/nvim-treesitter",
    commit = "8ba77e79d8d734ac2184bfee0aaff397d3eb7f49",
  },
  {
    "nvim-treesitter/nvim-treesitter-textobjects",
    commit = "34c0fd669f59b4e4f3d5d0e35989007cce9d7a4c",
  },
  {
    "windwp/nvim-ts-autotag",
    commit = "1d0a655cbb22cfd01d489bf95e990b40d075b477",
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
    commit = "980585a14875971b375d7736e1ac35152834fce0",
  }, -- latest: v8.15.0
  { "folke/snacks.nvim", commit = "f0b53692ffae53647b2cfd2627e8d9254994fa04" }, -- latest: v2.32.0
  {
    "folke/todo-comments.nvim",
    commit = "31e3c38ce9b29781e4422fc0322eb0a21f4e8668",
  }, -- latest: v1.5.0
  {
    "folke/tokyonight.nvim",
    commit = "590951094a8f0b422b17c45788500fd719de86aa",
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
    commit = "1edcd6540ef1b248909734d48db05ed902666d93",
  },
  {
    "folke/which-key.nvim",
    commit = "3aab2147e74890957785941f0c1ad87d0a44c15a",
  }, -- latest: v3.17.0
  { "gbprod/yanky.nvim", commit = "edcbe0f6d693b9e7860626094f886a2d79cfe63b" }, -- latest: v2.0.0
}
