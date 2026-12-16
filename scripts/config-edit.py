#!/usr/bin/env python3
"""Put the contents of a file in a marked block in a Lua config.

Usage: config-edit.py TARGET SOURCE MARKER

The block is added to the end of TARGET, or replaced if it is already there.
"""

from pathlib import Path
import sys


def main():
    if len(sys.argv) != 4:
        sys.exit(__doc__)
    target, source, marker = Path(sys.argv[1]), Path(sys.argv[2]), sys.argv[3]
    begin, end = f"-- >>> {marker} >>>", f"-- <<< {marker} <<<"
    block = f"{begin}\n{source.read_text().rstrip()}\n{end}"

    old = target.read_text()
    if begin in old:
        before, rest = old.split(begin, 1)
        new = before + block + rest.split(end, 1)[1]
    else:
        new = old.rstrip() + "\n\n" + block + "\n"
    if new != old:
        target.write_text(new)
        print(f"Changed: {target}")


if __name__ == "__main__":
    main()
