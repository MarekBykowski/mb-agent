# mb-agent

Claude Code skills in layers, like Yocto: a base layer here, more layers in their own repos.
`mb-agent.sh` installs them into a project.

## Install

```sh
git clone https://github.com/MarekBykowski/mb-agent.git ~/mb-agent

echo 'export PATH="$HOME/mb-agent/scripts:$PATH"' >> ~/.bashrc
echo 'source ~/mb-agent/scripts/lib/completion.bash' >> ~/.bashrc
source ~/.bashrc
```

## Init

`mb-agent.sh init` makes a folder a project with the base layer; `add-layer` adds more, one at a
time, e.g.:

```sh
mb-agent.sh init ~/fvp/yocto-new                  # 1. project + base layer
cd ~/fvp/yocto-new
mb-agent.sh add-layer ~/fvp/repos/mb-agent-yocto  # 2. adds the yocto layer
mb-agent.sh add-layer ~/fvp/repos/mb-agent-fvp    # 3. adds the fvp layer (needs yocto)
mb-agent.sh show-layers                           # the project's layers
mb-agent.sh remove-layer fvp                      # if needed
```

creates:
```
yocto-new/
├── PROJECT.conf                  # SKILL_PREFIX, LAYERS
└── .claude/
    ├── skills/mb-*/              # skills from all layers, with the prefix
    ├── rules/LAYER/              # loaded by Claude Code in every session
    ├── agent/knowledge/LAYER/    # more material, read by the skills
    ├── agent/data/               # data files of the layers
    └── settings.json             # mouse off (terminal copy/paste), tui default (classic renderer)
```

## AI skills

Each skill is a folder with a `SKILL.md`. Claude Code reads `.claude/skills/<name>/SKILL.md`; the
folder name is the command (eg. `/mb-explain`).

Run Claude Code in the project:

```sh
cd ~/fvp/yocto-new
mb-agent.sh config     # project and skill prefix
mb-agent.sh list       # installed skills
claude --dangerously-skip-permissions --name <name>
```

Resume Claude Code with:
```
claude --dangerously-skip-permissions --resume
```

`--dangerously-skip-permissions` runs commands without asking; use it only in a container.
`--name` names the session, so it is easy to find later.

## Update

```sh
git -C ~/mb-agent fetch
git -C ~/mb-agent reset --hard origin/main
mb-agent.sh update
```

## Layers

A layer is a folder:
```
LAYER.conf            # NAME, PRIORITY (higher wins), DEPENDS
skills/NAME/          # SKILL.md; replaces a lower layer's skill of the same NAME
rules/*.md            # always in context: rules, the project map
knowledge/*.md        # more material, read by the skills when needed
data/                 # files for the skills; a higher layer's file replaces a lower one's
data/teach/TOPIC.md   # a learning path for /teach TOPIC (and /teach TOPIC map, /recap TOPIC)
data/explain/TOPIC.md # where /explain checks answers on a topic outside the project (e.g. claude)
.learning/            # your progress, written by /teach; ignored by git
```

`.learning/` is in the layer repo's `.gitignore`: your progress stays on your machine and is never
pushed. It is not copied to the project.

In a `SKILL.md`, write other skills as `` `/name` ``: `init` and `update` add the prefix.

The copies in the project are read-only. Change a skill or a rule in its layer, commit, then
`mb-agent.sh update` and restart Claude (`claude --resume`).
