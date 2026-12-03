-- WARN: REMOVE THIS LINE TO ACTIVATE THIS FILE

-- AstroCommunity: import any community modules here
-- We import this file in `lazy_setup.lua` before the `plugins/` folder.
-- This guarantees that the specs are processed before any user plugins.

---@type LazySpec
return {
  "AstroNvim/astrocommunity",
  { import = "astrocommunity.pack.lua" },

  -- C / C++
  { import = "astrocommunity.pack.cpp" },
  { import = "astrocommunity.pack.cmake" },

  -- JS / TS / Node / React
  { import = "astrocommunity.pack.typescript" },

  -- Vue / Nuxt
  { import = "astrocommunity.pack.vue" },

  -- Веб загалом
  { import = "astrocommunity.pack.html-css" },
  { import = "astrocommunity.pack.tailwindcss" }, -- прибери, якщо не використовуєш Tailwind
  { import = "astrocommunity.pack.json" },

  -- Лінтинг і форматування
  { import = "astrocommunity.pack.eslint" },
  { import = "astrocommunity.pack.prettier" },

  -- Автозбереження
  { import = "astrocommunity.editing-support.auto-save-nvim" },

  -- Трекінг часу
  { import = "astrocommunity.media.vim-wakatime" },
  { import = "astrocommunity.bars-and-lines.wakastat" }, -- час за сьогодні в статус-барі
}
