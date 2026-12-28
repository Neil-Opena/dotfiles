#!/bin/bash

# Read JSON input from stdin
input=$(cat)

# ANSI color codes
CYAN='\033[36m'
YELLOW='\033[33m'
GREEN='\033[32m'
RED='\033[31m'
BLUE='\033[34m'
MAGENTA='\033[35m'
DIM='\033[2m'
RESET='\033[0m'

# Extract directory name
dir=$(echo "$input" | jq -r '.workspace.current_dir')
dir_name=$(basename "$dir")

# Extract model name
model_name=$(echo "$input" | jq -r '.model.display_name')

# Get git branch (skip optional locks)
git_branch=""
if [ -d "$dir/.git" ]; then
  git_branch=$(cd "$dir" && git -c core.useReplaceRefs=false rev-parse --abbrev-ref HEAD 2>/dev/null)
fi

# Get git status (skip optional locks)
git_status=""
git_status_color=""
if [ -n "$git_branch" ]; then
  # Check if working tree is clean
  if [ -z "$(cd "$dir" && git -c core.useReplaceRefs=false status --porcelain 2>/dev/null)" ]; then
    git_status="✓"
    git_status_color="$GREEN"
  else
    git_status="±"
    git_status_color="$RED"
  fi
fi

# Calculate context window percentage
usage=$(echo "$input" | jq '.context_window.current_usage')
context_pct=""
if [ "$usage" != "null" ]; then
  current=$(echo "$usage" | jq '.input_tokens + .cache_creation_input_tokens + .cache_read_input_tokens')
  size=$(echo "$input" | jq '.context_window.context_window_size')
  if [ "$current" != "null" ] && [ "$size" != "null" ] && [ "$size" -gt 0 ]; then
    pct=$((current * 100 / size))
    context_pct="${pct}%"
  fi
fi

# Build colorized status line
printf "${CYAN}%s${RESET}" "$dir_name"

if [ -n "$git_branch" ]; then
  printf "  ${YELLOW}%s${RESET} ${git_status_color}%s${RESET}" "$git_branch" "$git_status"
fi

if [ -n "$model_name" ]; then
  printf "  ${BLUE}%s${RESET}" "$model_name"
fi

if [ -n "$context_pct" ]; then
  printf "  ${MAGENTA}ctx %s${RESET}" "$context_pct"
fi

# Plan usage limits (absent on API billing and before the first response)
print_limit() {
  local label="$1" pct="$2" color="$GREEN"
  [ -z "$pct" ] && return
  if [ "$pct" -ge 80 ]; then
    color="$RED"
  elif [ "$pct" -ge 50 ]; then
    color="$YELLOW"
  fi
  printf "  ${color}%s %s%%${RESET}" "$label" "$pct"
}

print_limit "session" "$(echo "$input" | jq -r '.rate_limits.five_hour.used_percentage // empty | round')"
print_limit "week" "$(echo "$input" | jq -r '.rate_limits.seven_day.used_percentage // empty | round')"

# Second line: when each usage window resets
reset_epoch() {
  echo "$input" | jq -r --arg w "$1" '.rate_limits[$w].resets_at // empty
    | if type == "number" then floor
      elif type == "string" then (sub("\\.[0-9]+"; "") | sub("\\+00:00$"; "Z") | fromdateiso8601)
      else empty end' 2>/dev/null
}

format_reset() {
  local label="$1" epoch="$2" clock_fmt="$3" now left d h m rel clock
  [ -z "$epoch" ] && return
  now=$(date +%s)
  left=$((epoch - now))
  [ "$left" -lt 0 ] && left=0
  d=$((left / 86400)); h=$((left % 86400 / 3600)); m=$((left % 3600 / 60))
  if [ "$d" -gt 0 ]; then
    rel="${d}d ${h}h"
  elif [ "$h" -gt 0 ]; then
    rel="${h}h ${m}m"
  else
    rel="${m}m"
  fi
  clock=$(date -r "$epoch" +"$clock_fmt" | sed 's/^ *//; s/  */ /g; s/AM$/am/; s/PM$/pm/')
  printf "%s %s (%s)" "$label" "$rel" "$clock"
}

session_reset=$(format_reset "session" "$(reset_epoch five_hour)" "%l:%M%p")
week_reset=$(format_reset "week" "$(reset_epoch seven_day)" "%a %l:%M%p")

if [ -n "$session_reset" ] || [ -n "$week_reset" ]; then
  printf "\n${DIM}%s" "$session_reset"
  [ -n "$session_reset" ] && [ -n "$week_reset" ] && printf " | "
  printf "%s${RESET}" "$week_reset"
fi
