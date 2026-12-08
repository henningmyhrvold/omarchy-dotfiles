#!/usr/bin/env bash
set -euo pipefail

# Replace Omarchy branding with the Arch logo
#
# 1. SCREENSAVER + TERMINAL PRESENTATION BRANDING (ASCII text)
#    ~/.config/omarchy/branding/screensaver.txt
#
# 2. BOOT SPLASH (disk unlock, boot progress, login screen)
#    Omarchy 4.6+ draws it with its own initramfs hook, omarchy-splash
#    (Quickshell in the boot image), in place of Plymouth. The logo is the
#    vector wordmark in $OMARCHY_PATH/default/splash/ui/Logo.qml, so this
#    installs logo/splash/Logo.qml, a drop-in with the Arch mark, and rebuilds
#    the boot images. Package-owned: an omarchy-settings update reverts it;
#    re-run this script afterwards.
#
#    Older Omarchy 4 releases that still boot with Plymouth get the PNG in
#    /usr/share/plymouth/themes/omarchy/logo.png instead.
#
# 3. SHUTDOWN / REBOOT SCREEN
#    Plymouth and the shell's fade-out cover (ShutdownCover.qml) both show
#    /var/lib/omarchy/login/shutdown.png, a 180x180 icon that
#    /usr/bin/omarchy-theme-set-splash-icon re-renders in the accent color on
#    every theme change. This installs logo/splash/omarchy-theme-set-splash-icon,
#    a drop-in that draws the Arch mark instead, and re-renders the icon now.
#    Package-owned: an omarchy update reverts it; re-run this script afterwards.
#
# Source files:
#   logo/arch.txt          ASCII art for the screensaver
#   logo/splash/Logo.qml   Arch mark for the omarchy-splash boot screen
#   logo/splash/omarchy-theme-set-splash-icon   shutdown icon renderer
#   logo/arch.png          PNG for the legacy Plymouth theme

SCRIPT_DIR=$(dirname "$(realpath "${BASH_SOURCE[0]}")")
LOGO_DIR=$(realpath "$SCRIPT_DIR/../logo")
ASCII_SOURCE="$LOGO_DIR/arch.txt"
SPLASH_SOURCE="$LOGO_DIR/splash/Logo.qml"
PNG_SOURCE="$LOGO_DIR/arch.png"
ICON_SOURCE="$LOGO_DIR/splash/omarchy-theme-set-splash-icon"

OMARCHY_DIR="${OMARCHY_PATH:-/usr/share/omarchy}"
SPLASH_UI="$OMARCHY_DIR/default/splash/ui"
PLYMOUTH_THEME_DIR="/usr/share/plymouth/themes/omarchy"
BRANDING_DIR="$HOME/.config/omarchy/branding"
ICON_RENDERER="/usr/bin/omarchy-theme-set-splash-icon"
SPLASH_COLORS_WRITER="/usr/bin/omarchy-theme-set-splash-colors"
LOGIN_DIR="/var/lib/omarchy/login"
BACKUP_DIR="$HOME/.local/state/omarchy-mods/backups"
STAMP=$(date +%Y%m%d-%H%M%S)

echo "==> [1/3] Screensaver / terminal branding (ASCII art)"
if [[ ! -f "$ASCII_SOURCE" ]]; then
    echo "  ⚠  ASCII source not found: $ASCII_SOURCE (skipping)"
elif cmp -s "$ASCII_SOURCE" "$BRANDING_DIR/screensaver.txt"; then
    echo "  ✔ Already the Arch logo"
else
    mkdir -p "$BRANDING_DIR" "$BACKUP_DIR"
    [[ -f "$BRANDING_DIR/screensaver.txt" ]] &&
        cp "$BRANDING_DIR/screensaver.txt" "$BACKUP_DIR/screensaver.txt.$STAMP"
    cp "$ASCII_SOURCE" "$BRANDING_DIR/screensaver.txt"
    echo "  ✔ Updated $BRANDING_DIR/screensaver.txt"
fi

echo
echo "==> [2/3] Boot splash logo"

# The initramfs HOOKS, read the way omarchy-update-boot-splash reads them.
hooks=$(bash -c 'source <(cat -- /etc/mkinitcpio.conf /etc/mkinitcpio.conf.d/*.conf 2>/dev/null) && echo " ${HOOKS[*]} "')

