#!/bin/sh
# UserPromptSubmit: repeat the caveman and ponytail defaults every turn, so they do not fade in long sessions.
cat >/dev/null
jq -n '{hookSpecificOutput:{hookEventName:"UserPromptSubmit",additionalContext:"Caveman mode is ON (caveman skill rules) unless the user said \"stop caveman\" or \"normal mode\" earlier in this session. If this turn writes, edits, fixes, refactors or reviews code (scripts, configs, hooks included), load the ponytail skill first."}}'
exit 0
