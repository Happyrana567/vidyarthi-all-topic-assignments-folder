#!/bin/bash

usage() {
    echo "Usage:"
    echo "./gitTags.sh -t <tag_name>"
    echo "./gitTags.sh -l"
    echo "./gitTags.sh -d <tag_name>"
    exit 1
}

case "$1" in

    -t)
        if [ -z "$2" ]; then
            usage
        fi

        git tag "$2"
        ;;

    -l)
        git tag
        ;;

    -d)
        if [ -z "$2" ]; then
            usage
        fi

        git tag -d "$2"
        ;;

    *)
        usage
        ;;

esac
