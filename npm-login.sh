#!/usr/bin/env bash

# Set magic variables for current file & dir
__dir="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
__root="$(cd "$(dirname "${__dir}")" && pwd)" # <-- change this
__file="${__dir}/$(basename "${BASH_SOURCE[0]}")"
__base="$(basename ${__file} .sh)"

function log() {
	echo "$(date +"%Y-%m-%d %H.%M.%S") - ${1}"
}

function main() {
	local status=0
	local access_token="$1"
	if [ -z "$access_token" ]; then
		echo "Error: access_token argument is required." >&2
		status=1
	fi
	if [ $status -eq 0 ]; then
		cd "$__dir"
		status=$?
	fi
	if [ $status -eq 0 ]; then
		# Prepare nodejs (.nvmrc)
		source "$__dir/nvm.source.sh"
		status=$?
	fi
	if [ $status -eq 0 ]; then
		npm login
		status=$?
	fi
	if [ $status -eq 0 ]; then
		npm config set "//registry.npmjs.org/:_authToken=$access_token"
		status=$?
	fi
	return $status
}

main "$@"
exit $?