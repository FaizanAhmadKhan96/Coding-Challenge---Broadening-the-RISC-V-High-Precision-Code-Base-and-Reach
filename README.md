# RISC-V High Precision Code Base — Coding Challenge

This repository contains my solutions to the **Broadening the RISC-V High Precision Code Base and Reach** coding challenge. The goal was to build small, self-









contained demonstrations of classic computer science concepts, specifically **recursion** and **iteration**, using scripted languages and Bash, in a way that runs cleanly on RISC-V Linux systems.

Two iconic problems where given: **Tower of Hanoi** to illustrate recursion, and **Conway's Game of Life** to illustrate iteration. Both the problems were solved with animated terminal graphics so you can actually watch the algorithms work in real time.

---

## 📁 What's in this Repository

| File | Language | Core Concept | What it does |
|------|----------|--------------|--------------|
| `tower_of_hanoi.py` | Python 3 | **Recursion** | Animated Tower of Hanoi solver with coloured terminal output |
| `tower_of_hanoi.sh` | Bash | **Recursion** | The same solver, implemented entirely in Bash |
| `conways_game_of_life.py` | Python 3 | **Iteration** | Conway's Game of Life with glider and R-pentomino seed patterns |
| `conways_game_of_life.sh` | Bash | **Iteration** | Bash-only Game of Life, no Python required |

---

## 🗼 Tower of Hanoi

### The puzzle

Tower of Hanoi is a classic puzzle with three pegs and a stack of disks of different sizes. The rules are simple: only one disk can be moved at a time, and you can never place a larger disk on top of a smaller one. The challenge is to move the entire stack from peg A to peg C using peg B as a helper.

What makes it interesting from a programming perspective is that the most natural solution is recursive, the problem for N disks reduces cleanly to two smaller instances of the same problem for N−1 disks.

### Key concept: Recursion

The core of the solution is a single function that calls itself:

```
hanoi(n, source, target, auxiliary):
    if n == 1:                          ← BASE CASE — stop recursing, just move the disk
        move disk directly
    else:
        hanoi(n-1, source, aux, target) ← RECURSIVE CALL — move the top n-1 disks out of the way
        move bottom disk                ← move the largest disk to its final position
        hanoi(n-1, aux, target, source) ← RECURSIVE CALL — stack the n-1 disks on top
```

Each call makes two smaller calls until it hits the base case (`n == 1`), at which point it bottoms out and starts returning. The total number of moves is always `2ⁿ − 1`, the mathematical optimum.

### How to run

**Python version:**
```bash
python3 tower_of_hanoi.py
```

**Bash version:**
```bash
chmod +x tower_of_hanoi.sh
./tower_of_hanoi.sh
```

### Configuration

At the top of either file you can tweak:

```python
# Python
NUM_DISKS = 5    # Number of disks, try anywhere from 3 to 7
DELAY     = 1 # Pause between moves (seconds)
```
```bash
# Bash
NUM_DISKS=5   # Number of disks (1–7)
DELAY=1     # Pause between moves (seconds)
```

### Expected output

#### Terminal output of Python Script

[![▶ Tower of Hanoi Python Demo](https://img.youtube.com/vi/FDbo3c92BqY/0.jpg)](https://youtu.be/FDbo3c92BqY)

#### Terminal output of Bash Script

[![▶ Tower of Hanoi Bash Demo](https://img.youtube.com/vi/JDo_IV5WxM0/0.jpg)](https://youtu.be/JDo_IV5WxM0)

---

## 🧬 Conway's Game of Life

### The simulation

Conway's Game of Life is a zero-player simulation that takes place on a 2D grid of cells, each of which is either alive or dead. At each step (generation), every cell looks at its eight neighbours and decides whether to live, die, or come to life, based on four simple rules. Despite the simplicity of the rules, the patterns that emerge can be extraordinarily complex.

Unlike Tower of Hanoi, this is not a recursive problem at all. It is purely iterative: every generation, we loop over every cell in the grid and apply the rules. That is it.

### Conway's 4 Rules

| # | Condition | Outcome |
|---|-----------|---------|
| 1 | A live cell has fewer than 2 live neighbours | Dies — underpopulation |
| 2 | A live cell has 2 or 3 live neighbours | Survives to the next generation |
| 3 | A live cell has more than 3 live neighbours | Dies — overpopulation |
| 4 | A dead cell has exactly 3 live neighbours | Comes alive — reproduction |

### Key concept: Iteration

The entire algorithm is a set of nested loops, no recursion involved anywhere:

```
for generation in range(GENERATIONS):        ← outer loop: advance time
    for r in range(ROWS):                    ← iterate over every row
        for c in range(COLS):                ← iterate over every column
            n = count_neighbors(grid, r, c)  ← check the 8 surrounding cells
            apply Conway's rules             ← decide this cell's fate
    swap new grid into current grid          ← move to the next generation
```

Every single cell is visited every single generation. That is what makes it an iteration problem, there is no shortcut, no sub-problem decomposition, just a thorough sweep of the whole grid.

### How to run

**Python version:**
```bash
python3 conways_game_of_life.py
```

**Bash version (no dependencies):**
```bash
chmod +x conways_game_of_life.sh
./conways_game_of_life.sh
```

### Configuration

```python
# Python
ROWS        = 24    # Grid height (rows)
COLS        = 60    # Grid width (columns)
GENERATIONS = 50   # Number of generations to simulate
DELAY       = 1  # Pause between generations (seconds)
FILL_RATIO  = 0.3   # Fraction of cells that start alive (0.0–1.0)
```
```bash
# Bash
ROWS=20
COLS=50
GENERATIONS=50
DELAY=1
```

Both versions seed the grid with a mix of random cells and a named **glider** pattern, a small structure that moves diagonally across the grid indefinitely.

### Expected output

#### Terminal output of Python Script

[![▶ Conway's Game of Life Python Demo](https://img.youtube.com/vi/ow5WVdhAa8c/0.jpg)](https://youtu.be/ow5WVdhAa8c)

#### Terminal output of Bash Script

[![▶ Conway's Game of Life Bash Demo](https://img.youtube.com/vi/yhtfrjIEANk/0.jpg)](https://youtu.be/yhtfrjIEANk)

---


