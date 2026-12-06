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
	cd "$__dir"
	status=$?
	if [ $status -eq 0 ]; then
		# Prepare nodejs (.nvmrc)
		source "$__dir/nvm.source.sh"
		status=$?
	fi
	if [ $status -eq 0 ]; then
		./npm-build.sh
		status=$?
	fi
	if [ $status -eq 0 ]; then
		npx lerna exec --ignore='*/stories' -- yalc publish --push
		status=$?
	fi
	return $status
}

main
exit $?