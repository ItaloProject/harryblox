#!/usr/bin/env bash
# Roda os testes. O luau.exe não carrega módulos de caminhos com acento (como
# "Área de Trabalho"), por isso copiamos src/ e tests/ para uma pasta temporária.
set -e
cd "$(dirname "$0")/.."
LUAU="${LUAU:-$HOME/tools/luau/luau.exe}"
work="$(mktemp -d)"
trap 'rm -rf "$work"' EXIT
cp -r src tests "$work/"
cd "$work"
for t in tests/*.test.luau; do
	"$LUAU" "$t"
done
