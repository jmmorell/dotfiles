#!/bin/bash
# Status line: path, git branch (+ahead/behind), model, effort, context used,
# 5-hour and 7-day limits (red from 80%), estimated session cost.
# Basic 16-colour ANSI only (readable on TERM=linux and light themes).
export LC_NUMERIC=C  # jq prints decimals with a point
input=$(cat)
cwd=$(echo "$input" | jq -r '.workspace.current_dir // .cwd // empty')
model=$(echo "$input" | jq -r '.model.display_name // empty')
used=$(echo "$input" | jq -r '.context_window.used_percentage // empty')
effort=$(echo "$input" | jq -r '.effort.level // empty')
h5=$(echo "$input" | jq -r '.rate_limits.five_hour.used_percentage // empty')
h5_reset=$(echo "$input" | jq -r '.rate_limits.five_hour.resets_at // empty')
d7=$(echo "$input" | jq -r '.rate_limits.seven_day.used_percentage // empty')
cost=$(echo "$input" | jq -r '.cost.total_cost_usd // empty')

path=${cwd/#$HOME/\~}

branch=""
ab=""
if [ -n "$cwd" ] && git -C "$cwd" --no-optional-locks rev-parse --git-dir >/dev/null 2>&1; then
  branch=$(git -C "$cwd" --no-optional-locks symbolic-ref --short -q HEAD 2>/dev/null \
    || git -C "$cwd" --no-optional-locks rev-parse --short HEAD 2>/dev/null)
  if git -C "$cwd" --no-optional-locks diff --quiet 2>/dev/null; then :; else branch="$branch*"; fi
  if git -C "$cwd" --no-optional-locks diff --cached --quiet 2>/dev/null; then :; else branch="$branch+"; fi
  counts=$(git -C "$cwd" --no-optional-locks rev-list --left-right --count '@{upstream}...HEAD' 2>/dev/null)
  if [ -n "$counts" ]; then
    behind=${counts%%[[:space:]]*}
    ahead=${counts##*[[:space:]]}
    [ "$ahead" -gt 0 ] && ab="${ab}↑$ahead"
    [ "$behind" -gt 0 ] && ab="${ab}↓$behind"
  fi
fi

# pct <percentage>: red from 80%
pct() {
  local n
  n=$(printf '%.0f' "$1")
  if [ "$n" -ge 80 ]; then printf '\033[31m%s%%\033[0m' "$n"; else printf '%s%%' "$n"; fi
}

# resets_at is in epoch seconds
[[ $h5_reset =~ ^[0-9]+$ ]] && h5_reset=" → $(date -d "@$h5_reset" +%H:%M 2>/dev/null || date -r "$h5_reset" +%H:%M)" || h5_reset=""

sep=$' \033[90m│\033[0m '

printf '\033[34m%s\033[0m' "$path"
[ -n "$branch" ] && printf ' \033[35m[%s%s]\033[0m' "$branch" "$ab"
[ -n "$model" ] && printf '%s%s' "$sep" "$model"
[ -n "$effort" ] && printf ' %s' "$effort"
[ -n "$used" ] && printf '%sctx: %s' "$sep" "$(pct "$used")"
[ -n "$h5" ] && printf '%slim 5h: %s%s' "$sep" "$(pct "$h5")" "$h5_reset"
[ -n "$d7" ] && printf '%slim 7d: %s' "$sep" "$(pct "$d7")"
[ -n "$cost" ] && printf '%scost: ~$%.2f' "$sep" "$cost"
printf '\n'
