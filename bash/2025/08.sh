#!/usr/bin/env bash

p1() {
    local -a nodes
    mapfile -t nodes < "${1}"

    # local max_cons
    # (( max_cons = ${#nodes[@]} == 1000 ? 1000 : 10 ))

    # get distances to all other nodes
    local -a ipos jpos dpos dist
    local i j d
    for (( i = 0; i < ${#nodes[@]}; i++ )); do
        IFS=',' read -ra ipos <<< "${nodes[i]}"
        for (( j = 0; j < ${#nodes[@]}; i++ )); do
            (( i == j )) && continue
            IFS=',' read -ra jpos <<< "${nodes[j]}"

            dpos=(
                "$(( (ipos[0] - jpos[0]) ** 2 ))"
                "$(( (ipos[1] - jpos[1]) ** 2 ))"
                "$(( (ipos[2] - jpos[2]) ** 2 ))"
            )
            (( d = ${dpos[0]#-} + ${dpos[1]#-} + ${dpos[2]#-} ))
            dist["${i}"]+=("${j}:${d}," )
        done
    done
    unset ipos jpos dpos


}

main() {
    set -- "${1:-/dev/stdin}"
    p1 "${1}"
    # p2 "${1}"
}

main "${@}"
