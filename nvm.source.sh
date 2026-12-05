#!/usr/bin/env bash

if [[ "${BASH_SOURCE[0]}" == "${0}" ]]; then
	echo "Error: nvm.source.sh must be sourced (e.g. 'source ./nvm.source.sh'), not executed directly." >&2
	exit 1
fi

function _load_nvm() {
	local status=0
	local script_dir
	script_dir="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
	status=$?

	if [ $status -eq 0 ]; then
		export NVM_DIR="${NVM_DIR:-$HOME/.nvm}"
		if [ ! -s "$NVM_DIR/nvm.sh" ]; then
			echo "Error: nvm not found at $NVM_DIR/nvm.sh" >&2
			status=1
		fi
	fi

	if [ $status -eq 0 ]; then
		\. "$NVM_DIR/nvm.sh" --no-use
		status=$?
	fi

	if [ $status -eq 0 ]; then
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
	fi

	return $status
}

_load_nvm
_nvm_status=$?
unset -f _load_nvm
return $_nvm_status
