---@type LazySpec
return {
  "nvim-neo-tree/neo-tree.nvim",
  opts = {
    filesystem = {
      filtered_items = {
        visible = true, -- показувати приховані (тьмяніше), а не ховати
        hide_dotfiles = false,
        hide_gitignored = false,
        never_show = { ".DS_Store" },
      },
    },
  },
}
