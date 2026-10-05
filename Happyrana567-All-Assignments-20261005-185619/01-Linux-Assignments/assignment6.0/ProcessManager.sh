#!/bin/bash

DB="services.db"

OPERATION=""
ALIAS=""
SCRIPT=""
PRIORITY=""

while getopts "o:a:s:p:" opt
do
    case "$opt" in
        o) OPERATION="$OPTARG" ;;
        a) ALIAS="$OPTARG" ;;
        s) SCRIPT="$OPTARG" ;;
        p) PRIORITY="$OPTARG" ;;
    esac
done

register_service() {

    if grep -q "^$ALIAS:" "$DB" 2>/dev/null
    then
        echo "Alias already exists."
        exit 1
    fi

    echo "$ALIAS:$SCRIPT:" >> "$DB"

    echo "Service registered successfully."
}

start_service() {

    ENTRY=$(grep "^$ALIAS:" "$DB")

    if [[ -z "$ENTRY" ]]
    then
        echo "Service not registered."
        exit 1
    fi

    SCRIPT=$(echo "$ENTRY" | cut -d: -f2)

    nohup "$SCRIPT" >/dev/null 2>&1 &

    PID=$!

    sed -i "s|^$ALIAS:.*|$ALIAS:$SCRIPT:$PID|" "$DB"

    echo "Service started with PID $PID"
}

status_service() {

    ENTRY=$(grep "^$ALIAS:" "$DB")

    if [[ -z "$ENTRY" ]]
    then
        echo "Service not found."
        exit 1
    fi

    PID=$(echo "$ENTRY" | cut -d: -f3)

    if ps -p "$PID" >/dev/null 2>&1
    then
        echo "Running"
    else
        echo "Stopped"
    fi
}

kill_service() {

    ENTRY=$(grep "^$ALIAS:" "$DB")

    if [[ -z "$ENTRY" ]]
    then
        echo "Service not found."
        exit 1
    fi

    PID=$(echo "$ENTRY" | cut -d: -f3)

    if kill "$PID" 2>/dev/null
    then
        sed -i "s|^$ALIAS:.*|$ALIAS:$(echo "$ENTRY" | cut -d: -f2):|" "$DB"
        echo "Service stopped."
    else
        echo "Unable to stop service."
    fi
}

priority_service() {

    ENTRY=$(grep "^$ALIAS:" "$DB")

    if [[ -z "$ENTRY" ]]
    then
        echo "Service not found."
        exit 1
    fi

    PID=$(echo "$ENTRY" | cut -d: -f3)

    case "$PRIORITY" in
        high) NICE=-10 ;;
        med) NICE=0 ;;
        low) NICE=10 ;;
        *)
            echo "Priority must be high, med or low."
            exit 1
            ;;
    esac

    renice "$NICE" -p "$PID" >/dev/null 2>&1

    echo "Priority changed."
}

list_services() {

    cut -d: -f1 "$DB"
}

top_service() {

    printf "%-15s %-8s %-10s %-10s %s\n" "Alias" "PID" "State" "Priority" "Script"

    while IFS=: read -r alias script pid
    do

        if [[ -z "$alias" ]]
        then
            continue
        fi

        if ps -p "$pid" >/dev/null 2>&1
        then
            STATE=$(ps -p "$pid" -o stat=)
            NICE=$(ps -p "$pid" -o ni=)
        else
            STATE="Stopped"
            NICE="-"
        fi

        printf "%-15s %-8s %-10s %-10s %s\n" \
        "$alias" "$pid" "$STATE" "$NICE" "$script"

    done < "$DB"
}

case "$OPERATION" in

register)
    register_service
    ;;

start)
    start_service
    ;;

status)
    status_service
    ;;

kill)
    kill_service
    ;;

priority)
    priority_service
    ;;

list)
    list_services
    ;;

top)
    top_service
    ;;

*)
    echo "Usage:"
    echo "./ProcessManager.sh -o register -s <script> -a <alias>"
    echo "./ProcessManager.sh -o start -a <alias>"
    echo "./ProcessManager.sh -o status -a <alias>"
    echo "./ProcessManager.sh -o kill -a <alias>"
    echo "./ProcessManager.sh -o priority -p <high|med|low> -a <alias>"
    echo "./ProcessManager.sh -o list"
    echo "./ProcessManager.sh -o top"
    ;;
esac
