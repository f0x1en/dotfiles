# Third-party Claude Code skills (not tracked here)

Copied as plain `SKILL.md` prompt files into `~/.claude/skills/<name>/SKILL.md`.
Re-install by copying from the upstream repo at the pinned commit.

| Skills | Source | License | Pinned commit |
|---|---|---|---|
| caveman, caveman-commit | https://github.com/JuliusBrussee/caveman (`skills/<name>/SKILL.md`) | Apache-2.0 | `2e068f7` |
| ultracave | same repo | Apache-2.0 | `c5fea1e` (local edit: removed `disable-model-invocation`, description says default) |
| find-skills | https://github.com/vercel-labs/skills (`skills/find-skills/SKILL.md`, via `npx skills add`) | MIT | 2026-12-21 |
| self-improving-agent + 23 other playbook skills (api-designer … workflow-orchestrator) | https://github.com/zhaono1/agent-playbook (npm `@codeharbor/agent-playbook@0.4.2`, `skills/self-improving-agent/`) | MIT | 0.4.2; CLI `apb` via `npm i -g`, only the `PostToolUseFailure` hook added by hand (no `apb init`) |
| ponytail | https://github.com/DietrichGebert/ponytail (`skills/ponytail/SKILL.md`) | MIT | `96608e0` |

Only the skill prompt files are used. Plugins, hooks and installers from those
repos are deliberately not installed.
