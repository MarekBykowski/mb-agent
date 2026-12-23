---
name: learn
description: Answer the user's own question on a topic, checked in this setup, and keep a note of it
when_to_use: The user asks how to do something or how something works on a topic - e.g. "learn claude how do I quote a reply", "how do I scroll in tmux with Claude", "learn claude what does /tui do". The user leads, there is no plan; for a planned path use `/teach`.
category: Documentation & Learning
argument-hint: "@LEARN_TOPICS@ QUESTION"
allowed-tools: [Bash, Read, Grep, Glob, Edit, Write, WebFetch]
---

# Learn

Arguments: $ARGUMENTS

The user asks, Claude answers: one question, checked in this setup, then a note of it. No plan,
no steps; that is `/teach`.

The only file this skill writes is the notes file (step 1). Do not change settings, install or
run anything that changes the setup: say what the user can do.

## 1. Find the topic and the notes

- The first word of the arguments is the topic, the rest is the question.
- The topic file: `.claude/agent/data/learn/TOPIC.md`: where to check answers for this topic.
  No topic or no such file: list the topics in `.claude/agent/data/learn/` (one line each: the
  topic and the title of its file) and stop.
- The layer that has the topic: `.claude/agent/layers` lists `PRIORITY NAME PATH`; the layer whose
  `PATH/data/learn/TOPIC.md` exists (the highest PRIORITY if several).
- The notes file: `PATH/.learning/learn/TOPIC.md` in that layer repo. It is the user's own record:
  git ignores it (`/.learning/` in the layer's `.gitignore`), so it is never committed or pushed.
  Missing: create it with the template at the end.
- Before writing, check that git ignores it: `git -C PATH check-ignore -q .learning/learn/TOPIC.md`.
  Not ignored: do not write; tell the user to add `/.learning/` to `PATH/.gitignore`.
- Read the notes first: the question may have been answered before. Then say so, give the note,
  and check that it still holds.

## 2. Check before answering

Check the answer in the sources the topic file names (the installed version first, then the
docs). Do not answer from memory. What cannot be checked: mark it `(not checked)`.

## 3. Answer

Short, in the user's language, in this order:

1. **In short**: can it be done, and with what. One or two sentences.
2. **Steps**: numbered, with the keys and commands.
3. **Easier**: a setting or a shortcut that makes it shorter, if there is one.
4. **Checked in**: where it was checked (version, command, doc page), or `(not checked)`.

## 4. The note

- Add one entry to the notes file (Edit): date, the question in a few words, the answer in a few
  lines, `checked in: ...`.
- Tell the user in one line: the note is in `PATH/.learning/learn/TOPIC.md` (ignored by git,
  local only).

## What NOT to do

- Do not give a key, command or setting that was not checked without `(not checked)`.
- Do not change settings or files outside the notes file.
- Do not commit the notes file.

## Notes file template

```markdown
# Notes: TOPIC

Written by /learn. Ignored by git: stays on this machine.

## YYYY-MM-DD: QUESTION

ANSWER

Checked in: SOURCE
```
