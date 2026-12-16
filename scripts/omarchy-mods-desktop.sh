#!/usr/bin/env bash
# Apply the user-level desktop from local checkouts. No package/service changes.
set -euo pipefail
SCRIPT_DIR=$(dirname "$(realpath "${BASH_SOURCE[0]}")")
DOTFILES_DIR=$(dirname "$SCRIPT_DIR")
THEME_DIR=${SPECTRA_THEME_DIR:-$(dirname "$DOTFILES_DIR")/omarchy-spectra-theme}
export OMARCHY_PATH=${OMARCHY_PATH:-/usr/share/omarchy}

[[ $(omarchy version) == 4.* ]] || { echo 'This setup requires Omarchy 4.' >&2; exit 1; }
[[ -n ${HYPRLAND_INSTANCE_SIGNATURE:-} ]] || { echo 'Run this in your Omarchy desktop session.' >&2; exit 1; }
[[ -f "$THEME_DIR/shell.toml" ]] || { echo "Spectra checkout missing: $THEME_DIR" >&2; exit 1; }

mkdir -p "$HOME/.config/omarchy/themes"
ln -sfnT "$(realpath "$THEME_DIR")" "$HOME/.config/omarchy/themes/spectra"
bash "$SCRIPT_DIR/omarchy-mods-hyprland-global.sh"
python "$SCRIPT_DIR/config-edit.py" "$HOME/.config/hypr/looknfeel.lua" "$DOTFILES_DIR/hypr/looknfeel.lua" omarchy-dotfiles-glass
# Appended to the end of hyprland.lua so it loads after Omarchy's toggles.
python "$SCRIPT_DIR/config-edit.py" "$HOME/.config/hypr/hyprland.lua" "$DOTFILES_DIR/hypr/blur.lua" omarchy-dotfiles-blur
hyprctl reload
errors=$(hyprctl configerrors)
[[ -z ${errors//[[:space:]]/} ]] || { echo "$errors" >&2; exit 1; }

# Open zsh in herdr panes, like the theme's ghostty.conf does in Ghostty; the
# login shell stays bash. Reapplied here because `omarchy refresh herdr`
# restores Omarchy's config.
HERDR_CONFIG="$HOME/.config/herdr/config.toml"
HERDR_SHELL='default_shell = "/usr/bin/zsh"'
if ! grep -qxF "$HERDR_SHELL" "$HERDR_CONFIG"; then
    sed -i "/^\[terminal\]$/a $HERDR_SHELL" "$HERDR_CONFIG"
    omarchy restart herdr
fi

omarchy theme set spectra
hyprctl reload
errors=$(hyprctl configerrors)
[[ -z ${errors//[[:space:]]/} ]] || { echo "$errors" >&2; exit 1; }
bash "$SCRIPT_DIR/omarchy-mods-lock.sh"
echo 'Spectra desktop applied.'
