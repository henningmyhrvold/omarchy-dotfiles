#!/usr/bin/env bash
set -euo pipefail

# Omarchy Software Removal Script
# Removes pre-installed software you don't need, using omarchy's own commands.

PACKAGES=(
    kdenlive
    obs-studio
    xournalpp
)

WEBAPPS=(
    Basecamp
    "Google Contacts"
    "Google Messages"
    "Google Photos"
    HEY
    WhatsApp
    X
    Zoom
    YouTube
)

TUIS=(
    "Disk Usage"
)

echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
echo "  Omarchy Software Cleanup"
echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
echo ""
echo "Packages to remove:  ${PACKAGES[*]}"
echo ""
echo "Webapps to remove:   ${WEBAPPS[*]}"
echo ""
echo "TUIs to remove:      ${TUIS[*]}"
echo ""
echo "Terminal will be switched to Ghostty."
echo ""

read -p "Proceed? (y/N) " -n 1 -r
echo ""
[[ ! $REPLY =~ ^[Yy]$ ]] && { echo "Aborted."; exit 0; }

echo ""
echo "━━━ Switching Terminal to ghostty ━━━"
omarchy install terminal ghostty
command -v ghostty >/dev/null
omarchy default terminal ghostty

echo ""
echo "━━━ Removing Webapps ━━━"
for app in "${WEBAPPS[@]}"; do
    OMARCHY_REMOVE_NOTIFY=false omarchy webapp remove "$app"
done

echo ""
echo "━━━ Removing TUIs ━━━"
for app in "${TUIS[@]}"; do
    OMARCHY_REMOVE_NOTIFY=false omarchy tui remove "$app"
done

echo ""
echo "━━━ Removing Packages ━━━"
omarchy pkg drop "${PACKAGES[@]}"

echo ""
echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
echo "  Cleanup Complete!"
echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
echo ""
