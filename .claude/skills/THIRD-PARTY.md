# Third-party Claude Code skills (tracked here)

Copied into `~/.claude/skills/<name>/` and tracked in this repo, so `install.sh`
alone gives a working setup. Upstream license texts are in `licenses/`.
To update one, copy it again from the upstream repo and bump the pin below.

| Skills | Source | License | Pinned commit |
|---|---|---|---|
| caveman, caveman-commit | https://github.com/JuliusBrussee/caveman (`skills/<name>/SKILL.md`) | Apache-2.0 | `2e068f7` |
| ultracave | same repo | Apache-2.0 | `c5fea1e` (local edit: removed `disable-model-invocation`, description says default) |
| find-skills | https://github.com/vercel-labs/skills (`skills/find-skills/SKILL.md`, via `npx skills add`) | MIT | `fbf1a44` |
| self-improving-agent + 23 other playbook skills (api-designer … workflow-orchestrator) | https://github.com/zhaono1/agent-playbook (npm `@codeharbor/agent-playbook@0.4.2`, `skills/self-improving-agent/`) | MIT | 0.4.2; CLI `apb` via `npm i -g`, only the `PostToolUseFailure` hook added by hand (no `apb init`) |
| ponytail | https://github.com/DietrichGebert/ponytail (`skills/ponytail/SKILL.md`) | MIT | `96608e0` |
| rederive | https://github.com/EricJujianZou/rederive (`SKILL.md`, `scripts/`) | MIT | `f8f4629` |
| frontend-design | https://github.com/anthropics/skills (`skills/frontend-design/`, license in `frontend-design/LICENSE.txt`) | Apache-2.0 | `c82f95b` |
| humanizer | origin not recorded | MIT (stated in its README) | unknown |
| i-have-adhd | origin not recorded | MIT (stated in its frontmatter) | unknown (local edit 2026-12-21: dropped the restate-state, numbered-steps and time-estimate rules) |
| solve-challenge, ctf-ai-ml, ctf-crypto, ctf-forensics, ctf-malware, ctf-misc, ctf-osint, ctf-pwn, ctf-reverse, ctf-web, ctf-writeup | https://github.com/ljagiello/ctf-skills (`<name>/`; `ctf-similar-search` left out: needs a Tavily API key) | MIT | `4d8e6e7` |
| semgrep, codeql, sarif-parsing, variant-analysis, differential-review, sharp-edges, supply-chain-risk-auditor, yara-rule-authoring | https://github.com/trailofbits/skills (`plugins/*/skills/<name>/`) | CC-BY-SA-4.0 | `c8b8821` |

Only the skill files are used. Plugins, hooks and installers from those repos are
deliberately not installed, except `apb` (installed by `install.sh`). Not tracked:
`synced/` (claude.ai sync cache).
