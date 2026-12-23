---
name: recap
description: Sum up what the user has learned on a topic, what is weak, and what comes next
when_to_use: The user asks what they have learned on a /teach path, for a summary or a repetition before going on - e.g. "recap", "recap u-boot", "what do I know about u-boot", "summary of today", "what did I learn on u-boot today", "repeat what we did". Only for /teach paths; for the steps list use `/teach TOPIC map`.
category: Documentation & Learning
argument-hint: "[@TEACH_TOPICS@] [today]"
allowed-tools: [Bash, Read, Grep, Glob]
---

# Recap

Arguments: $ARGUMENTS

Sum up what the user has learned, so it sticks, and say what to repeat and what comes next.

Read-only: do not edit, commit or run anything.

## 1. Sources

Both arguments are optional:

| Call | Sums up |
|---|---|
| `/recap` | every topic |
| `/recap TOPIC` | the whole TOPIC |
| `/recap today` | today, every topic |
| `/recap TOPIC today` | today, TOPIC only |

- A topic: the path `.claude/agent/data/teach/TOPIC.md` and the progress file
  `PATH/.learning/teach/TOPIC.md` of the layer that has the path (`.claude/agent/layers`:
  `PRIORITY NAME PATH`).
- Every topic: the same, for each file in `.claude/agent/data/teach/`; topics without progress
  only in one line at the end.
- `today`: only the progress lines with today's date; also the conversation so far and commits
  of today in the forks (`.claude/rules/*/*.md` names them), e.g.
  `git -C REPO log --since=midnight --oneline --all`.
- No progress yet: say so and offer `/teach TOPIC`.

## 2. Answer

1. **What you know**: per step done, one or two lines: the idea, and where it is in this project
   (`file:line` or a log line). Short: a recap, not the lesson again.
2. **The whole picture**: one diagram that joins the steps done (e.g. the boot flow so far).
3. **To repeat**: steps marked `repeat` and the notes on what was unclear.
4. **Check yourself**: 3 short questions over the steps done, answers hidden until the user asks.
5. **Next**: the next step of the path: `/teach TOPIC`.

Several topics: parts 1-3 and 5 per topic, under its name; part 4 once, over all of them.
