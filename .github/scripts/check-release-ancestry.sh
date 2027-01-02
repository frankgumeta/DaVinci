#!/bin/bash

set -euo pipefail

if ! git merge-base --is-ancestor "$1" refs/remotes/origin/main; then
    echo "Release commit $1 must belong to the history of origin/main" >&2
    exit 1
fi
