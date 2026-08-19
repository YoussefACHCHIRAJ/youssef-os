#!/usr/bin/env bash

if ! systemctl is-active --quiet docker; then
    echo '{"text": "", "tooltip": "Docker inactive"}'
    exit 0
fi

count=$(docker ps -q 2>/dev/null | wc -l)

if [ "$count" -eq 0 ]; then
    echo '{"text": ""}'
else
    echo "{\"text\": \"<span size='120%'> </span><span size='85%'>$count</span>\"}"
fi
