#!/bin/bash

usage() {
    echo "Usage:"
    echo "./gitBranches.sh -l"
    echo "./gitBranches.sh -b <branch_name>"
    echo "./gitBranches.sh -d <branch_name>"
    echo "./gitBranches.sh -m -1 <branch1> -2 <branch2>"
    echo "./gitBranches.sh -r -1 <branch1> -2 <branch2>"
    exit 1
}

case "$1" in

    -l)
        git branch --format='%(refname:short)'
        ;;

    -b)
        if [ -z "$2" ]; then
            usage
        fi

        git switch -c "$2"
        ;;

    -d)
        if [ -z "$2" ]; then
            usage
        fi

        git branch -d "$2"
        ;;

    -m)
        source_branch=""
        target_branch=""

        shift

        while [ $# -gt 0 ]; do
            case "$1" in
                -1)
                    source_branch="$2"
                    shift 2
                    ;;
                -2)
                    target_branch="$2"
                    shift 2
                    ;;
                *)
                    usage
                    ;;
            esac
        done

        if [ -z "$source_branch" ] || [ -z "$target_branch" ]; then
            usage
        fi

        current_branch=$(git branch --show-current)

        if [ "$current_branch" != "$target_branch" ]; then
            git switch "$target_branch" || exit 1
        fi

        git merge "$source_branch"
        ;;

    -r)
        source_branch=""
        target_branch=""

        shift

        while [ $# -gt 0 ]; do
            case "$1" in
                -1)
                    source_branch="$2"
                    shift 2
                    ;;
                -2)
                    target_branch="$2"
                    shift 2
                    ;;
                *)
                    usage
                    ;;
            esac
        done

        if [ -z "$source_branch" ] || [ -z "$target_branch" ]; then
            usage
        fi

        current_branch=$(git branch --show-current)

        if [ "$current_branch" != "$source_branch" ]; then
            git switch "$source_branch" || exit 1
        fi

        git rebase "$target_branch"
        ;;

    *)
        usage
        ;;

esac