if [[ $hooks == *" omarchy-splash "* ]]; then
    target="$SPLASH_UI/Logo.qml"
    if [[ ! -f "$SPLASH_SOURCE" ]]; then
        echo "  ⚠  Splash logo not found: $SPLASH_SOURCE (skipping)"
    elif [[ ! -f "$target" ]] ||
        ! grep -q 'property color color' "$target" ||
        ! grep -q '^  Logo {' "$SPLASH_UI/Splash.qml"; then
        # The splash also draws the disk unlock prompt: never install a logo
        # into a splash whose layout no longer matches what it was written for.
        echo "  ⚠  $SPLASH_UI no longer has the Logo.qml this replacement was written for."
        echo "     Skipping so the boot/unlock screen is not broken; update logo/splash/Logo.qml."
    elif cmp -s "$SPLASH_SOURCE" "$target"; then
        echo "  ✔ Arch logo already installed in the splash"
        echo "    (if boot still shows Omarchy, run: sudo omarchy-update-boot-splash)"
    else
        mkdir -p "$BACKUP_DIR"
        cp "$target" "$BACKUP_DIR/Logo.qml.$STAMP"
        echo "  Backup saved: $BACKUP_DIR/Logo.qml.$STAMP"
        sudo install -m 644 "$SPLASH_SOURCE" "$target"
        echo "  ✔ Splash logo replaced"
        echo "  Rebuilding boot images (takes a minute)..."
        sudo omarchy-update-boot-splash
        echo "  ✔ Boot images rebuilt"
    fi
elif [[ -d "$PLYMOUTH_THEME_DIR" && -f "$PNG_SOURCE" ]]; then
    if cmp -s "$PNG_SOURCE" "$PLYMOUTH_THEME_DIR/logo.png"; then
        echo "  ✔ Arch logo already installed in Plymouth"
    else
        mkdir -p "$BACKUP_DIR"
        [[ -f "$PLYMOUTH_THEME_DIR/logo.png" ]] &&
            cp "$PLYMOUTH_THEME_DIR/logo.png" "$BACKUP_DIR/plymouth-logo.png.$STAMP"
        sudo install -m 644 "$PNG_SOURCE" "$PLYMOUTH_THEME_DIR/logo.png"
        echo "  ✔ Plymouth logo replaced; rebuilding boot images..."
        # Same choice omarchy-update-boot-splash makes: plain mkinitcpio only
        # when Omarchy manages no boot images (it has no presets otherwise).
        if [[ $(omarchy-boot-backend) == none ]]; then
            sudo mkinitcpio -P
        else
            sudo omarchy-boot-rebuild
        fi
        echo "  ✔ Boot images rebuilt"
    fi
else
    echo "  ⚠  Neither the omarchy-splash hook nor the Plymouth theme was found (skipping)"
fi

echo
echo "==> [3/3] Shutdown / reboot logo"
if [[ ! -f "$ICON_SOURCE" ]]; then
    echo "  ⚠  Shutdown icon renderer not found: $ICON_SOURCE (skipping)"
elif [[ ! -f "$ICON_RENDERER" ]] ||
    ! grep -q 'Usage: omarchy-theme-set-splash-icon <accent> <output>' "$ICON_RENDERER" ||
    ! grep -q 'omarchy-theme-set-splash-icon "$accent"' "$SPLASH_COLORS_WRITER" 2>/dev/null; then
    # Only replace the renderer while Omarchy still calls it the way this
    # drop-in expects; otherwise the shutdown screen could lose its icon.
    echo "  ⚠  $ICON_RENDERER is no longer the renderer this replacement was written for."
    echo "     Skipping; update logo/splash/omarchy-theme-set-splash-icon."
else
    if cmp -s "$ICON_SOURCE" "$ICON_RENDERER"; then
        echo "  ✔ Arch shutdown icon renderer already installed"
    else
        mkdir -p "$BACKUP_DIR"
        cp "$ICON_RENDERER" "$BACKUP_DIR/omarchy-theme-set-splash-icon.$STAMP"
        echo "  Backup saved: $BACKUP_DIR/omarchy-theme-set-splash-icon.$STAMP"
        sudo install -m 755 "$ICON_SOURCE" "$ICON_RENDERER"
        echo "  ✔ Shutdown icon renderer replaced"
    fi

    # Re-render the current icon in the theme's accent, as the colors writer
    # would on the next theme change.
    accent=$(sed -n 's/^accent=#\([0-9a-f]\{6\}\)$/\1/p' "$LOGIN_DIR/colors" 2>/dev/null)
    if [[ -n $accent ]]; then
        icon_tmp=$(mktemp --suffix=.png)
        "$ICON_RENDERER" "$accent" "$icon_tmp"
        if cmp -s "$icon_tmp" "$LOGIN_DIR/shutdown.png"; then
            echo "  ✔ Shutdown icon already the Arch logo"
        else
            sudo install -m 644 -o root -g root "$icon_tmp" "$LOGIN_DIR/shutdown.png"
            echo "  ✔ Shutdown icon re-rendered: $LOGIN_DIR/shutdown.png"
        fi
        rm -f "$icon_tmp"
    else
        echo "  ⚠  No theme colors in $LOGIN_DIR/colors yet; the icon is rendered on the next theme change."
    fi
fi

echo
echo "Done. Re-run after an Omarchy update reverts the boot splash or shutdown logo."
