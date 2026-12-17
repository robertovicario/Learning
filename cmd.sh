#!/usr/bin/env bash

# =========================
# Environment
# =========================

set -euo pipefail
cd "$(dirname "${BASH_SOURCE[0]}")" || exit 1

# =========================
# Dependencies
# =========================

source "scripts/dist.sh"
source "scripts/setup.sh"
source "scripts/utils.sh"

# =========================
# Handlers
# =========================

usage() {
    cat <<EOF

1. Usage:
    - bash $0 <command>

2. Commands:
    - [${ICON_SETUP}] setup
    - [${ICON_START}] dist

EOF
    exit 1
}

case "${1:-}" in
    setup)
        setup
        ;;
    dist)
        dist
        ;;
    *)
        usage
        ;;
esac

# -------------------------