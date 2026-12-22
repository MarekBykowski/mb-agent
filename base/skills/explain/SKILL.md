---
name: explain
description: Explain what something is, how it works here and what to learn next
when_to_use: The user asks what something is, how it works, why it is done so, or what a file, variable, log line, patch or commit does - e.g. "co to jest FIP", "jak działa BL31", "wytłumacz TFA_UBOOT", "co robi ten patch", "skąd ta linia w logu". This is a learning project: explain against this project's real setup, not in general.
category: Documentation & Learning
argument-hint: "TOPIC (a term, file, variable, log line, patch or commit)"
allowed-tools: [Bash, Read, Grep, Glob]
---

# Explain

Arguments: $ARGUMENTS

The user is learning. The goal is that they understand the topic in their own setup and know what
to try next.

Read-only: read code, docs, git history, build output and logs. Do not build, run, edit or install
anything. An exercise in "Co dalej" is a proposal: the user does it.

## 1. Know the project

Use, every time:

- `.claude/rules/*/*.md` (already in context): the rules and the map of this project from
  its layers: where the sources, builds and logs are, and how things are done here.
- `.claude/agent/knowledge/*/*.md`, if any: more material from the layers.

No argument: ask what to explain, and offer 3 topics from the project map.

## 2. What kind of topic

| Topic | Where to look |
|---|---|
| a term or concept | the project's docs and sources named in the knowledge files; upstream docs in the source trees |
| a variable or setting | where it is set and used (`grep -rn`), its value in effect (the knowledge files say how to get it) |
| a file | the file itself, who includes or uses it, `git log` of it |
| a log line | `grep -rn` for the message in the sources: which code prints it, at which step |
| a patch or commit | the diff, its message, `git log -S` / `git log --grep` upstream: is it already there |

Prefer the project's own files over general knowledge. When the sources and general knowledge
differ, the sources win: say so.

## 3. Answer

In Polish, short. Always these four parts:

```
Co to jest:   2-3 zdania.
Jak działa:   krótki diagram (A -> B -> C) i kilka zdań.
U nas:        gdzie to jest w tym projekcie: plik:linia, wartość w użyciu, linia z logu.
Co dalej:     1-2 ćwiczenia (zmień X, zbuduj, zobacz Y), następny temat do poznania.
```

- "U nas" is the part that matters: real paths with line numbers, not examples.
- Diagrams: a few lines, ASCII.
- The user can ask for more depth ("głębiej") or for the next topic; then go on in the same format.
- At the end, one line: what you did not check.

## What NOT to do

- Do not explain from memory when the sources are at hand: read them.
- Do not run the exercise yourself.
- Do not write a long essay: four parts, short.
