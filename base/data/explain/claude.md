# Topic: Claude Code, as the user runs it

Read by `/explain` for questions on using Claude Code: keys, commands, settings, sessions, skills.

## The user's setup

- Claude Code in the container, in tmux (prefix `C-a`), in xfce4-terminal over VNC.
- Classic renderer: `"tui": "default"` (project `.claude/settings.json`, set by `mb-agent.sh`).
- `CLAUDE_CODE_DISABLE_MOUSE=1` in the project settings: no wheel scrolling in Claude; scroll with
  tmux copy mode (`C-a [`), copy with the terminal (Ctrl+Shift+C / Ctrl+Shift+V).
- Started with `claude --dangerously-skip-permissions --name NAME`, resumed with `--resume`.
- Skills and rules come from mb-agent layers: `.claude/skills/`, `.claude/rules/`; edit them in the
  layer, not the copy.

## Where to check

1. The installed version: `claude --version`, `claude --help`, `claude SUBCOMMAND --help`.
2. The settings in use: `~/.claude/settings.json`, `.claude/settings.json`,
   `.claude/settings.local.json`, `~/.claude/keybindings.json`.
3. The docs: https://code.claude.com/docs/en/ (e.g. `interactive-mode`, `settings`, `memory`,
   `skills`, `slash-commands`, `keybindings`).
4. What `/help` and `/config` show: ask the user to look when it cannot be read from the shell.

The docs may be newer than the installed version: when they differ, say so and go by the version.
