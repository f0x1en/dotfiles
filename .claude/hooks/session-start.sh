#!/bin/sh
# SessionStart: if a handoff note exists, tell Claude (not dump it).
ctx=""
cwd=$(jq -r '.cwd // empty' 2>/dev/null); [ -n "$cwd" ] || cwd="$PWD"
f=$("$HOME/.claude/hooks/handoff-path.sh" "$cwd")
if [ -f "$f" ]; then
  age=$(( ( $(date +%s) - $(stat -c %Y "$f") ) / 3600 ))
  if [ "$age" -ge 48 ]; then when="$((age/24)) days ago"; else when="${age}h ago"; fi
  ctx="A handoff note exists for this project (saved $when): $f. In your first reply, say so in one line and suggest /where-am-i. Do not read or summarize it unless asked."
fi
[ -n "$ctx" ] || exit 0
jq -n --arg c "$ctx" '{hookSpecificOutput:{hookEventName:"SessionStart",additionalContext:$c}}'
exit 0
