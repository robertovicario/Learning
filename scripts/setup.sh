#!/usr/bin/env bash

# =========================
# Methods
# =========================

setup() {

    # Operations
    printer -setup "Setting up the project..."
    git submodule update --init --recursive
    if [[ ! -x .venv/bin/python ]]; then
        uv venv --allow-existing --cache-dir .venv/uv-cache .venv
    fi
    uv pip install --quiet --cache-dir .venv/uv-cache \
        --python .venv/bin/python -r packages/main.txt

    # Handler
    handler 0
}

# -------------------------