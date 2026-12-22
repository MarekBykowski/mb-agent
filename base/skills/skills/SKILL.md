---
name: skills
description: List the skills in this project
when_to_use: The user asks which skills the project has, what one of them does or how to call it.
category: Navigation
argument-hint: "[SKILL]"
allowed-tools: [Bash, Read]
---

# The skills in this project

Arguments: $ARGUMENTS

Read-only.

With a skill name: read its `.claude/skills/<name>/SKILL.md` (the name with or without the prefix)
and give in a few lines what it does, its arguments (`argument-hint`) and one example call.

Without arguments: run `mb-agent.sh list` and show one table:

| Category | Skills |
|---|---|
| Navigation | `/skills`, `/what-next` |
| Documentation & Learning | `/explain` |

Then one line: the layers in use (`mb-agent.sh config`).
