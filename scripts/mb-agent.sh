#!/bin/bash
# mb-agent: Claude Code skills in layers, installed into a project.
#
#   mb-agent.sh init DIR              create DIR/PROJECT.conf with the base layer, install it
#   mb-agent.sh add-layer LAYER       add a layer to the project, install
#   mb-agent.sh remove-layer NAME     remove a layer from the project, install
#   mb-agent.sh show-layers [DIR]     the project's layers
#   mb-agent.sh update [DIR]          install the layers again, after a git pull
#   mb-agent.sh config [DIR]          the project and its skill prefix
#   mb-agent.sh list [DIR]            the installed skills
#
# DIR defaults to the project around the current directory (the first folder with PROJECT.conf);
# add-layer and remove-layer work on that project.

TOOL=$(cd "$(dirname "$0")/.." && pwd)
BASE_LAYER=$TOOL/base

# shellcheck disable=SC1091
. "$TOOL/scripts/lib/conf.sh"

die() {
	echo "mb-agent.sh: $*" >&2
	exit 1
}

usage() {
	echo "usage: mb-agent.sh init DIR | add-layer LAYER | remove-layer NAME | show-layers [DIR] | update [DIR] | config [DIR] | list [DIR]" >&2
	exit 2
}

# project folder: the given DIR, else the project around the current directory
project_dir() {
	local start=${1:-.}
	local dir

	if ! dir=$(find_project "$start"); then
		die "no PROJECT.conf in $start or above it: run mb-agent.sh init DIR first"
	fi
	echo "$dir"
}

# value of KEY in a LAYER.conf
layer_value() {
	local file=$1 key=$2

	sed -n "s/^$key=//p" "$file" | head -1 | tr -d '"'
}

# every entry of LAYERS must be a folder with LAYER.conf
check_layers() {
	local layer path

	for layer in $LAYERS; do
		path=$(expand_path "$layer")
		if [[ ! -f $path/LAYER.conf ]]; then
			die "not a layer (no LAYER.conf): $path"
		fi
	done
}

# the layers of PROJECT.conf, sorted by PRIORITY (lowest first: later ones win)
# prints: PRIORITY NAME PATH
sorted_layers() {
	local layer path conf name priority

	for layer in $LAYERS; do
		path=$(expand_path "$layer")
		conf=$path/LAYER.conf
		name=$(layer_value "$conf" NAME)
		priority=$(layer_value "$conf" PRIORITY)
		echo "${priority:-0} $name $path"
	done | sort -n -k1,1
}

# every layer's DEPENDS must be among the project's layers
check_depends() {
	local names=" $* "
	local priority name path dep

	while read -r priority name path; do
		for dep in $(layer_value "$path/LAYER.conf" DEPENDS); do
			if [[ $names != *" $dep "* ]]; then
				die "layer $name needs layer $dep: add it to LAYERS in PROJECT.conf"
			fi
		done
	done < <(sorted_layers)
}

# .claude/settings.json, only what is not set yet; other settings kept:
#   env CLAUDE_CODE_DISABLE_MOUSE=1   the terminal selects text: drag, Ctrl+Shift+c, Ctrl+Shift+v
#   tui "default"                     classic renderer: scroll with tmux copy mode (Ctrl-a [)
claude_settings() {
	local file=$1/.claude/settings.json

	python3 -I - "$file" << 'PY'
import json, os, sys

path = sys.argv[1]
if os.path.exists(path):
    try:
        settings = json.load(open(path))
    except ValueError:
        print(f"mb-agent.sh: {path} is not valid JSON, left as is", file=sys.stderr)
        sys.exit(0)
else:
    settings = {}

changed = False

env = settings.setdefault("env", {})
if "CLAUDE_CODE_DISABLE_MOUSE" not in env:
    env["CLAUDE_CODE_DISABLE_MOUSE"] = "1"
    changed = True

if "tui" not in settings:
    settings["tui"] = "default"
    changed = True

if changed:
    with open(path, "w") as f:
        f.write(json.dumps(settings, indent=2) + "\n")
    print("settings", path)
PY
}

