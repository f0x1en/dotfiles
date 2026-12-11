#!/bin/sh
# UserPromptSubmit: repeat the caveman, i-have-adhd and ponytail defaults every turn, so they do not fade in long sessions.
cat >/dev/null
jq -n '{hookSpecificOutput:{hookEventName:"UserPromptSubmit",additionalContext:"Caveman mode is ON: if the caveman skill is not loaded in this session, load it before replying, and write every reply in caveman voice. i-have-adhd rules also apply to every reply (first line is an action, numbered steps, one next action at the end). Both stay on unless the user said \"stop caveman\" or \"normal mode\" earlier in this session. If this turn writes, edits, fixes, refactors or reviews code (scripts, configs, hooks included), load the ponytail skill first."}}'
exit 0
