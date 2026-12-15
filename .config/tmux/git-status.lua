#!/usr/bin/env luajit
-- Usage: git-status.lua <folder>   Prints "⎇ branch ±changed ↑ahead ↓behind" for the git repository of the folder
-- (nothing outside one), for the status line of tmux.

local handle = io.popen("git -C '" .. (arg[1] or "."):gsub("'", "'\\''") .. "' status --porcelain=2 --branch 2>/dev/null")
if not handle then return end

local branch, ahead, behind, changed = nil, 0, 0, 0
for line in handle:lines() do
  local head = line:match("^# branch%.head (.+)$")
  local plus, minus = line:match("^# branch%.ab %+(%d+) %-(%d+)$")
  if head then branch = head
  elseif plus then ahead, behind = tonumber(plus), tonumber(minus)
  elseif line:match("^[12u?]") then changed = changed + 1 end
end
handle:close()

if branch then
  io.write(" ⎇ ", branch, changed > 0 and " ±" .. changed or "", ahead > 0 and " ↑" .. ahead or "", behind > 0 and " ↓" .. behind or "", " ")
end
