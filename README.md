# Omarchy Dotfiles

Personal settings and setup scripts on top of **Omarchy 4**. The `omarchy-playbook`
repo installs packages and links the zsh files; this repo holds the files themselves
and everything that has to run inside the desktop session. The theme is in
`omarchy-spectra-theme`, checked out next to this repo.

## Setting up a machine

Run `omarchy-playbook` first, log in to the desktop, then:

```bash
./scripts/omarchy-mods-first-time.sh
```

It turns on the SSH server and runs the scripts marked "first time" below. It asks
before removing apps.

## Scripts

All of them can be run again safely.

| Script (`scripts/omarchy-mods-…`) | What it does | First time | Needs sudo |
|---|---|---|---|
| `first-time.sh` | Runs the whole setup. `--desktop-only` runs just `desktop.sh` | | yes |
| `desktop.sh` | Theme, blur, keyboard, zsh in herdr, lock screen | yes | no |
| `cleanup.sh` | Removes unwanted apps, makes Ghostty the default terminal | yes | yes |
| `branding.sh` | Arch logo on the boot, unlock and shutdown screens, and the screensaver | yes | yes |
| `bar-logo.sh` | Arch logo in the bar | yes | yes |
| `installs.sh` | Development tools, AI tools and apps | yes | yes |
| `hyprland-global.sh` | Keyboard layouts and touchpad only | via `desktop.sh` | no |
| `lock.sh` | Blurred picture of the desktop on the lock screen | via `desktop.sh` | no |

`config-edit.py` is the helper that adds the `hypr/` settings to Omarchy's own files.

The scripts are written for a fresh Omarchy install and do not make backups.

## After an Omarchy update

- **Arch logos:** an update can bring back Omarchy's own. Run `branding.sh` and
  `bar-logo.sh` again.
- **Lock screen:** reapplied automatically. If you are told it was skipped, Omarchy's
  lock screen changed and `omarchy-lock/desktop-snapshot.patch` needs updating.

## Where to change things

| Setting | File |
|---|---|
| Gaps, borders, shadows, which popups are blurred | `hypr/looknfeel.lua` |
| Blur strength | `hypr/blur.lua` |
| Keyboard layouts, touchpad | `hypr/input.lua` |
| Everything in Ghostty | `ghostty.conf` in `omarchy-spectra-theme`, then `omarchy theme set spectra` |
| Lock screen blur | `omarchy-lock/desktop-snapshot.sh` |
| Apps to remove / install | `scripts/omarchy-mods-cleanup.sh` / `scripts/omarchy-mods-installs.sh` |
| Shell | `zsh/.zshrc`, `zsh/.zsh_profile`, `zsh/.p10k.zsh` |

Run `desktop.sh` to apply changes to the Hyprland and lock screen files. The
zsh files are linked, so new terminals pick up changes directly.
