#!/usr/bin/env bash
# @name 2026-01

# @description Get frequency of IDs as a sparse array
# @arg $1 string Output array name/reference
# @exitcode 0
# @internal
__get_counts() {
    local -n out="${1}"

    local line
    while read -r line; do
        ((out[line]++))
    done

    return 0
}

# @description Get most frequent ID from array
# @arg $1 string ID count sparse array name/reference
# @stdout ID
# @exitcode 0
# @internal
__top1() {
    local -n map="${1}"

    local top
    top="0"

    local id
    for id in "${!map[@]}"; do
        ((map[id] > map[top])) \
            && top="${id}"
    done

    printf '%d\n' "${top}"
    return 0
}

# @description Get 3 most frequent IDs from array
# @arg $1 string ID count sparse array name/reference
# @stdout IDs
# @exitcode 0
# @internal
__top3() {
    local -n map="${1}"

    for _ in {0..2}; do
        local top
        top="0"

        local id
        for id in "${!map[@]}"; do
            ((map[id] > map[top])) \
                && top="${id}"
        done
        printf '%d\n' "${top}"
        unset "map[${top}]"
    done

    return 0
}

# @description Get 3 least frquent IDs from array
# @arg $1 string ID count sparse array name/reference
# @arg $2 number? Most frequent ID in array (optional)
# @stdout IDs
# @exitcode 0
# @internal
__bot3() {
    local -n map="${1}"

    local start
    start="${2:-nil}"
    [[ "${start}" == "nil" ]] \
        && start="$(__top1 "${1}")"

    for _ in {0..2}; do
        local bot
        bot="${start}"

        local id
        for id in "${!map[@]}"; do
            ((map[id] < map[bot])) \
                && bot="${id}"
        done
        printf '%d\n' "${bot}"
        unset "map[${bot}]"
    done

    return 0
}

# @description Part-One solution
# @arg $1 Input file, else use stdin
# @stdin Input file
# @stdout P1 result
# @exitcode 0
p1() {
    set -- "${1:-/dev/stdin}"

    local -a counts
    __get_counts 'counts' < "${1}"

    local -a list
    mapfile -t list < <(__top3 'counts')

    printf '%d\n' "$((list[0] * list[1] * list[2]))"
    return 0
}

# @description Part-Two solution
# @arg $1 Input file, else use stdin
# @stdin Input file
# @stdout P2 result
# @exitcode 0
p2() {
    set -- "${1:-/dev/stdin}"

    local -a counts
    __get_counts 'counts' < "${1}"

    local -t list
    mapfile -t list < <(__bot3 'counts')

    printf '%d\n' "$((list[0] * list[1] * list[2]))"
    return 0
}

# @description Combined Part-One & Part-Two solution
# @arg $1 Input file, else use stdin
# @stdin Input file
# @stdout P1 & P2 results
# @exitcode 0
both() {
    set -- "${1:-/dev/stdin}"

    local -a counts p1 p2
    __get_counts 'counts' < "${1}"
    mapfile -t p1 < <(__top3 'counts')
    mapfile -t p2 < <(__bot3 'counts' "${top[0]}")

    printf '%d\n' \
        "$((p1[0] * p1[1] * p1[2]))" \
        "$((p2[0] * p2[1] * p2[2]))" \
        ;
    return 0
}
