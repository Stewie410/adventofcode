#!/usr/bin/env bash
# @name 2026-02

# @description Calculate distance traveled
# @noargs
# @stdin Input
# @stdout Result
p1() {
    local str
    read -r str

    local -a prog
    local i
    for ((i = 0; i < ${#str}; i++)); do
        case "${str:i:1}" in
        "r") prog+=(0) ;;
        "o") prog+=(1) ;;
        "y") prog+=(2) ;;
        "g") prog+=(3) ;;
        "b") prog+=(4) ;;
        "v") prog+=(5) ;;
        esac
    done
    unset str

    local i pos total
    for i in "${prog[@]}"; do
        if ((i == pos)); then
            ((total += 6))
        elif ((i < pos)); then
            ((total += 6 - (pos - i)))
        else
            ((total += i - pos))
        fi
        pos="${i}"
    done

    printf '%d\n' "${total}"
}

# @description Optimize input & calculate distance traveled
# @noargs
# @stdin Input
# @stdout Result
p2() {
    local str
    read -r str

    local -a counts
    local i
    for ((i = 0; i < ${#str}; i++)); do
        case "${str:i:1}" in
        "r") ((counts[0]++)) ;;
        "o") ((counts[1]++)) ;;
        "y") ((counts[2]++)) ;;
        "g") ((counts[3]++)) ;;
        "b") ((counts[4]++)) ;;
        "v") ((counts[5]++)) ;;
        esac
    done
    unset str

    local total
    ((total = counts[0] > 0 ? 6 * counts[0] : 0))

    local pos
    for i in {5..1}; do
        ((counts[i] > 0)) \
            || continue
        ((total += i < pos ? 6 - (pos - i) : i - pos))
        ((total += 6 * (counts[i] - 1)))
        pos="${i}"
    done

    printf '%d\n' "${total}"
}

# @internal
main() {
    set -- "${1:-/dev/stdin}"
    p1 < "${1}"
    p2 < "${1}"
}

main "${@}"
