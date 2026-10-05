#!/bin/bash

LOGFILE="logs/process_manager.log"

while true
do
    echo "$(date): Sample Service Running..." >> "$LOGFILE"
    sleep 5
done
