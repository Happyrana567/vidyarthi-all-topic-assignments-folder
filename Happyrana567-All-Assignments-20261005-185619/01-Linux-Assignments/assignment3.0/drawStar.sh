#!/bin/bash
# drawStar.sh - draws a star pattern
# Usage: ./drawStar.sh <size> <type>

size=$1
type=$2

if [ -z "$size" ] || [ -z "$type" ]; then
    echo "Usage: $0 <size> <type t1-t7>"
    exit 1
fi

print_spaces() {
    local n=$1
    local j
    for ((j=0; j<n; j++)); do printf " "; done
}

print_stars() {
    local n=$1
    local j
    for ((j=0; j<n; j++)); do printf "*"; done
}

case "$type" in
    t1)
        # right-aligned increasing triangle
        for ((i=1; i<=size; i++)); do
            print_spaces $((size - i))
            print_stars $i
            printf "\n"
        done
        ;;
    t2)
        # left-aligned increasing triangle
        for ((i=1; i<=size; i++)); do
            print_stars $i
            printf "\n"
        done
        ;;
    t3)
        # centered pyramid
        for ((i=1; i<=size; i++)); do
            print_spaces $((size - i))
            print_stars $((2*i - 1))
            printf "\n"
        done
        ;;
    t4)
        # left-aligned decreasing triangle
        for ((i=size; i>=1; i--)); do
            print_stars $i
            printf "\n"
        done
        ;;
    t5)
        # right-aligned decreasing triangle
        for ((i=size; i>=1; i--)); do
            print_spaces $((size - i))
            print_stars $i
            printf "\n"
        done
        ;;
    t6)
        # decreasing inverted pyramid (half)
        for ((row=1; row<=size; row++)); do
            print_spaces $((row - 1))
            print_stars $((2*(size - row + 1) - 1))
            printf "\n"
        done
        ;;
    t7)
        # diamond: t3 followed by reverse of t6 rows 2..size
        for ((i=1; i<=size; i++)); do
            print_spaces $((size - i))
            print_stars $((2*i - 1))
            printf "\n"
        done
	for ((row=2; row<=size; row++)); do
            print_spaces $((row - 1))
            print_stars $((2*(size - row + 1) - 1))
            printf "\n"
        done
        ;;
    *)
        echo "Unknown type: $type. Valid types are t1-t7."
        exit 1
        ;;
esac
