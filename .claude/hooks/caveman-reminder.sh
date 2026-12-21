#!/bin/sh
# UserPromptSubmit: repeat the ultracave, i-have-adhd and ponytail defaults every turn, so they do not fade in long sessions.
cat >/dev/null
jq -n '{hookSpecificOutput:{hookEventName:"UserPromptSubmit",additionalContext:"Ultracave mode is ON: if the ultracave skill is not loaded in this session, load it before replying. Hard cap: reply max 5 lines of prose, no headers, no bold, no tables, unless the user asks to explain. i-have-adhd shape: first line is the action or answer, one next action at the end. Any question to the user goes in the AskUserQuestion tool with a recommended option first, never as prose. Both stay on unless the user said \"stop caveman\" or \"normal mode\" earlier in this session. If this turn writes, edits, fixes, refactors or reviews code (scripts, configs, hooks included), load the ponytail skill first."}}'
exit 0
