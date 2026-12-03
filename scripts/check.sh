#!/bin/sh
set -eu
cd "$(dirname "$0")/.."

if [ -z "${LUA:-}" ]; then
	if command -v lua >/dev/null 2>&1; then
		LUA=lua
	elif command -v lua5.4 >/dev/null 2>&1; then
		LUA=lua5.4
	else
		printf '%s\n' "lua was not found" >&2
		exit 1
	fi
fi

# The filename is arg[1]. A path in the script slot is executed.
parse_lua() {
	for f in "$@"; do
		if [ ! -f "$f" ]; then
			continue
		fi
		if ! "$LUA" -e 'assert(loadfile(arg[1]))' - "$f" < /dev/null; then
			printf '%s\n' "$f" >&2
			exit 1
		fi
	done
}

parse_lua src/*.lua src/cue_window/*.lua scripts/*.lua tests/*.lua tests/fixtures/*.lua

export LUA_PATH="tests/?.lua;src/?.lua;;"
for f in tests/*_test.lua; do
	printf '%s\n' "$f"
	"$LUA" "$f"
done

if command -v shellcheck >/dev/null 2>&1; then
	shellcheck scripts/*.sh
fi
