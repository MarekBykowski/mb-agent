# Tab completion for mb-agent.sh. In ~/.bashrc:
#   source ~/mb-agent/scripts/lib/completion.bash

_mb_agent() {
	local cur=${COMP_WORDS[COMP_CWORD]}

	if [[ $COMP_CWORD -eq 1 ]]; then
		COMPREPLY=($(compgen -W "init add-layer remove-layer show-layers update config list" -- "$cur"))
	elif [[ ${COMP_WORDS[1]} == remove-layer ]]; then
		# layer names of the project, from show-layers (header line skipped)
		COMPREPLY=($(compgen -W "$(mb-agent.sh show-layers 2>/dev/null | awk 'NR > 1 && $1 != "base" { print $1 }')" -- "$cur"))
	else
		COMPREPLY=($(compgen -d -- "$cur"))
	fi
}

complete -F _mb_agent mb-agent.sh
