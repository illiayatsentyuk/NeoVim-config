-- Шукає wakatime-cli: з Homebrew або той, що завантажив vim-wakatime
---@type LazySpec
return {
  "fiqryq/wakastat.nvim",
  opts = function(_, opts)
    local candidates = {
      vim.fn.exepath "wakatime-cli",
      vim.fn.expand "~/.wakatime/wakatime-cli",
      vim.fn.expand "~/.wakatime/wakatime-cli-darwin-arm64",
    }
    for _, path in ipairs(candidates) do
      if path ~= "" and vim.fn.executable(path) == 1 then
        opts.binary = path
        break
      end
    end
  end,
}
