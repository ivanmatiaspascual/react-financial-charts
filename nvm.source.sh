#!/usr/bin/env bash

if [[ "${BASH_SOURCE[0]}" == "${0}" ]]; then
	echo "Error: nvm.source.sh must be sourced (e.g. 'source ./nvm.source.sh'), not executed directly." >&2
	exit 1
fi

function _load_nvm() {
	local status=0
	local already_loaded=0
	local script_dir
	script_dir="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
	status=$?

	# Fast-path 1: already activated for this directory in parent process
	if [ $status -eq 0 ] && [ "${NVM_SOURCE_DIR:-}" = "$script_dir" ]; then
		already_loaded=1
	fi

	# Fast-path 2: active node already satisfies numeric .nvmrc
	if [ $status -eq 0 ] && [ $already_loaded -eq 0 ] && [ -f "$script_dir/.nvmrc" ] && command -v node >/dev/null 2>&1; then
		local expected
		expected="$(grep -v '^[[:space:]]*#' "$script_dir/.nvmrc" | tr -d '[:space:]')"
		expected="${expected#v}"
		if [[ "$expected" =~ ^[0-9]+(\.[0-9]+){0,2}$ ]]; then
			local current
			current="$(node -v 2>/dev/null)"
			current="${current#v}"
			if [ "$current" = "$expected" ] || [[ "$current" == "${expected}."* ]]; then
				export NVM_SOURCE_DIR="$script_dir"
				already_loaded=1
			fi
		fi
	fi

	if [ $status -eq 0 ] && [ $already_loaded -eq 0 ]; then
		export NVM_DIR="${NVM_DIR:-$HOME/.nvm}"
		if [ ! -s "$NVM_DIR/nvm.sh" ]; then
			echo "Error: nvm not found at $NVM_DIR/nvm.sh" >&2
			status=1
		fi
	fi

	if [ $status -eq 0 ] && [ $already_loaded -eq 0 ]; then
		\. "$NVM_DIR/nvm.sh" --no-use
		status=$?
	fi

	if [ $status -eq 0 ] && [ $already_loaded -eq 0 ]; then
		local prev_dir="$PWD"
		if cd "$script_dir"; then
			nvm use
			status=$?
			if ! cd "$prev_dir"; then
				status=1
			fi
		else
			status=1
		fi
		if [ $status -eq 0 ]; then
			export NVM_SOURCE_DIR="$script_dir"
		fi
	fi

	return $status
}

_load_nvm
_nvm_status=$?
unset -f _load_nvm
return $_nvm_status
