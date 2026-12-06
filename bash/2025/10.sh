#!/usr/bin/env bash

p1() {
    :
}

p2() {
    :
}

main() {
    set -- "${1:-/dev/stdin}"
    p1 "${1}"
    p2 "${2}"
}

main "${@}"
