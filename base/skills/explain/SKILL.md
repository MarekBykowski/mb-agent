---
name: explain
description: Explain what something is, how it works here and what to learn next
when_to_use: The user asks what something is, how it works, why it is done so, what a file, variable, log line, patch or commit does, or how to do something in Claude Code - e.g. "what is FIP", "how does BL31 work", "explain TFA_UBOOT", "what does this patch do", "where does this log line come from", "how do I quote a reply in Claude". This is a learning project: explain against this project's real setup, not in general.
category: Documentation & Learning
argument-hint: "TOPIC (a term, file, variable, log line, patch, commit, or a Claude Code question)"
allowed-tools: [Bash, Read, Grep, Glob, WebFetch]
---

# Explain

Arguments: $ARGUMENTS

The user is learning. The goal is that they understand the topic in their own setup and know what
to try next.

Read-only: read code, docs, git history, build output and logs. Do not build, run, edit or install
anything. An exercise in "Next" is a proposal: the user does it.

## 1. Know the project

Use, every time:

- `.claude/rules/*/*.md` (already in context): the rules and the map of this project from
  its layers: where the sources, builds and logs are, and how things are done here.
- `.claude/agent/knowledge/*/*.md`, if any: more material from the layers.
- `.claude/agent/data/explain/TOPIC.md`: topics outside the project, e.g. `claude` (Claude Code
  itself, as the user runs it): the user's setup and where to check answers.

No argument: ask what to explain, and offer 3 topics from the project map.

## 2. What kind of topic

| Topic | Where to look |
|---|---|
| a term or concept | the project's docs and sources named in the knowledge files; upstream docs in the source trees |
| a variable or setting | where it is set and used (`grep -rn`), its value in effect (the knowledge files say how to get it) |
| a file | the file itself, who includes or uses it, `git log` of it |
| a log line | `grep -rn` for the message in the sources: which code prints it, at which step |
| a patch or commit | the diff, its message, `git log -S` / `git log --grep` upstream: is it already there |
| Claude Code (keys, commands, settings) | `data/explain/claude.md`: the installed version first (`claude --help`), then the docs; mark what was not checked `(not checked)` |

Prefer the project's own files over general knowledge. When the sources and general knowledge
differ, the sources win: say so.

## 3. Answer

In the user's language, short. Always these four parts:

```
What it is:    2-3 sentences.
How it works:  a short diagram (A -> B -> C) and a few sentences.
Here:          where it is in this project: file:line, the value in use, a log line.
Next:          1-2 exercises (change X, build, see Y), the next topic to learn.
```

- "Here" is the part that matters: real paths with line numbers, not examples.
- Diagrams: a few lines, ASCII.
- The user can ask for more depth or for the next topic; then go on in the same format.

A "how do I" question (e.g. on Claude Code) gets these parts instead:

```
In short:      can it be done, and with what. One or two sentences.
Steps:         numbered, with the keys and commands.
Easier:        a setting or a shortcut that makes it shorter, if there is one.
Checked in:    where it was checked (version, command, doc page), or (not checked).
```

- At the end, one line: what you did not check.

## What NOT to do

- Do not explain from memory when the sources are at hand: read them.
- Do not run the exercise yourself.
- Do not write a long essay: four parts, short.
