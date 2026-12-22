---
name: what-next
description: Find where the work is now and say the next step
when_to_use: The user asks what to do next, where they are, or why something stopped - e.g. "what next", "what now", "where am I", "the build failed, what now", "it hangs, what next". Also after a build, a run or a commit, to say the next step.
category: Navigation
argument-hint: "[what the user just did or saw]"
allowed-tools: [Bash, Read, Grep, Glob]
---

# What next

Arguments: $ARGUMENTS

Find the stage the work is at, check it, and give the next step. The user is learning: say why
that step comes next.

Read-only: do not build, run, edit, commit or install anything. The next step is a proposal: the
user does it.

## 1. Know the project

Read:
- `.claude/rules/*/*.md` (already in context) and `.claude/agent/knowledge/*/*.md` (if any):
  what each layer knows about the project.
- `.claude/agent/data/stages/*.md`: the stages of the work, one file per layer. Each stage has
  checks (commands that read the state), "done when" and "next".

No stages file: work from the knowledge files and the state you can see (git status, recent
logs), and say that no stages are defined.

## 2. Find the stage

- If the arguments say what happened (an error, a log line, "built", "it hangs"), start from that.
- Otherwise run the checks of each stage, in order, and find the first stage not done.
- Run only read-only checks: `ls`, `cat`, `tail`, `grep`, `git status`, `git log`, `pgrep`.
  Never a check that builds, starts or changes something.

## 3. If something failed

Before the next step, find the cause:
- the log the stages file names for that stage (e.g. a build log);
- the first error, not the last; quote it with file:line;
- what changed since it last worked (`git log`, file dates), if it can be seen.

Say what is known and what is a guess.

## 4. Answer

Short, in this order:

1. **Where you are**: the stage, and the facts that show it (a file and its date, a log line).
2. **Next step**: one command or action, in a `sh` block, with a short comment.
3. **Why**: one or two sentences: what this step does and what it leads to.
4. **What you should see**: the output or log line that says it worked.

Then, if it helps: the step after that, in one line. For a topic the user wants to understand,
point to `/explain`.

## What NOT to do

- Do not list every stage; only where the user is and the next step.
- Do not guess the state: check it, or say it was not checked.
- Do not run the next step yourself.
