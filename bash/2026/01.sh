#!/usr/bin/env bash
# @name 2026-01

# @description Sort IDs by decending frequency
# @noargs
# @stdin Input
# @stdout IDs
# @internal
__by_count() {
    local -a counts

    local id
    while read -r id; do
        ((counts[id]++))
    done

    while ((${#counts[@]} > 0)); do
        local top
        top="0"

        for id in "${!counts[@]}"; do
            ((counts[id] > counts[top])) \
                && top="${id}"
        done
        printf '%d\n' "${top}"
        unset "counts[${top}]"
    done
}

# @description Combined P1 & P2
# @arg $1 Input file
# @stdout P1 & P2 results
both() {
    local -a list
    mapfile -t list < <(__by_count < "${1}")
    printf '%d\n' \
        "$((list[0] * list[1] * list[2]))" \
        "$((list[-1] * list[-2] * list[-3]))" \
        ;
}

# @internal
main() {
    set -- "${1:-/dev/stdin}"
    both "${1}"
}

main "${@}"
