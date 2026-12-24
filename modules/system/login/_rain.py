"""Matrix rain for the monitors that don't hold the login form.

Follows tuigreet's matrix animation (same glyphs, speeds and three colour bands), so every
screen looks alike. Usage: rain.py HEAD BRIGHT DIM  (six hex digits each).
"""

import os
import random
import sys
import time

GLYPHS = [chr(c) for c in range(0xFF66, 0xFF9E)] + list("0123456789*+=%#$&@/\\|<>?")


def colour(hex_):
    r, g, b = (int(hex_[i : i + 2], 16) for i in (0, 2, 4))
    return f"\x1b[38;2;{r};{g};{b}m"


def stream(height):
    # head row, trail length, rows per frame
    return [random.uniform(-height, 0), random.randint(6, 18), random.uniform(0.3, 1.1)]


def main():
    head, bright, dim = map(colour, sys.argv[1:4])
    out = sys.stdout
    out.write("\x1b[?1049h\x1b[?25l")
    size = None
    while True:
        if os.get_terminal_size() != size:
            size = os.get_terminal_size()
            width, height = size
            cols = [stream(height) for _ in range(width)]
            trails = [{} for _ in range(width)]  # row -> [glyph, age]
            out.write("\x1b[2J")

        frame = []
        for x, col in enumerate(cols):
            trail = trails[x]
            for row in list(trail):
                cell = trail[row]
                cell[1] += 1
                if cell[1] > col[1]:
                    del trail[row]
                    frame.append(f"\x1b[{row + 1};{x + 1}H ")
                    continue
                if random.random() < 0.02:
                    cell[0] = random.choice(GLYPHS)
                # repaint only when the glyph or its colour band may have changed
                shade = bright if cell[1] * 3 <= col[1] else dim
                frame.append(f"\x1b[{row + 1};{x + 1}H{shade}{cell[0]}")

            before, col[0] = int(col[0] // 1), col[0] + col[2]
            for row in range(before + 1, int(col[0] // 1) + 1):
                if 0 <= row < height:
                    glyph = random.choice(GLYPHS)
                    trail[row] = [glyph, 1]
                    frame.append(f"\x1b[{row + 1};{x + 1}H{head}{glyph}")

            if col[0] >= height + col[1]:
                cols[x] = stream(height)
                trails[x] = {}
                frame.extend(f"\x1b[{row + 1};{x + 1}H " for row in trail)

        out.write("".join(frame))
        out.flush()
        time.sleep(1 / 30)


if __name__ == "__main__":
    main()
