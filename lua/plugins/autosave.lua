-- Позначає, що зараз файл зберігає автосейв, а не ти вручну.
-- astrolsp.lua перевіряє vim.g.autosave_writing і в цей момент не форматує.
---@type LazySpec
return {
  "AstroNvim/astrocore",
  opts = {
    autocmds = {
      autosave_no_format = {
        {
          event = "User",
          pattern = "AutoSaveWritePre",
          desc = "Mark autosave write (skip formatting)",
          callback = function() vim.g.autosave_writing = true end,
        },
        {
          event = "User",
          pattern = "AutoSaveWritePost",
          desc = "Unmark autosave write",
          callback = function() vim.g.autosave_writing = false end,
        },
      },
    },
  },
}
