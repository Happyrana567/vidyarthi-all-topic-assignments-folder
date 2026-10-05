#!/bin/bash

usage() {
    echo "Usage: $0 <template-file> key=value [key=value ...]"
    exit 1
}

# Minimum arguments check
[[ $# -lt 2 ]] && usage

templateFile="$1"

# File existence check
if [[ ! -f "$templateFile" ]]; then
    echo "Error: Template file '$templateFile' not found."
    exit 1
fi

# Display template content (temporary)
#cat "$templateFile"

# Read template into a variable
content=$(cat "$templateFile")

# Remove template filename from argument list
shift

# Replace all placeholders
for arg in "$@"
do
    key="${arg%%=*}"
    value="${arg#*=}"

    content=$(echo "$content" | sed "s|{{${key}}}|${value}|g")
done

# Print final output
echo "$content"
