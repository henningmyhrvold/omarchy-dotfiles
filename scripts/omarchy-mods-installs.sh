#!/usr/bin/env bash
# Install development tools and apps with Omarchy's own installers.
set -euo pipefail

INSTALLS=(
    "dev-env go"
    "dev-env rust"
    "dev-env python"
    "editor vscode"
    "service signal"
    "ai claude"         # Claude desktop
    "ai chatgpt"        # ChatGPT desktop
    "ai herdr"
    "ai hermes"
    "ai cli codex"
    "ai cli opencode"
    "ai cli omp"
)

for item in "${INSTALLS[@]}"; do
    # Unquoted on purpose: each entry is several arguments.
    omarchy install $item
done