# copy the layers into the project:
#   .claude/skills/PREFIXNAME/       skills, a higher layer's skill replaces a lower one's
#   .claude/rules/LAYER/             every layer's rules; Claude Code loads them at start
#   .claude/agent/knowledge/LAYER/   every layer's knowledge, read by the skills
#   .claude/agent/data/              data files, a higher layer's file replaces a lower one's
# .claude/agent/installed lists what was installed (skills/NAME, rules/LAYER), so the next
# install removes only that; the user's own skills and rules stay.
# The copies are read-only: a change belongs in the layer, then mb-agent.sh update.
install_layers() {
	local proj=$1
	local skills=$proj/.claude/skills
	local rules=$proj/.claude/rules
	local agent=$proj/.claude/agent
	local priority name path src skill dest old
	local -A skill_src=()
	local -A installed_before=()
	local -a names=()

	unset SKILL_PREFIX LAYERS
	load_conf "$proj/PROJECT.conf"
	if [[ -z ${LAYERS:-} ]]; then
		die "LAYERS is empty in $proj/PROJECT.conf"
	fi
	if [[ -L $proj/.claude ]] || [[ -L $skills ]] || [[ -L $rules ]]; then
		die "$proj/.claude, its skills or rules is a symlink; nothing written"
	fi
	check_layers

	while read -r priority name path; do
		names+=("$name")
	done < <(sorted_layers)
	check_depends "${names[@]}"

	# what the previous install put there
	if [[ -f $agent/installed ]]; then
		while read -r old; do
			# older installs listed only the skill name
			if [[ $old != */* ]]; then
				old=skills/$old
			fi
			installed_before[$old]=1
		done < "$agent/installed"
	fi

	# a rules folder of the user's own with a layer's name: stop before anything is removed
	while read -r priority name path; do
		if [[ -d $path/rules ]] && [[ -e $rules/$name ]] && [[ -z ${installed_before[rules/$name]:-} ]]; then
			die "$rules/$name is not from mb-agent: rename it; nothing written"
		fi
	done < <(sorted_layers)

	# remove what the previous install put there
	for old in "${!installed_before[@]}"; do
		rm -rf "${proj:?}/.claude/$old"
	done
	rm -rf "$agent"
	mkdir -p "$skills" "$agent/knowledge" "$agent/data"

	while read -r priority name path; do
		echo "layer    $name ($priority) $path"
		for src in "$path"/skills/*/; do
			if [[ -f $src/SKILL.md ]]; then
				skill_src[$(basename "$src")]=$src
			fi
		done
		if [[ -d $path/rules ]]; then
			mkdir -p "$rules"
			cp -r "$path/rules" "$rules/$name"
			echo "rules/$name" >> "$agent/installed"
			echo "rules    $rules/$name"
		fi
		if [[ -d $path/knowledge ]]; then
			cp -r "$path/knowledge" "$agent/knowledge/$name"
		fi
		if [[ -d $path/data ]]; then
			cp -r "$path/data/." "$agent/data/"
		fi
		echo "$priority $name $path" >> "$agent/layers"
	done < <(sorted_layers)

	for skill in "${!skill_src[@]}"; do
		dest=$skills/${SKILL_PREFIX:-}$skill
		rm -rf "$dest"
		cp -r "${skill_src[$skill]}" "$dest"
		add_prefix "$dest/SKILL.md" "$skill" "${!skill_src[@]}"
		add_topics "$dest/SKILL.md" "@TEACH_TOPICS@" "$agent/data/teach"
		add_topics "$dest/SKILL.md" "@LEARN_TOPICS@" "$agent/data/learn"
		echo "skills/${SKILL_PREFIX:-}$skill" >> "$agent/installed"
		echo "skill    $dest"
	done

	# read-only copies; the folders stay writable, so the next install can remove them
	while read -r old; do
		find "$proj/.claude/$old" -type f -exec chmod a-w {} +
	done < "$agent/installed"
	find "$agent/knowledge" "$agent/data" -type f -exec chmod a-w {} +

	claude_settings "$proj"
}

# SKILL.md: "name: NAME" and every `/OTHER` reference get the prefix
add_prefix() {
	local file=$1 own=$2
	local other

	shift 2
	if [[ -z ${SKILL_PREFIX:-} ]]; then
		return
	fi
	sed -i "s/^name: $own\$/name: $SKILL_PREFIX$own/" "$file"
	for other in "$@"; do
		# `/what-next` but not `/what-next-x`
		sed -i -E "s#\`/$other([^a-z0-9-]|\$)#\`/$SKILL_PREFIX$other\1#g" "$file"
	done
}

# SKILL.md: a placeholder becomes the topics in a data folder, e.g. @TEACH_TOPICS@ and
# data/teach give "bitbake | u-boot", so the argument hint of /teach shows what the layers teach
add_topics() {
	local file=$1 placeholder=$2 dir=$3
	local topics="" path

	if ! grep -q "$placeholder" "$file"; then
		return
	fi
	for path in "$dir"/*.md; do
		if [[ -f $path ]]; then
			if [[ -n $topics ]]; then
				topics="$topics | "
			fi
			topics="$topics$(basename "$path" .md)"
		fi
	done
	if [[ -z $topics ]]; then
		topics="TOPIC"
	fi
	sed -i "s/$placeholder/$topics/" "$file"
}

# PROJECT.conf: replace the LAYERS line with the given paths
write_layers() {
	local proj=$1
	local layers=$2
	local file=$proj/PROJECT.conf
	local tmp=$file.tmp
	local line

	while IFS= read -r line || [[ -n $line ]]; do
		if [[ $line == LAYERS=* ]]; then
			echo "LAYERS=\"$layers\""
		else
			echo "$line"
		fi
	done < "$file" > "$tmp"
	mv "$tmp" "$file"
}

cmd_init() {
	local dir=${1:-}

	if [[ -z $dir ]] || [[ $# -gt 1 ]]; then
		usage
	fi

	mkdir -p "$dir"
	dir=$(cd "$dir" && pwd)
	if [[ -f $dir/PROJECT.conf ]]; then
		echo "keep     $dir/PROJECT.conf"
	else
		{
			echo "# skill names start with it: /mb-explain"
			echo "SKILL_PREFIX=mb-"
			echo "# layers (mb-agent.sh add-layer, remove-layer); the higher PRIORITY wins"
			echo "LAYERS=\"$BASE_LAYER\""
		} > "$dir/PROJECT.conf"
		echo "create   $dir/PROJECT.conf"
	fi
	install_layers "$dir"
}

cmd_add_layer() {
	local layer=${1:-}
	local proj name dep priority other path

	if [[ -z $layer ]] || [[ $# -gt 1 ]]; then
		usage
	fi
	layer=$(cd "$layer" 2>/dev/null && pwd) || die "no such folder: $1"
	if [[ ! -f $layer/LAYER.conf ]]; then
		die "not a layer (no LAYER.conf): $layer"
	fi
	name=$(layer_value "$layer/LAYER.conf" NAME)

	proj=$(project_dir)
	unset SKILL_PREFIX LAYERS
	load_conf "$proj/PROJECT.conf"
	check_layers

	# already there, by name
	while read -r priority other path; do
		if [[ $other == "$name" ]]; then
			die "layer $name is already in the project: $path"
		fi
	done < <(sorted_layers)

	# its DEPENDS must be in the project already
	for dep in $(layer_value "$layer/LAYER.conf" DEPENDS); do
		if ! sorted_layers | grep -q " $dep "; then
			die "layer $name needs layer $dep: add $dep first"
		fi
	done

	write_layers "$proj" "$LAYERS $layer"
	echo "add      $name $layer"
	install_layers "$proj"
}

cmd_remove_layer() {
	local name=${1:-}
	local proj priority other path dep
	local layers=""
	local found=""

	if [[ -z $name ]] || [[ $# -gt 1 ]]; then
		usage
	fi
	if [[ $name == base ]]; then
		die "the base layer stays in every project"
	fi

	proj=$(project_dir)
	unset SKILL_PREFIX LAYERS
	load_conf "$proj/PROJECT.conf"
	check_layers

	while read -r priority other path; do
		if [[ $other == "$name" ]]; then
			found=$path
			continue
		fi
		# no other layer may depend on it
		for dep in $(layer_value "$path/LAYER.conf" DEPENDS); do
			if [[ $dep == "$name" ]]; then
				die "layer $other needs layer $name: remove $other first"
			fi
		done
		layers="$layers $path"
	done < <(sorted_layers)

	if [[ -z $found ]]; then
		die "no layer $name in the project (mb-agent.sh show-layers)"
	fi

	write_layers "$proj" "${layers# }"
	echo "remove   $name $found"
	install_layers "$proj"
}

cmd_show_layers() {
	local proj priority name path

	proj=$(project_dir "${1:-}")
	unset SKILL_PREFIX LAYERS
	load_conf "$proj/PROJECT.conf"
	check_layers
	printf "%-10s %-8s %s\n" "layer" "priority" "path"
	sorted_layers | while read -r priority name path; do
		printf "%-10s %-8s %s\n" "$name" "$priority" "$path"
	done
}

cmd_update() {
	install_layers "$(project_dir "${1:-}")"
}

cmd_config() {
	local proj

	proj=$(project_dir "${1:-}")
	unset SKILL_PREFIX LAYERS
	load_conf "$proj/PROJECT.conf"
	echo "PROJECT       $proj"
	echo "SKILL_PREFIX  ${SKILL_PREFIX:-}"
	echo "TOOL          $TOOL"
}

cmd_list() {
	local proj file category description

	proj=$(project_dir "${1:-}")
	for file in "$proj"/.claude/skills/*/SKILL.md; do
		if [[ ! -f $file ]]; then
			continue
		fi
		category=$(sed -n "s/^category: //p" "$file")
		description=$(sed -n "s/^description: //p" "$file")
		printf "%s\t/%s\t%s\n" "${category:-Other}" "$(basename "$(dirname "$file")")" "$description"
	done | sort | awk -F'\t' '
		$1 != last { printf "\n%s\n", $1; last = $1 }
		{ printf "  %-28s %s\n", $2, $3 }'
}

case ${1:-} in
init)
	shift
	cmd_init "$@"
	;;
add-layer)
	shift
	cmd_add_layer "$@"
	;;
remove-layer)
	shift
	cmd_remove_layer "$@"
	;;
show-layers)
	shift
	cmd_show_layers "$@"
	;;
update)
	shift
	cmd_update "$@"
	;;
config)
	shift
	cmd_config "$@"
	;;
list)
	shift
	cmd_list "$@"
	;;
*)
	usage
	;;
esac
