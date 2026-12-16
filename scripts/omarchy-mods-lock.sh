#!/usr/bin/env bash
# Show a blurred picture of the desktop behind the lock screen's password box.
#
# Runs a personal copy of Omarchy's lock plugin with omarchy-lock/ applied. The
# copy is rebuilt from the packaged plugin every time, so lock fixes from
# Omarchy still arrive: a post-update hook reruns this script. If the patch no
# longer fits, the packaged lock screen is restored.
set -euo pipefail

DOTFILES_DIR=$(dirname "$(dirname "$(realpath "${BASH_SOURCE[0]}")")")
SOURCE="${OMARCHY_PATH:-/usr/share/omarchy}/shell/plugins/lock"
PLUGIN_ID="${USER:-$(id -un)}.lock"
TARGET="$HOME/.config/omarchy/plugins/$PLUGIN_ID"

[[ -f $SOURCE/Service.qml ]] || { echo "Omarchy lock plugin not found: $SOURCE" >&2; exit 1; }
if [[ $(omarchy-shell lock isLocked 2>/dev/null) == true ]]; then
    echo 'The screen is locked; rerun this after unlocking.' >&2
    exit 1
fi

stage=$(mktemp -d)
trap 'rm -rf "$stage"' EXIT
cp "$SOURCE"/*.qml "$SOURCE"/*.js "$SOURCE"/*.sh "$stage/"
if ! patch --quiet --no-backup-if-mismatch -d "$stage" -p1 < "$DOTFILES_DIR/omarchy-lock/desktop-snapshot.patch"; then
    [[ ! -d $TARGET ]] || omarchy plugin remove "$PLUGIN_ID" --yes
    omarchy-notification-send -u critical 'Lock screen customization skipped' \
        "Omarchy's lock screen changed. Update omarchy-lock/desktop-snapshot.patch." || true
    echo 'The patch does not fit this Omarchy version; using the packaged lock screen.' >&2
    exit 1
fi
install -m 755 "$DOTFILES_DIR/omarchy-lock/desktop-snapshot.sh" "$stage/"

[[ -d $TARGET ]] || omarchy plugin clone omarchy.lock
rm -f "$TARGET"/*.backup-*
if diff -rq --exclude=manifest.json "$stage" "$TARGET" >/dev/null; then
    echo 'Lock screen already up to date.'
else
    cp "$stage"/* "$TARGET/"
    omarchy-restart-shell
    echo 'Lock screen updated.'
fi

python "$DOTFILES_DIR/scripts/config-edit.py" link \
    "$HOME/.config/omarchy/hooks/post-update.d/lock-screen" "$DOTFILES_DIR/scripts/omarchy-mods-lock.sh"
