#!/usr/bin/env bash
# World-map g_GameState fields: saved world position, field transition
# tuple, and control flags at +0x1834 must reach the host g_GameState
# (world_map_gamestate.h).
set -euo pipefail
cd "$(dirname "$0")/../.."
out="${XENO_TEST_TMP:-$HOME/.cache/xeno/port}/world_map_gamestate_sync_test"
mkdir -p "$(dirname "$out")"
opts=(-O0 -O2)
if cc -fsanitize=undefined -fno-sanitize-recover=all -x c - -o /dev/null >/dev/null 2>&1 <<<'int main(void){return 0;}'; then
    opts+=("-O1 -fsanitize=undefined -fno-sanitize-recover=all")
else
    echo "UBSan runtime not present; running O0/O2 only"
fi
for opt in "${opts[@]}"; do
    # shellcheck disable=SC2086
    cc -std=gnu17 $opt -Wall -Wextra -Werror -DXENO_PC_PORT -Ipc_port/include_shim -Iinclude -Ipc_port/src \
        pc_port/tests/world_map_gamestate_sync_test.c pc_port/src/world_map_helper_8e034.c \
        pc_port/src/world_map_helper_8dff4.c pc_port/src/world_map_helper_73448.c \
        pc_port/src/world_map_mode_selector_73300.c -o "$out"
    "$out"
done
