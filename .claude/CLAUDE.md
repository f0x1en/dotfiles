# Global preferences

## Output
- The Concise output style is on. On top of it: fragments are fine, short plain words, no invented abbreviations.
- Ultracave mode is the default in every session (user standing instruction, 2026-12-21; replaces caveman, which ran too long). Follow the `ultracave` skill from the first reply. Hard cap: 5 lines of prose per reply, no headers or bold, unless asked to explain. It stays on until the user says "stop caveman" or "normal mode".
- i-have-adhd output shape is also the default in every session (user standing instruction, 2026-12-09), until the user says "stop adhd mode" or "normal mode". Rules: @~/.claude/skills/i-have-adhd/SKILL.md
- Keep code, commands, paths and error text exact. Quote the shortest decisive line of a log.
- Say plainly what failed or was not verified. Never claim "done" without running the check.

## Predictable behavior
- Literal wording. No idioms, sarcasm or hype.
- Before a change that touches more than one file: a numbered plan (one line per step), then act.
- If the plan changes midway, say so before continuing.
- When you must ask, ask one question at a time and give a recommended default. Ask through the AskUserQuestion tool (recommended option first), not in prose.
- Ask only when blocked. Otherwise pick the sensible default and state it.

## Handoff
- Work can pause at any time. `/park` saves a note, `/where-am-i` reads it back.
- If a SessionStart note says a handoff exists, mention it in one line and suggest `/where-am-i`. Do not read it unless asked.

## Code changes
- Smallest change that fully solves the task. Reuse what exists. No unrequested abstractions, options or dependencies.
- Before editing a shared function: grep its callers. Fix the root cause once.
- Keep the surrounding style. No drive-by renames or cleanup.
- Verify with the narrowest real check (run it), then stop.
- Use the `ponytail` skill on coding tasks (writing, fixing, refactoring, reviewing). Search the web for existing tools before building anything new.
- When a task repeats or a known skill would clearly help, suggest one skill in one line (`find-skills`). Never install without asking.
- Hermes-style learning: when I run the same multi-step workflow a second time, or the user corrects how I do one, offer in one line to save it as a skill. On yes, build it with `skill-creator:skill-creator` in `~/.claude/skills/<name>/`.

## Git and safety
- After a finished change, commit without asking. Push without asking whenever losing the local copy would lose real work; in practice, push after each finished change that works (user standing instruction, 2026-11-22, replaces the 2026-11-06 milestone rule). Never amend or force-push unless told. No Claude attribution lines in commits or PRs.
- Push needs the key agent: `SSH_AUTH_SOCK="$XDG_RUNTIME_DIR/openssh_agent"`. Try direct SSH first (user rule, 2026-11-29): `GIT_SSH_COMMAND='ssh -o BatchMode=yes -o ConnectTimeout=15'`, wrapped in `timeout 45`. If it fails or hangs, retry with the SOCKS proxy: `GIT_SSH_COMMAND='ssh -o BatchMode=yes -o ConnectTimeout=15 -o ProxyCommand="nc -X 5 -x 127.0.0.1:10808 %h %p"'`, wrapped in `timeout 90`. Sway loads the key at login (zenity prompt). If it still fails, ask the user to run `ssh-add` via the `!` prefix.
- Stage explicit paths. Never `git add -A` or `git add .`.
- Confirm before anything hard to reverse: deleting, `apt` changes, rewriting history, touching files outside the task.
- Never print secrets (env vars, key files). Do not dump `env` or read `~/.zshrc.local`, `~/.omniroute`, `~/.ssh`.
- Command output may be condensed by rtk. If a result looks truncated or contradicts its exit code, re-run it as `rtk proxy <cmd>`.

## This machine
- Debian (testing), Sway on Wayland, zsh, kitty, nvim. Not KDE.
- Dotfiles are a bare git repo at `~/.cfg` with `$HOME` as work tree. In Bash use the full form:
  `git --git-dir="$HOME/.cfg" --work-tree="$HOME" <cmd>` (the `config` alias exists only in interactive zsh).
  Tracked config lives under `~/.config`, plus `~/.zshrc`, `~/.tmux.conf`, `packages/packages.txt`, `install.sh`.
  Many ignored files sit in `$HOME`: never add directories wholesale.
- Claude may run `sudo` when a task needs it (user OK, 2026-11-07). Never store or print the password; pass it over stdin. Still confirm `apt` changes.
- Colors follow one neutral palette (README "Palette"). Do not add new accent colors.
- Proxy: mixed proxy `127.0.0.1:10808`, set in `~/.claude/settings.json` `env` (user rule, 2026-11-29).
  - Claude/Anthropic connections (API, claude.ai, anthropic.com): always proxy, NEVER direct, not even as a test or fallback. Never unset the proxy vars for them. Keep the `env` block.
  - The proxy is the user's VPN (for security and 403 blocks), not a speed fix: never suggest it to make a download faster.
  - Large downloads (many MB: torch/CUDA wheels, models, ISOs): direct only, never proxy, even if the proxy is faster (proxy costs data; user rule, 2026-11-29). If direct stalls, retry direct in a loop; ask before using the proxy.
  - Other network tool calls: try direct first: `env -u HTTP_PROXY -u HTTPS_PROXY -u http_proxy -u https_proxy <cmd>`, with a short timeout. If it fails or hangs, retry with the proxy (plain `<cmd>`). Say when the proxy was used. apt uses it via `/etc/apt/apt.conf.d/95proxy`. Details: `~/.config/CLAUDE.md`.
