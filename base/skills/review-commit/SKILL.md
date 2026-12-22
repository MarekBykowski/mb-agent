---
name: review-commit
description: Review a commit or the uncommitted changes before they go out
when_to_use: The user asks to review a commit, a patch, a diff or the changes before a commit or a push - e.g. "review this commit", "check my patch", "is this ok to push", "review HEAD".
category: Code Review & Testing
argument-hint: "[commit, range or path; default: uncommitted changes, else HEAD]"
allowed-tools: [Bash, Read, Grep, Glob]
---

# Review commit

Arguments: $ARGUMENTS

Review a change the way the project it goes to would review it. The user is learning: say why a
finding matters, not only what to change.

Read-only: do not edit, commit, amend or push. Fixes are proposals: the user makes them.

## 1. What to review

- A commit, a range (`A..B`) or a path in the arguments: that.
- Nothing given: the uncommitted changes (`git status`, `git diff HEAD`); if there are none, `HEAD`.
- Find the repository the change is in (`git rev-parse --show-toplevel`) and what project it is
  (U-Boot, TF-A, a Yocto layer, a script).

## 2. Rules

Read `.claude/agent/data/review/*.md`: per-project rules from the layers (commit subject style,
checker tools, where patches go). Use the section for the project found in step 1. No section for
it: use only the general checks below.

## 3. Checks

General, for every change:

| Check | What to look for |
|---|---|
| message | subject short and says what changes; body says why; matches the project's style |
| one thing | one logical change per commit; unrelated changes split out |
| correctness | the change does what the message says; edge cases; error paths |
| leftovers | debug prints, commented-out code, TODO without reason, stray files (`.orig`, `.swp`) |
| secrets | passwords, tokens, keys, private paths or names in the diff |
| whitespace | trailing spaces, mixed tabs and spaces against the file's style |

Project checks: run the checker the rules file names (e.g. `checkpatch.pl`) only if it is
read-only on the source; show its output, grouped.

## 4. Answer

1. **Verdict**: ok to commit/push, or not yet, in one line.
2. **Findings**, most important first: `file:line`, what, why it matters, the fix.
3. **Message**: the commit message as it is, and a proposed one if it should change.
4. **Not checked**: what was not verified (not built, not run).

## What NOT to do

- Do not rewrite the change; point at lines and propose.
- Do not report style the project does not ask for.
- Do not count findings to look thorough: only real ones.
