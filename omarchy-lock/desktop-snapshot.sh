#!/usr/bin/env bash
# Save a blurred picture of each given output for the lock screen and print the
# outputs that succeeded. Only the blurred pixels are ever written, to a private
# directory in RAM; the sharp screenshot never leaves the pipe.
# Usage: desktop-snapshot.sh <directory> <output>...
set -uo pipefail
umask 077

dir=$1
shift

# The desktop is already covered, so there is nothing worth keeping.
pgrep -f '[/]usr/lib/omarchy-screensaver/omarchy-screensaver' >/dev/null && exit 1

mkdir -p -- "$dir" && chmod 700 -- "$dir" || exit 1
for output in "$@"; do
    # Shrinking to 1/8 discards the text for good; the blur then hides the pixels.
    # Raise the second number in 0x1.6 for more blur.
    if timeout 3s grim -o "$output" -t ppm - |
        magick ppm:- -resize 12.5% -blur 0x1.6 -filter Cubic -resize 400% "png:$dir/$output.tmp"; then
        mv -f -- "$dir/$output.tmp" "$dir/$output.png" && printf '%s\n' "$output"
    else
        rm -f -- "$dir/$output.tmp"
    fi
done
