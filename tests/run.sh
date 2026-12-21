#!/bin/bash
# Builds and runs the tests of src/core (Linux or Mac). SAN=1: with the address and undefined behaviour checks. Arguments go to the test.
set -e -o pipefail
cd "$(dirname "$0")/.."
S=source/GMVoiceFX_gml/extensions/GMVoiceFX/source
O=${OUT:-$(mktemp -d)}; mkdir -p "$O"; [ -n "$OUT" ] || trap 'rm -rf "$O"' EXIT
F="-O2 -g -ffp-contract=off"; [ -n "$SAN" ] && F="-O1 -g -ffp-contract=off -fsanitize=address,undefined -fno-sanitize-recover=undefined"
export F O S
printf '%s\n' $S/third_party/rnnoise/*.c | xargs -P 4 -I{} sh -c 'clang -std=c99 $F -w -include $S/third_party/gmvoicefx_names.h -c $1 -o $O/$(basename $1).o' _ {}
printf '%s\n' $S/src/core/*.cpp tests/core_test.cpp | xargs -P 4 -I{} sh -c 'clang++ -std=c++17 $F -Wall -Wextra -Wshadow -I$S/src -I$S/src/core -isystem $S/third_party -c $1 -o $O/our_$(basename $1).o' _ {}
clang++ $F $O/*.o -o $O/core_test -lm
"$O/core_test" "$@"
