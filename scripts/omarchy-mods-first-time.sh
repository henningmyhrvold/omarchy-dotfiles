#!/usr/bin/env bash
# Interactive post-install entry point; works from any working directory.
set -euo pipefail
SCRIPT_DIR=$(dirname "$(realpath "${BASH_SOURCE[0]}")")
if [[ ${1:-} == --desktop-only ]]; then
    shift
    exec bash "$SCRIPT_DIR/omarchy-mods-desktop.sh" "$@"
fi
if (( $# )); then
    echo 'Usage: omarchy-mods-first-time.sh [--desktop-only]' >&2
    exit 1
fi
trap 'echo "Setup stopped at line $LINENO. Fix the error above and rerun; completed desktop edits are idempotent." >&2' ERR

[[ $(omarchy version) == 4.* ]] || { echo 'Omarchy 4 is required.' >&2; exit 1; }
THEME_DIR=${SPECTRA_THEME_DIR:-$(dirname "$(dirname "$SCRIPT_DIR")")/omarchy-spectra-theme}
if [[ ! -d "$THEME_DIR" ]]; then
    # The theme repo belongs to the same account this checkout was cloned from.
    origin=$(git -C "$SCRIPT_DIR" remote get-url origin)
    theme_origin=${origin/omarchy-dotfiles/omarchy-spectra-theme}
    [[ $theme_origin != "$origin" ]] || { echo "Cannot work out the theme repo from: $origin" >&2; exit 1; }
    git clone "$theme_origin" "$THEME_DIR"
fi
export SPECTRA_THEME_DIR="$THEME_DIR"

sudo systemctl enable --now sshd
bash "$SCRIPT_DIR/omarchy-mods-desktop.sh"
bash "$SCRIPT_DIR/omarchy-mods-cleanup.sh"
bash "$SCRIPT_DIR/omarchy-mods-branding.sh"
bash "$SCRIPT_DIR/omarchy-mods-bar-logo.sh"
bash "$SCRIPT_DIR/omarchy-mods-installs.sh"
echo 'Setup complete.'
