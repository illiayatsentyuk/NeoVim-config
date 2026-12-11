---@type LazySpec
return {
  {
    dir = "~/Desktop/Projects/ascii.nvim", -- локальна копія замість завантаження
    name = "ascii.nvim",
    dependencies = { "MunifTanjim/nui.nvim" },
  },
  {
    "folke/snacks.nvim",
    dependencies = { "ascii.nvim" },
    opts = function(_, opts)
      local ascii = require "ascii"
      -- варіант 1: конкретний арт
      ---local art = ascii.art.text.neovim.ansi_shadow
      -- варіант 2: випадковий з підкатегорії
      -- local art = ascii.get_random("animals", "cats")
      -- варіант 3: зовсім випадковий
      -- local art = ascii.get_random_global()
      -- варіант 4: випадковий, але ~7 з 10 артів — про Японію
      local art = ascii.get_random_weighted { favorite = "japan", ratio = 0.7 }

      opts.dashboard = opts.dashboard or {}
      opts.dashboard.preset = opts.dashboard.preset or {}
      opts.dashboard.preset.header = table.concat(art, "\n") -- snacks чекає рядок, а не таблицю
    end,
  },
}
