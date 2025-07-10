#!/bin/bash
source "$(dirname "$BASH_SOURCE")/colors.sh"

resource_monitor() {
    clear
    btop 2>/dev/null || top
} 