#!/usr/bin/env python3
"""
Tower of Hanoi
======================================================
Demonstrates RECURSION clearly with animated terminal output.
Language: Python 3
Author: Faizan Ahmad Khan
"""

import time
import os

# ─── Configuration ────────────────────────────────────────────────────────────
NUM_DISKS   = 5    
DELAY       = 1    # Seconds between moves
TOWER_HEIGHT = NUM_DISKS + 1
PEG_NAMES   = ['A', 'B', 'C']

# State: each peg is a list (stack) of disk sizes (larger number = bigger disk)
pegs = {
    'A': list(range(NUM_DISKS, 0, -1)),  # e.g. [5, 4, 3, 2, 1] bottom→top
    'B': [],
    'C': []
}

move_count = 0   # Global move counter


def render_pegs(last_move: str = ""):
    """Render the current state of all three pegs in the terminal."""
    os.system('cls' if os.name == 'nt' else 'clear')
    
    print("=" * 55)
    print("        TOWER OF HANOI       ")
    print(f"        Disks: {NUM_DISKS}   |   Moves: {move_count}")
    print("=" * 55)
    if last_move:
        print(f"  ▶  {last_move}")
    print()

    # Build each row from top to bottom
    for row in range(TOWER_HEIGHT, 0, -1):
        line = "  "
        for peg in PEG_NAMES:
            stack = pegs[peg]
            # Which disk (if any) sits at this row level?
            disk_index = len(stack) - (TOWER_HEIGHT - row + 1) + 1
            # disk_index < 0 means no disk at this row for this peg
            if 0 <= disk_index < len(stack):
                size = stack[disk_index]
                # Draw disk as a block of '█' characters, centered in 11 chars
                disk_str = ('█' * (size * 2 - 1)).center(NUM_DISKS * 2 + 1)
            else:
                # Draw empty peg pole '│' centered
                disk_str = '│'.center(NUM_DISKS * 2 + 1)
            line += disk_str + "   "
        print(line)

    # Draw the base and peg labels
    base = "  "
    labels = "  "
    for peg in PEG_NAMES:
        base   += ('─' * (NUM_DISKS * 2 + 1)) + "   "
        labels += f"  [{peg}]  ".center(NUM_DISKS * 2 + 1) + "   "
    print(base)
    print(labels)
    print()


# ╔══════════════════════════════════════════════════════════════╗
# ║           *** RECURSION SECTION ***                          ║
# ║                                                              ║
# ║  hanoi() calls ITSELF twice with a smaller sub-problem.      ║
# ║  Base case: n == 1 → move the single disk directly.          ║
# ║  Recursive case:                                             ║
# ║    1. Move top (n-1) disks from source → auxiliary peg       ║
# ║    2. Move the nth (largest) disk from source → target       ║
# ║    3. Move (n-1) disks from auxiliary → target               ║
# ╚══════════════════════════════════════════════════════════════╝

def hanoi(n: int, source: str, target: str, auxiliary: str):
    """
    Recursively solve Tower of Hanoi.

    Parameters
    ----------
    n         : int  — number of disks to move
    source    : str  — peg to move disks FROM  (e.g. 'A')
    target    : str  — peg to move disks TO    (e.g. 'C')
    auxiliary : str  — helper peg              (e.g. 'B')
    """
    global move_count

    # ── BASE CASE ────────────────────────────────────────────────
    # Only 1 disk left to move — do it directly (no more recursion)
    if n == 1:
        disk = pegs[source].pop()          # lift top disk from source
        pegs[target].append(disk)          # place it on target
        move_count += 1
        msg = f"Move disk {disk} from peg {source} → peg {target}  (move #{move_count})"
        render_pegs(msg)
        time.sleep(DELAY)
        return

    # ── RECURSIVE CASE ───────────────────────────────────────────
    # Step 1: Move (n-1) disks out of the way → auxiliary peg
    #         [RECURSIVE CALL — smaller sub-problem]
    hanoi(n - 1, source, auxiliary, target)

    # Step 2: Move the bottom (largest) disk to target
    disk = pegs[source].pop()
    pegs[target].append(disk)
    move_count += 1
    msg = f"Move disk {disk} from peg {source} → peg {target}  (move #{move_count})"
    render_pegs(msg)
    time.sleep(DELAY)

    # Step 3: Move the (n-1) disks from auxiliary → target
    #         [RECURSIVE CALL — smaller sub-problem]
    hanoi(n - 1, auxiliary, target, source)


if __name__ == "__main__":
    print(f"\n  Starting Tower of Hanoi with {NUM_DISKS} disks...")
    print(f"  Minimum moves required: {2**NUM_DISKS - 1}\n")
    time.sleep(1.2)

    render_pegs("Initial state — all disks on source peg A")
    time.sleep(DELAY * 2)

    # ── START RECURSION: move all NUM_DISKS disks from A → C using B ──
    hanoi(NUM_DISKS, 'A', 'C', 'B')

    # ── DONE ──
    print(f"  ✓ Solved in {move_count} moves!  (Optimal: {2**NUM_DISKS - 1})")
    print(f"  All disks are now on the target peg C.\n")
