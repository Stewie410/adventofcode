#!/usr/bin/env bash
# @name 2026-03

# @description Combined P1 & P2, "optimized" bf
# @noargs
# @stdin Input grid
# @stdout P1 & P2 results
both() {
    local -a tdx
    local i line width height
    while read -r line; do
        width="${#line}"
        for ((i = 0; i < width; i++)); do
            [[ "${line:i:1}" == "#" ]] \
                && ((tdx[height * width + i] = 1))
        done
        ((height++))
    done

    local -a trees
    trees=("${!tdx[@]}")

    local sq1 sq2
    for ((i = 0; i < ${#trees[@]}; i++)); do
        local ix iy
        ((ix = trees[i] % width, iy = trees[i] / width))

        local j
        for ((j = 0; j < ${#trees[@]}; j++)); do
            ((i == j)) \
                && continue

            local jx jy
            ((jx = trees[j] % width, jy = trees[j] / width))

            # filter
            ((jx > ix)) \
                || continue
            ((jy <= iy)) \
                || break

            local dx dy
            ((dx = jx - ix, dy = iy - jy))

            # p1
            if ((jy == iy && (jy + dy) < width)); then
                ((tdx[(iy + dx) * width + ix] == 1)) \
                    && ((tdx[(jy + dx) * width + jx] == 1)) \
                    && ((sq1++))
            fi

            local kx ky
            ((kx = jx + dy, ky = jy + dx))
            ((kx < width && ky < width)) \
                || continue

            ((tdx[ky * width + kx] == 1)) \
                && ((tdx[(ky + dy) * width + (kx - dx)] == 1)) \
                && ((sq2++))
        done
    done

    printf '%d\n' "${sq1:-0}" "${sq2:-0}"
}

# @internal
main() {
    set -- "${1:-/dev/stdin}"
    both < "${1}"
}

main "${@}"
