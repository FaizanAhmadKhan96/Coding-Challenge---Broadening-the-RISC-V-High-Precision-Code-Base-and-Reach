#!/usr/bin/env python3
"""
Conway's Game of Life 
=============================================================
Demonstrates ITERATION clearly with animated terminal output.
Language: Python 3
Author: Faizan Ahmad Khan
"""

import time
import os
import random

# ─── Configuration ────────────────────────────────────────────────────────────
ROWS        = 24       # Grid height (rows)
COLS        = 60       # Grid width  (cols)
GENERATIONS = 50      # How many generations to run
DELAY       = 1     # Seconds between generations
ALIVE       = '█'      # Character for a live cell
DEAD        = ' '      # Character for a dead cell
FILL_RATIO  = 0.3      # Fraction of cells that start alive (0.0–1.0)


# ── Built-in seed patterns (named configurations) ─────────────────────────────
PATTERNS = {
    "glider": [
        (0, 1), (1, 2), (2, 0), (2, 1), (2, 2)
    ],
    "blinker": [
        (0, 0), (0, 1), (0, 2)
    ],
    "r_pentomino": [
        (0, 1), (0, 2), (1, 0), (1, 1), (2, 1)
    ]
}



def make_empty_grid(rows: int, cols: int) -> list[list[int]]:
    """Return a 2-D list filled with zeros (all cells dead)."""
    # ── ITERATION: nested loops build every cell ──────────────────
    return [[0] * cols for _ in range(rows)]


def seed_random(grid: list[list[int]]) -> list[list[int]]:
    """Randomly set cells alive according to FILL_RATIO."""
    # ── ITERATION: visit every cell once ─────────────────────────
    for r in range(ROWS):
        for c in range(COLS):
            grid[r][c] = 1 if random.random() < FILL_RATIO else 0
    return grid


def seed_pattern(grid: list[list[int]], name: str,
                 offset_r: int = 5, offset_c: int = 5) -> list[list[int]]:
    """Place a named pattern onto the grid at a given offset."""
    for (dr, dc) in PATTERNS[name]:
        r, c = offset_r + dr, offset_c + dc
        if 0 <= r < ROWS and 0 <= c < COLS:
            grid[r][c] = 1
    return grid



def count_neighbors(grid: list[list[int]], row: int, col: int) -> int:
    """
    Count how many of the 8 surrounding cells are alive.

    ── ITERATION: loop over the 3×3 neighbourhood ───────────────
    We skip the cell itself (dr == 0 and dc == 0).
    Boundary cells wrap around (toroidal grid).
    """
    alive = 0
    # ── ITERATION: 8 neighbours via two nested loops ──────────────
    for dr in [-1, 0, 1]:                    # delta-row:    -1, 0, +1
        for dc in [-1, 0, 1]:                # delta-col:    -1, 0, +1
            if dr == 0 and dc == 0:
                continue                     # skip the cell itself
            # Toroidal (wrap-around) boundary
            r = (row + dr) % ROWS
            c = (col + dc) % COLS
            alive += grid[r][c]              # 1 if alive, 0 if dead
    return alive


def next_generation(grid: list[list[int]]) -> tuple[list[list[int]], int]:
    """
    Compute the next generation grid by applying Conway's four rules.

    Returns the new grid AND the number of live cells.

    ── ITERATION: visit every cell in the grid ──────────────────
    """
    new_grid = make_empty_grid(ROWS, COLS)
    live_count = 0

    # ── ITERATION: outer loop over rows ──────────────────────────
    for r in range(ROWS):
        # ── ITERATION: inner loop over columns ───────────────────
        for c in range(COLS):
            neighbors = count_neighbors(grid, r, c)
            cell      = grid[r][c]

            # ── Apply Conway's 4 rules ────────────────────────────
            if cell == 1:
                # Rule 1 & 3: die if too few or too many neighbors
                # Rule 2:     survive with 2 or 3 neighbors
                new_grid[r][c] = 1 if neighbors in (2, 3) else 0
            else:
                # Rule 4: dead cell with exactly 3 neighbors is born
                new_grid[r][c] = 1 if neighbors == 3 else 0

            live_count += new_grid[r][c]

    return new_grid, live_count



def render(grid: list[list[int]], generation: int, live: int):
    """Clear screen and draw the current generation."""
    os.system('cls' if os.name == 'nt' else 'clear')
    print("─" * (COLS + 2))
    print(f"  Conway's Game of Life — RISC-V Demo  "
          f"|  Gen: {generation:>4}  |  Alive: {live:>5}")
    print("─" * (COLS + 2))

    # ── ITERATION: draw each row as a string ──────────────────────
    for r in range(ROWS):
        row_str = ""
        for c in range(COLS):
            row_str += ALIVE if grid[r][c] == 1 else DEAD
        print(f"|{row_str}|")

    print("─" * (COLS + 2))
    print(f"  Rules: <2 neighbors→die  2-3→survive  >3→die  =3(dead)→born")



if __name__ == "__main__":
    random.seed(42)   # Fixed seed → reproducible results

    # Initialise grid: random fill + a few named patterns
    grid = make_empty_grid(ROWS, COLS)
    grid = seed_random(grid)
    grid = seed_pattern(grid, "glider",     offset_r=1,  offset_c=1)
    grid = seed_pattern(grid, "r_pentomino", offset_r=10, offset_c=30)

    print(f"\n  Conway's Game of Life  |  Grid: {ROWS}×{COLS}"
          f"  |  Generations: {GENERATIONS}")
    print("  Starting in 1 second…\n")
    time.sleep(1)

    # ── ITERATION: the main simulation loop ───────────────────────
    # Each pass through this loop is one generation advancing.
    for generation in range(1, GENERATIONS + 1):
        live_cells = sum(grid[r][c] for r in range(ROWS) for c in range(COLS))
        render(grid, generation, live_cells)

        # Stop early if the grid goes completely dead
        if live_cells == 0:
            print("\n  ⚠  All cells died — simulation ended early.")
            break

        # Compute the NEXT generation via iteration
        grid, _ = next_generation(grid)
        time.sleep(DELAY)

    print(f"\n  ✓ Simulation complete after {generation} generations.\n")
