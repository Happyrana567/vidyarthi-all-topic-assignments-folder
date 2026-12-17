#!/bin/bash

usage() {
    echo "Usage:"
    echo "./gitCommitReport.sh -u <repo_url> -d <days>"
    exit 1
}

REPO_URL=""
DAYS=""

while [ $# -gt 0 ]; do
    case "$1" in
        -u)
            REPO_URL="$2"
            shift 2
            ;;
        -d)
            DAYS="$2"
            shift 2
            ;;
        *)
            usage
            ;;
    esac
done

if [ -z "$REPO_URL" ] || [ -z "$DAYS" ]; then
    usage
fi

if ! [[ "$DAYS" =~ ^[0-9]+$ ]]; then
    echo "Error: days must be a positive integer."
    exit 1
fi

TEMP_DIR=$(mktemp -d)
REPO_DIR="$TEMP_DIR/repo"
REPORT_FILE="commit_report.csv"

cleanup() {
    rm -rf "$TEMP_DIR"
}

trap cleanup EXIT

echo "Cloning repository..."

if ! git clone -q "$REPO_URL" "$REPO_DIR"; then
    echo "Error: failed to clone repository."
    exit 1
fi

cd "$REPO_DIR" || exit 1

csv_escape() {
    local value="$1"
    value="${value//\"/\"\"}"
    printf '"%s"' "$value"
}

echo "Commit ID,Author Name,Author Email,Commit Message,Changed Files,JIRA Valid" > "$OLDPWD/$REPORT_FILE"

git log --since="$DAYS days ago" --format='%H' | while read -r COMMIT_ID
do
    AUTHOR_NAME=$(git show -s --format='%an' "$COMMIT_ID")
    AUTHOR_EMAIL=$(git show -s --format='%ae' "$COMMIT_ID")
    COMMIT_MESSAGE=$(git show -s --format='%s' "$COMMIT_ID")

    CHANGED_FILES=$(git diff-tree --no-commit-id --name-only -r -m "$COMMIT_ID" |
    sed '/^$/d' |
    sort -u |
    paste -sd ';' -)

    if [[ "$COMMIT_MESSAGE" =~ ^JIRA-[0-9]+: ]]; then
        JIRA_VALID="YES"
    else
        JIRA_VALID="NO"
    fi

    printf '%s,%s,%s,%s,%s,%s\n' \
        "$(csv_escape "$COMMIT_ID")" \
        "$(csv_escape "$AUTHOR_NAME")" \
        "$(csv_escape "$AUTHOR_EMAIL")" \
        "$(csv_escape "$COMMIT_MESSAGE")" \
        "$(csv_escape "$CHANGED_FILES")" \
        "$(csv_escape "$JIRA_VALID")" \
        >> "$OLDPWD/$REPORT_FILE"

done

echo
echo "Commit report generated successfully."
echo "Report: $OLDPWD/$REPORT_FILE"
