#!/usr/bin/env luajit
-- Usage: git-status.lua <folder>   Prints a status line badge "<branch ±changed ↑ahead ↓behind" for the git repository
-- of the folder (nothing outside one), for the status line of tmux: a left-pointing arrow cap and a dark body.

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

-- The status bar's background color, for the notch that ends the badge.
local bar = io.popen("tmux show -gv status-style 2>/dev/null"):read("*a"):match("bg=([^,%s]+)") or "default"

if branch then
  io.write("#[fg=#504945,bg=" .. bar .. "]#[bg=#504945,fg=#ebdbb2]  ", branch, changed > 0 and " ±" .. changed or "", ahead > 0 and " ↑" .. ahead or "", behind > 0 and " ↓" .. behind or "", " #[fg=" .. bar .. ",bg=#504945]#[default]")
end
