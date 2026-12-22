---
name: teach
description: Teach a topic step by step along a learning path, with an exercise and a check question, and record the progress
when_to_use: The user wants to learn a topic in order, continue a lesson, or do the next step - e.g. "teach u-boot", "next lesson", "continue u-boot", "teach u-boot 3". For one quick question use `/explain` instead.
category: Documentation & Learning
argument-hint: "@TEACH_TOPICS@ [STEP]"
allowed-tools: [Bash, Read, Grep, Glob, Edit, Write]
---

# Teach

Arguments: $ARGUMENTS

Run one lesson of a learning path: the next step the user has not done (or the step given), taught
on this project's real code, with an exercise and a check question. Then record the result.

The only file this skill writes is the progress file in the layer repo (step 1). Everything else is
read-only: do not build, run or edit anything else. The exercise is for the user to do.

## 1. Find the path and the progress

- The path: `.claude/agent/data/teach/TOPIC.md` (steps: goal, where, exercise, check question).
  No topic or no such file: list the topics in `.claude/agent/data/teach/` (one line each: the
  topic and the title of its file) and stop.
- The layer that has the path: `.claude/agent/layers` lists `PRIORITY NAME PATH`; the layer whose
  `PATH/data/teach/TOPIC.md` exists (the highest PRIORITY if several).
- The progress file: `PATH/progress/TOPIC.md` in that layer repo (e.g.
  `~/fvp/repos/mb-agent-fvp/progress/u-boot.md`). Not the copy in `.claude/`: `mb-agent.sh update`
  does not touch `progress/`, and the user commits it there. Missing: create it with the header
  from the template at the end.

## 2. Pick the step

- A step number in the arguments: that step.
- Else: the first step in the path not marked `done` in the progress file. A step marked `repeat`
  comes first.
- All done: say so, and offer `/recap TOPIC`.

## 3. The lesson

Short, in this order:

1. **Goal**: one sentence: what the user will understand after this step.
2. **Where it was**: one line linking to the previous step.
3. **How it works**: a short diagram (A -> B -> C) and a few sentences.
4. **Here**: the real code and setup: `file:line` in the source bitbake built (or the fork),
   the value in use (config, log line from `/tmp/fvp-uart0.log`). Check every path and line
   before quoting it: read the file. If it differs from the path file, use what is there and say so.
5. **Exercise**: one thing the user does on the FVP or in the source (a command, a breakpoint,
   a change to read in the log), with what they should see.
6. **Check question**: one question. Wait for the answer.

## 4. After the answer

- Say what was right and fix what was not, with the source.
- Record in the progress file (Edit): one line in the table for this step:
  date, step, `done` or `repeat`, and a few words: what was unclear, what to come back to.
- Tell the user: the file changed is `PATH/progress/TOPIC.md`, not committed; they commit it.
- Offer the next step in one line.

## What NOT to do

- Do not teach more than one step at a time.
- Do not quote a path or line without reading it first.
- Do not edit the path file or anything outside the progress file.

## Progress file template

```markdown
# Progress: TOPIC

Written by /teach, read by /recap. The user commits it.

| Date | Step | Status | Notes |
|---|---|---|---|
```
