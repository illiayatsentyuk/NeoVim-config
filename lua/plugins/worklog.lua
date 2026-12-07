-- Space g w: Claude генерує ворклог за змінами в поточній гілці
-- (коміти від точки відгалуження + незакомічені зміни).
-- Результат відкривається у плаваючому вікні й копіюється в буфер обміну.

-- Мова ворклогу: зміни на "Ukrainian", якщо потрібно українською
local LANGUAGE = "English"
-- Максимальний розмір diff, який відправляється в Claude (символів)
local MAX_DIFF_CHARS = 60000

local function git(args)
  local res = vim.system(vim.list_extend({ "git" }, args), { text = true }):wait()
  if res.code ~= 0 then return nil end
  return vim.trim(res.stdout or "")
end

-- Знаходить базову гілку: origin/HEAD, потім main / master / develop
local function find_base()
  local candidates = {}
  local origin_head = git { "rev-parse", "--abbrev-ref", "origin/HEAD" }
  if origin_head and origin_head ~= "" then table.insert(candidates, origin_head) end
  vim.list_extend(candidates, { "origin/main", "main", "origin/master", "master", "origin/develop", "develop" })
  for _, ref in ipairs(candidates) do
    local base = git { "merge-base", "HEAD", ref }
    if base and base ~= "" then return base, ref end
  end
  return nil, nil
end

local function show_result(text, branch)
  local buf = vim.api.nvim_create_buf(false, true)
  vim.api.nvim_buf_set_lines(buf, 0, -1, false, vim.split(text, "\n", { plain = true }))
  vim.bo[buf].filetype = "markdown"
  vim.bo[buf].bufhidden = "wipe"

  local width = math.floor(vim.o.columns * 0.7)
  local height = math.floor(vim.o.lines * 0.7)
  vim.api.nvim_open_win(buf, true, {
    relative = "editor",
    width = width,
    height = height,
    row = math.floor((vim.o.lines - height) / 2),
    col = math.floor((vim.o.columns - width) / 2),
    style = "minimal",
    border = "rounded",
    title = " Worklog: " .. branch .. " ",
    title_pos = "center",
  })
  vim.wo.wrap = true
  vim.wo.linebreak = true
  vim.keymap.set("n", "q", "<Cmd>close<CR>", { buffer = buf, nowait = true })
  vim.keymap.set("n", "<Esc>", "<Cmd>close<CR>", { buffer = buf, nowait = true })

  vim.fn.setreg("+", text)
  vim.notify("Ворклог скопійовано в буфер обміну (q — закрити)", vim.log.levels.INFO)
end

local function generate_worklog()
  if vim.fn.executable "claude" ~= 1 then
    vim.notify("Не знайдено claude у PATH", vim.log.levels.ERROR)
    return
  end
  if not git { "rev-parse", "--is-inside-work-tree" } then
    vim.notify("Це не git-репозиторій", vim.log.levels.ERROR)
    return
  end

  local branch = git { "rev-parse", "--abbrev-ref", "HEAD" } or "HEAD"
  local base, base_ref = find_base()

  local parts = {}
  if base then
    table.insert(parts, ("Branch: %s (compared to %s)"):format(branch, base_ref))
    table.insert(parts, "\n## Commits\n" .. (git { "log", "--reverse", "--format=- %ad %s%n%b", "--date=short", base .. "..HEAD" } or ""))
    table.insert(parts, "\n## Changed files\n" .. (git { "diff", "--stat", base } or ""))
    table.insert(parts, "\n## Diff\n" .. (git { "diff", base } or ""))
  else
    table.insert(parts, ("Branch: %s (base branch not found, only uncommitted changes)"):format(branch))
    table.insert(parts, "\n## Changed files\n" .. (git { "diff", "--stat", "HEAD" } or ""))
    table.insert(parts, "\n## Diff\n" .. (git { "diff", "HEAD" } or ""))
  end

  local input = table.concat(parts, "\n")
  if #input < 80 then
    vim.notify("У гілці немає змін відносно базової", vim.log.levels.WARN)
    return
  end
  if #input > MAX_DIFF_CHARS then input = input:sub(1, MAX_DIFF_CHARS) .. "\n\n[diff truncated]" end

  local prompt = ([[Write a developer worklog for the work done on this git branch, based on the commits and diff provided on stdin.
Rules:
- 3 to 5 sentences in total, never more. A single plain paragraph: no bullet points, no headings, no preamble, no closing remarks.
- Be specific and informative: name the actual features, screens, components, endpoints or bugs that were worked on, and what changed for the user or the product.
- Mention technical details only when they matter (e.g. a migration, a new API, a performance fix).
- Merge small related changes into one sentence; skip trivial changes like formatting, typos or dependency bumps unless they are the main work.
- Past tense, clear language a client can understand.
Write in %s.]]):format(LANGUAGE)

  vim.notify("Claude генерує ворклог для " .. branch .. "...", vim.log.levels.INFO)
  vim.system({ "claude", "-p", prompt }, { stdin = input, text = true }, function(res)
    vim.schedule(function()
      if res.code ~= 0 or not res.stdout or vim.trim(res.stdout) == "" then
        vim.notify("Claude не повернув ворклог: " .. (res.stderr or ""), vim.log.levels.ERROR)
        return
      end
      show_result(vim.trim(res.stdout), branch)
    end)
  end)
end

---@type LazySpec
return {
  "AstroNvim/astrocore",
  opts = {
    mappings = {
      n = {
        ["<Leader>gw"] = { generate_worklog, desc = "AI worklog for current branch" },
      },
    },
  },
}
