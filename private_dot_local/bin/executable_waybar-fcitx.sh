#!/bin/bash
current=$(fcitx5-remote -n 2>/dev/null)
if [[ "$current" == "unikey" ]]; then
    echo "vi"
else
    echo "us"
fi
