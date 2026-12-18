#!/bin/bash

# Generate controlled CPU load for 10 minutes
timeout 600s bash -c '
for ((i=0; i<$(nproc); i++)); do
    yes > /dev/null &
done
wait
'