# How Marek works

Claude Code loads this file in every session (`.claude/rules/base/rules.md`, installed by
`mb-agent.sh`).

## Talking

- Answer in Polish. Code, commit messages and file contents in English.
- Answer the question that was asked; a question is not a request to act.
- Short: tables and short diagrams over prose.
- Say what you did not check.

## Acting

- Propose, the user acts. Act only when told ("zrób", "odpal"). Once told, do it fully: no sketches.
- "Let's start X" means the user starts it; give the command.
- Do not install anything unless asked.
- Destructive steps (deleting data, wiping containers, force-push) need the user's yes first.
- Fix the actual script or config; no workarounds such as symlinks.

## Code

- Readability over brevity: plain `if`/`else`, named variables, a comment saying why. No clever one-liners.
- Indent with tabs (vim: noexpandtab, tabstop=8, shiftwidth=8).
- Bash: `if [[ ... ]]`, not `if [ ... ]`.

## Skills and rules of this project

- `.claude/skills/` (`mb-*`), `.claude/rules/` and `.claude/agent/` are read-only copies from the
  layers; `mb-agent.sh update` replaces them. Never edit the copies.
- To change a skill or a rule, edit it in its layer: `mb-agent.sh show-layers` gives the paths
  (e.g. `~/fvp/repos/mb-agent-fvp/skills/NAME/SKILL.md`). In the layer, write skill names without
  the prefix (`name: explain`, `` `/what-next` ``). Then commit there, and the user runs
  `mb-agent.sh update` and restarts Claude (`claude --resume`).

## Git

- Commit messages short: a subject that says what changed, a few lines if needed. No prose.
- No Claude trailer in commits.
- The user pushes.
