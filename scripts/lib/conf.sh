#!/bin/bash
# Read a project's PROJECT.conf. Source it from mb-agent.sh.
#
#   find_project DIR      print the project folder: DIR or the first parent with PROJECT.conf
#   load_conf FILE        KEY=VALUE lines of FILE into variables (~ and ${VAR} expanded)
#   expand_path PATH      ~/x -> $HOME/x

expand_path() {
	local path=$1

	if [[ $path == "~/"* ]]; then
		path=$HOME/${path:2}
	fi
	echo "$path"
}

find_project() {
	local dir

	dir=$(cd "$1" 2>/dev/null && pwd) || return 1
	while [[ ! -f $dir/PROJECT.conf ]]; do
		if [[ $dir == / ]]; then
			return 1
		fi
		dir=$(dirname "$dir")
	done
	echo "$dir"
}

load_conf() {
	local file=$1 line key value name

	while IFS= read -r line || [[ -n $line ]]; do
		# KEY=VALUE only; comments and empty lines are skipped
		if [[ ! $line =~ ^[[:space:]]*([A-Z][A-Z0-9_]*)=(.*)$ ]]; then
			continue
		fi
		key=${BASH_REMATCH[1]}
		value=${BASH_REMATCH[2]}

		# strip surrounding quotes
		if [[ $value == \"*\" ]]; then
			value=${value:1:-1}
		fi

		# ${VAR} from variables already set
		while [[ $value =~ \$\{([A-Z][A-Z0-9_]*)\} ]]; do
			name=${BASH_REMATCH[1]}
			value=${value//"\${$name}"/${!name:-}}
		done

		printf -v "$key" '%s' "$value"
	done < "$file"
}
