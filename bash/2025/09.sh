#!/usr/bin/env bash

p1() {
    local -a tiles
    mapfile -t tiles < "${1}"

    local max area
    local i ix iy j jx jy x y
    for (( i = 0; i < (${#tiles[@]} - 1); i++ )); do
        (( ix = ${tiles[i]%,*}, iy = ${tiles[i]#*,} ))
        for (( j = i + 1; j < ${#tiles[@]}; j++ )); do
            (( jx = ${tiles[j]%,*}, jy = ${tiles[j]#*,} ))
            (( x = ix - jx + 1, y = iy - jy + 1 ))
            (( area = ${x#-} * ${y#-} ))
            (( area > max )) && max="${area}"
        done
    done

    printf '%d\n' "${max}"
}

p2() {
    local -a tiles
    mapfile -t tiles < "${1}"

    local -a edges
    local i ix iy j jx jy x y
    for (( i = 0, j = 1; j < ${#tiles[@]}; i++, j++ )); do
        (( ix = ${tiles[i]%,*}, iy = ${tiles[i]#*,} ))
        (( jx = ${tiles[j]%,*}, jy = ${tiles[j]#*,} ))
        :
    done
}

main() {
    set -- "${1:-/dev/stdin}"
    p1 "${1}"
    p2 "${2}"
}

main "${@}"
