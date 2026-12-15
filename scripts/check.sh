#!/usr/bin/env bash
# EggVerse quality gate. Usage: scripts/check.sh [all|format|format-fix|lint|typecheck|test|build]
# Runs the same steps locally and in CI. Tools are pinned in rokit.toml.
set -euo pipefail

cd "$(dirname "$0")/.."

LUAU_LSP_VERSION="$(sed -n 's/^luau-lsp = "JohnnyMorganz\/luau-lsp@\(.*\)"$/\1/p' rokit.toml)"
DEFS_DIR=".luau-lsp"
DEFS_FILE="$DEFS_DIR/globalTypes-$LUAU_LSP_VERSION.d.luau"
DEFS_URL="https://raw.githubusercontent.com/JohnnyMorganz/luau-lsp/$LUAU_LSP_VERSION/scripts/globalTypes.d.luau"

step() { printf '\n==> %s\n' "$1"; }

format() {
	step "StyLua (check)"
	stylua --check src tests
}

format_fix() {
	step "StyLua (write)"
	stylua src tests
}

lint() {
	step "Selene (src)"
	selene src
}

typecheck() {
	step "luau-lsp analyze (src, strict DataModel types)"
	mkdir -p "$DEFS_DIR"
	if [ ! -f "$DEFS_FILE" ]; then
		curl -sSfL "$DEFS_URL" -o "$DEFS_FILE"
	fi
	rojo sourcemap default.project.json --output sourcemap.json
	luau-lsp analyze --platform=roblox --sourcemap=sourcemap.json --definitions="@roblox=$DEFS_FILE" src
}

test_() {
	step "Lune unit tests"
	lune run tests/run.luau
}

build() {
	step "Rojo build"
	mkdir -p build
	rojo build default.project.json --output build/EggVerse.rbxlx
	ls -l build/EggVerse.rbxlx
}

case "${1:-all}" in
all)
	format
	lint
	typecheck
	test_
	build
	;;
format) format ;;
format-fix) format_fix ;;
lint) lint ;;
typecheck) typecheck ;;
test) test_ ;;
build) build ;;
*)
	echo "Unknown step: $1" >&2
	exit 2
	;;
esac

printf '\nAll requested checks passed.\n'
