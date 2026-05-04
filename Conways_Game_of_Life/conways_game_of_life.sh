#!/usr/bin/env bash
# =============================================================================
#  Conway's Game of Life
# =============================================================================
#  Demonstrates ITERATION using Bash arrays and nested for-loops.
#  Language: Bash
#  Author: Faizan Ahmad Khan
# =============================================================================

# ─── Configuration ────────────────────────────────────────────────────────────
ROWS=20
COLS=50
GENERATIONS=50
DELAY=1
ALIVE="█"
DEAD=" "
# ──────────────────────────────────────────────────────────────────────────────

# ─── ANSI escape helpers ──────────────────────────────────────────────────────
clear_screen() { printf '\033[2J\033[H'; }
bold()         { printf '\033[1m%s\033[0m' "$1"; }
green()        { printf '\033[32m%s\033[0m' "$1"; }
# ──────────────────────────────────────────────────────────────────────────────

# ─── Grid storage ─────────────────────────────────────────────────────────────
declare -a GRID
declare -a NEXT_GRID
LIVE_COUNT=0   


cell() {
    local r=$(( ($1 + ROWS) % ROWS ))
    local c=$(( ($2 + COLS) % COLS ))
    REPLY=${GRID[$(( r * COLS + c ))]:-0}   
}


init_random() {
    local total=$(( ROWS * COLS ))
    for (( i = 0; i < total; i++ )); do
        GRID[i]=$(( RANDOM % 4 == 0 ? 1 : 0 ))
    done
}

place_glider() {
    local r=$1 c=$2
    local -a DR=(0 1 2 2 2)
    local -a DC=(1 2 0 1 2)
    for (( i = 0; i < 5; i++ )); do
        local idx=$(( (r + DR[i]) * COLS + (c + DC[i]) ))
        GRID[idx]=1
    done
}


count_neighbors() {
    local row=$1 col=$2
    local alive=0
    for dr in -1 0 1; do
        for dc in -1 0 1; do
            [[ $dr -eq 0 && $dc -eq 0 ]] && continue
            cell $(( row + dr )) $(( col + dc ))   
            (( alive += REPLY ))
        done
    done
    REPLY=$alive   
}


step_generation() {
    local live_count=0
    NEXT_GRID=()

    # ── ITERATION: outer loop = rows ─────────────────────────────
    for (( r = 0; r < ROWS; r++ )); do
        # ── ITERATION: inner loop = columns ──────────────────────
        for (( c = 0; c < COLS; c++ )); do
            local idx=$(( r * COLS + c ))
            local current=${GRID[idx]:-0}

            count_neighbors "$r" "$c"   
            local n=$REPLY

            # ── Apply Conway's 4 rules ────────────────────────────
            if (( current == 1 )); then
                if (( n == 2 || n == 3 )); then
                    NEXT_GRID[idx]=1; (( live_count++ ))
                else
                    NEXT_GRID[idx]=0
                fi
            else
                if (( n == 3 )); then
                    NEXT_GRID[idx]=1; (( live_count++ ))
                else
                    NEXT_GRID[idx]=0
                fi
            fi
        done
    done

    GRID=("${NEXT_GRID[@]}")   
    LIVE_COUNT=$live_count      
}

render() {
    local generation=$1 live=$2
    clear_screen

    printf '%s\n' "$(bold "──────────────────────────────────────────────────────")"
    printf "  Conway's Game of Life  "
    printf 'Gen: %4d  |  Alive: %5d\n' "$generation" "$live"
    printf '%s\n' "$(bold "──────────────────────────────────────────────────────")"

    # ── ITERATION: draw each row ──────────────────────────────────
    for (( r = 0; r < ROWS; r++ )); do
        printf '|'
        for (( c = 0; c < COLS; c++ )); do
            local idx=$(( r * COLS + c ))
            if (( ${GRID[idx]:-0} == 1 )); then
                printf '%s' "$(green "$ALIVE")"
            else
                printf '%s' "$DEAD"
            fi
        done
        printf '|\n'
    done

    printf '%s\n' "$(bold "──────────────────────────────────────────────────────")"
    printf '  <2 neighbors→die  2-3→survive  >3→die  3(dead)→born\n'
}

main() {
    echo ""
    bold "  Conway's Game of Life  "
    echo ""
    echo "  Grid: ${ROWS}×${COLS}  |  Generations: ${GENERATIONS}"
    echo "  Starting in 1 second…"
    sleep 1

    init_random
    place_glider 2 2

    local gen=0
    while (( gen < GENERATIONS )); do
        (( gen++ ))

        step_generation            # updates GRID and sets LIVE_COUNT
        render "$gen" "$LIVE_COUNT"

        if (( LIVE_COUNT == 0 )); then
            echo ""
            echo "  ⚠  All cells died — simulation ended early at gen $gen."
            break
        fi

        sleep "$DELAY"
    done

    echo ""
    echo "  ✓ Simulation complete after $gen generation(s)."
    echo ""
}

main
