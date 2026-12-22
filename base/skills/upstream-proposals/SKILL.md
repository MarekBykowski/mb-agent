---
name: upstream-proposals
description: Find what in this project could go upstream, and how to send it
when_to_use: The user asks what could go upstream, which patches or changes are local only, whether something is already fixed upstream, or how to send a patch - e.g. "what can I upstream", "is this patch upstream", "how do I send this to U-Boot".
category: Upstreaming
argument-hint: "[component, patch or commit; default: all]"
allowed-tools: [Bash, Read, Grep, Glob]
---

# Upstream proposals

Arguments: $ARGUMENTS

Make a list of changes that live only in this project (patches, appends, commits in forks) and
say, for each, whether it could go upstream, where, and what is missing. The user is learning how
upstreaming works: explain the why.

Read-only: do not edit, commit, push or send anything.

## 1. Where the local changes are

Read `.claude/agent/data/upstream/*.md`: per layer, where the local changes are (patch folders,
fork branches), which upstream each goes to, and how to check upstream. Read
`.claude/rules/*/*.md` (already in context) for the project. Notes the user already wrote about upstreaming
(named in the data files) come first: continue from them, do not start over.

## 2. Inventory

For each local change (limited to the arguments, if given):

| Field | How |
|---|---|
| what | subject of the patch or commit, one line of what it does |
| where | file or commit, and which component |
| status | `Upstream-Status:` line of a patch; for a commit: not sent |
| upstream already? | search the upstream tree or log: `git log --oneline --grep`, `git log -S`, the changed lines |
| kind | fix, feature, config, local only (debug, comments, own setup) |

## 3. Judge

- Already upstream: the local change can go (say which upstream commit).
- Local only (debug, personal setup): stays, say why.
- Could go: what is missing before sending (commit message style, sign-off, a test, a split, docs),
  using `.claude/agent/data/review/*.md` for the target project's rules.

## 4. Answer

1. **Table**: what | where | status | upstream already? | proposal.
2. **Best candidate**: the one change worth sending first, and why.
3. **How to send it**: the steps for that project (list, tool, subject prefix), from the data files.
4. **Not checked**: e.g. upstream tree not fetched recently.

Point to `/review-commit` for a detailed check of one change.
