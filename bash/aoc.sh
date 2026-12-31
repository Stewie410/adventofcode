#!/usr/bin/env bash
# shellcheck disable=SC1091
# @name AOC
# @brief AOC Solution runner
# @description
#   Run AOC solutions against static test/puzzle input

# @section Include
# @description Source library functions

# log()
# shellcheck disable=SC2034
{
    SCRIPT_NAME="${BASH_SOURCE[0]##*/}"
    LOG_FILE="/dev/null"
    LOG_NO_LOCK="1"
    source "${BASH_LIB}/log/bash.sh" \
        || exit 1
    if ! log.init; then
        printf 'Failed to init logger!\n' >&2
        exit 1
    fi
}

# @description Post-run cleanup
# @noargs
# @internal
__cleanup() {
    set -- "$?"
    log.cleanup &> /dev/null
    exit "${1}"
}

# @description Normalize/resolve path(s)
# @arg $@ string Paths
# @stdout Normalized path(s)
# @stderr Log message on error
# @exitcode 0 Resolved all paths
# @exitcode 1 Failed to resolve at least 1 path
# @internal
__realpath() {
    local nok
    while (($# > 0)); do
        if ! realpath --canonicalize-missing "${1}" 2> /dev/null; then
            nok="1"
            log err "Failed to normalize path: ${1}" >&2
        fi
        shift
    done
    return "${nok:-0}"
}

# @description Print help text
# @stdout
# @exitcode 0
show_help() {
    cat << EOF
AOC Solution Runner

USAGE: ${SCRIPT_NAME} [OPTIONS] YYYY DD

OPTIONS:
    -h, --help          Show this help message
    -D, --debug         Enable debug output to stderr
    -f, --file PATH     Use PATH as input file, instead of static test/data
    -t, --test          Run solution against test data
    -1, --part-one      Only run part-one solution
    -2, --part-two      Only run part-two solution
EOF
}

# @description parse args & perform setup opts
# @arg $@ any Script args
# @set LOG_DEBUG "1" if -D|--debug option used
# @set test boolean If "1", run solution against static test data (YYYY/test/DD)
# @set part number If 1-2, only run part 1-2 of solution; else run both parts
# @set input_file string Run solution against custom input file, instead of static test/data
# @set year number Solution year
# @set day number Solution day, will prefix `0` for single-digit days if needed
# @exitcode 0 Successfully setup
# @exitcode 1 Failed to setup
# @see show_help()
# @internal
__setup() {
    test="0"
    part="0"

    local -a gopts
    gopts=(
        --options 'hDf:t12'
        --longoptions 'help,debug,file:,test,part-one,part-two'
        --name "${SCRIPT_NAME}"
    )

    local opts
    if ! opts="$(getopt "${gopts[@]}" -- "${@}")"; then
        log emerg "Setup: Failed to parse args!" >&2
        return 1
    fi
    eval set -- "${opts}"

    while true; do
        case "${1}" in
        "-h" | "--help")
            show_help
            exit 0
            ;;
        "-D" | "--debug")
            export LOG_DEBUG="1"
            ;;
        "-f" | "--file")
            if ! input_file="$(__realpath "${2}")"; then
                log emerg "Setup: Bad -f|--file path: ${2}"
                return 1
            fi
            shift
            ;;
        "-t" | "--test")
            test="1"
            ;;
        "-1" | "--part-one")
            part="1"
            ;;
        "-2" | "--part-two")
            part="2"
            ;;
        "--")
            shift
            break
            ;;
        *)
            break
            ;;
        esac
        shift
    done

    if (($# < 2)); then
        log emerg "Setup: Must specify YYYY & DD!"
        show_help >&2
        return 1
    elif ((${#1} < 4)); then
        log err "Setup: Year must be specified as 'YYYY'!"
        return 1
    fi

    local date
    if ! date="$(date --date="${1}-12-${2}" '+%Y-%d')"; then
        log emerg "Setup: Failed to parse year & date: ${*}"
        return 1
    fi

    year="${date%-*}"
    day="${date#*-}"

    return 0
}

# @option -h | --help Show this help message
# @option -D | --debug Enable debug output to stderr
# @option -f <PATH> | --file <PATH> Use PATH as input file, instead of static test/data
# @option -t | --test Run solution against static test data
# @option -1 | --part-one Only run part-one solution
# @option -2 | --part-two Only run part-two solution
# @see __setup()
# @see show_help()
# @internal
main() {
    local test part year day input_file
    __setup "${@}" \
        || exit 1

    local solution
    solution="$(__realpath "${BASH_SOURCE[0]%/*}")/${year}/${day}.sh" \
        || return 1

    if [[ -z "${input_file}" ]]; then
        input_file="${solution%/*}/data/${day}"
        ((test == 1)) \
            && input_file="${solution%/*}/test/${day}"
    fi

    if ! [[ -s "${input_file}" ]]; then
        log crit "Input file is missing or empty: ${input_file}"
        return 1
    fi

    # shellcheck disable=SC1090
    source "${solution}"

    case "${part}" in
    0)
        both < "${input_file}" \
            || return 1
        ;;
    1)
        p1 < "${input_file}" \
            || return 1
        ;;
    2)
        p2 < "${input_file}" \
            || return 1
        ;;
    esac

    return 0
}

trap __cleanup EXIT

main "${@}"
