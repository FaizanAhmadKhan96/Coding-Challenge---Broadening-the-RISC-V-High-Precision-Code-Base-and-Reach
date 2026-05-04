#!/usr/bin/env bash
# =============================================================================
#  Tower of Hanoi — Bash Script
# =============================================================================
#  Demonstrates RECURSION in pure Bash with animated terminal graphics.
#  Language: Bash
#  Author: Faizan Ahmad Khan
# =============================================================================

# ─── Configuration ────────────────────────────────────────────────────────────
NUM_DISKS=5          # Number of disks to solve (try 3–7)
DELAY=1            # Seconds between each move animation
PEG_WIDTH=25         # Display width of each peg column (chars)
# ──────────────────────────────────────────────────────────────────────────────

# ─── ANSI colour codes ────────────────────────────────────────────────────────
RESET='\033[0m'
BOLD='\033[1m'
DIM='\033[2m'

# Disk colours (one per disk size: smallest→largest)
DISK_COLORS=(
    '\033[91m'   # disk 1 — bright red
    '\033[93m'   # disk 2 — bright yellow
    '\033[92m'   # disk 3 — bright green
    '\033[96m'   # disk 4 — bright cyan
    '\033[94m'   # disk 5 — bright blue
    '\033[95m'   # disk 6 — bright magenta
    '\033[97m'   # disk 7 — white
)
PEG_COLOR='\033[90m'     # dark grey for the pole
BASE_COLOR='\033[37m'    # light grey for the base

clear_screen() { printf '\033[2J\033[H'; }
move_cursor()  { printf '\033[%d;%dH' "$1" "$2"; }   # row col (1-indexed)
# ──────────────────────────────────────────────────────────────────────────────

# ─── Peg storage (Bash arrays as stacks) ──────────────────────────────────────
# Peg indices: 0=A  1=B  2=C
# PEG_STACK_<n> holds disk sizes as a space-separated string (bottom→top).
# We simulate a stack with bash arrays: index 0 = bottom, last = top.
declare -a PEG_A PEG_B PEG_C

MOVE_COUNT=0

# Accessor: get top element of a named peg array
peg_top() {
    local -n _arr=$1
    local len=${#_arr[@]}
    (( len == 0 )) && echo 0 && return
    echo "${_arr[$(( len - 1 ))]}"
}

# Push a disk onto a named peg array
peg_push() {
    local -n _arr=$1
    _arr+=( "$2" )
}

# Pop the top disk from a named peg array (prints the disk size)

peg_pop() {
    local -n _arr=$1
    local last=$(( ${#_arr[@]} - 1 ))

    POP_RESULT="${_arr[$last]}"   # ✅ store result globally

    unset '_arr[$last]'
    _arr=( "${_arr[@]}" )         # reindex
}

# Map peg index (0/1/2) to array name
peg_name() {
    case $1 in
        0) echo "PEG_A" ;;
        1) echo "PEG_B" ;;
        2) echo "PEG_C" ;;
    esac
}

peg_label() {
    case $1 in
        0) echo "A" ;;
        1) echo "B" ;;
        2) echo "C" ;;
    esac
}
# ──────────────────────────────────────────────────────────────────────────────

# ─── Rendering ────────────────────────────────────────────────────────────────

render_disk() {
    local size=$1        # 0 = empty slot (just a pole character)
    local col_width=$PEG_WIDTH
    local half=$(( col_width / 2 ))

    if (( size == 0 )); then
        # Empty slot — draw the pole character centred
        printf "${PEG_COLOR}"
        printf '%*s' "$half" ''
        printf '│'
        printf '%*s' "$(( col_width - half - 1 ))" ''
        printf "${RESET}"
    else
        # Disk — width proportional to size, centred in col_width
        # Each disk is (size * 4 - 1) chars wide  e.g. size=1→3, size=5→19
        local disk_len=$(( size * 4 - 1 ))
        local pad=$(( (col_width - disk_len) / 2 ))
        local color="${DISK_COLORS[$(( size - 1 ))]}"

        printf "${color}"
        # Left padding
        printf '%*s' "$pad" ''
        # Disk body using block char ▓, with size number in the middle
        local body=""
        local i
        for (( i = 0; i < disk_len; i++ )); do
            body+="▓"
        done
        # Embed the disk number at the centre position
        local mid=$(( disk_len / 2 ))
        body="${body:0:$mid}${size}${body:$(( mid + 1 ))}"
        printf '%s' "$body"
        # Right padding (account for possible odd/even difference)
        local right_pad=$(( col_width - pad - disk_len ))
        printf '%*s' "$right_pad" ''
        printf "${RESET}"
    fi
}

# Draw the entire tower state to the terminal
render_towers() {
    local last_move="${1:-}"

    clear_screen

    # ── Header ────────────────────────────────────────────────────────────────
    printf "${BOLD}"
    printf '╔══════════════════════════════════════════════════════════════════════════╗\n'
    printf '║                              TOWER OF HANOI                              ║\n'
    printf '╚══════════════════════════════════════════════════════════════════════════╝\n'
    printf "${RESET}"
    printf "  ${DIM}Disks: %d   |   Moves: %d   |   Optimal: %d${RESET}\n" \
           "$NUM_DISKS" "$MOVE_COUNT" "$(( 2**NUM_DISKS - 1 ))"

    if [[ -n "$last_move" ]]; then
        printf "  ${BOLD}▶  %s${RESET}\n" "$last_move"
    else
        printf "\n"
    fi
    printf "\n"

    # ── Build display grid ────────────────────────────────────────────────────
    # Collect stacks into arrays for rendering
    local -a stack_a=("${PEG_A[@]}")
    local -a stack_b=("${PEG_B[@]}")
    local -a stack_c=("${PEG_C[@]}")

    # Render rows from top (row 0) to bottom (row NUM_DISKS-1)
    for (( row = NUM_DISKS; row >= 1; row-- )); do
        printf '  '
        for stack_ref in stack_a stack_b stack_c; do
            local -n stk=$stack_ref
            local depth=${#stk[@]}
            # Which disk (if any) is at this visual row?
            # Row NUM_DISKS = bottom, row 1 = top of a full peg.
            local disk_idx=$(( depth - (NUM_DISKS - row + 1) ))
            if (( disk_idx >= 0 && disk_idx < depth )); then
                render_disk "${stk[$disk_idx]}"
            else
                render_disk 0
            fi
            printf '  '
        done
        printf '\n'
    done

    # ── Base bar ──────────────────────────────────────────────────────────────
    printf "  ${BASE_COLOR}"
    local total_width=$(( (PEG_WIDTH + 2) * 3 ))
    printf '%*s' "$total_width" '' | tr ' ' '═'
    printf "${RESET}\n"

    # ── Peg labels ────────────────────────────────────────────────────────────
    printf '  '
    for lbl in A B C; do
        printf "${BOLD}"
        local label_str="[ Peg $lbl ]"
        printf '%*s' "$(( (PEG_WIDTH + 2 + ${#label_str}) / 2 ))" "$label_str"
        printf '%*s' "$(( (PEG_WIDTH + 2 - ${#label_str}) / 2 ))" ''
        printf "${RESET}"
    done
    printf '\n\n'
}
# ──────────────────────────────────────────────────────────────────────────────

hanoi() {
    local n=$1          # number of disks to move
    local source=$2     # peg index to move FROM  (0/1/2)
    local target=$3     # peg index to move TO    (0/1/2)
    local auxiliary=$4  # helper peg index        (0/1/2)

    local src_name tgt_name disk msg

    # ── BASE CASE ─────────────────────────────────────────────────────────────
    # Only 1 disk to move — do it directly, no further recursion.
    if (( n == 1 )); then
        src_name=$(peg_name "$source")
        tgt_name=$(peg_name "$target")

        peg_pop "$src_name"
        disk="$POP_RESULT"
        peg_push "$tgt_name" "$disk"
        (( MOVE_COUNT++ ))

        msg="Move disk ${disk}  :  Peg $(peg_label "$source") → Peg $(peg_label "$target")   (move #${MOVE_COUNT})"
        render_towers "$msg"
        sleep "$DELAY"
        return
    fi

    # ── RECURSIVE CASE ────────────────────────────────────────────────────────

    # Step 1: Move the top (n−1) disks out of the way → auxiliary
    #         [RECURSIVE CALL — solves a smaller version of the same problem]
    hanoi $(( n - 1 )) "$source" "$auxiliary" "$target"

    # Step 2: Move the large bottom disk directly to target
    src_name=$(peg_name "$source")
    tgt_name=$(peg_name "$target")
 
    peg_pop "$src_name"
    disk="$POP_RESULT"
    peg_push "$tgt_name" "$disk"
    (( MOVE_COUNT++ ))

    msg="Move disk ${disk}  :  Peg $(peg_label "$source") → Peg $(peg_label "$target")   (move #${MOVE_COUNT})"
    render_towers "$msg"
    sleep "$DELAY"

    # Step 3: Move the (n−1) disks from auxiliary → target
    #         [RECURSIVE CALL — solves a smaller version of the same problem]
    hanoi $(( n - 1 )) "$auxiliary" "$target" "$source"
}


main() {
    # Validate disk count
    if (( NUM_DISKS < 1 || NUM_DISKS > 7 )); then
        echo "Error: NUM_DISKS must be between 1 and 7."
        exit 1
    fi

    # Initialise peg A with all disks (largest at bottom, smallest at top)
    PEG_A=()
    for (( d = NUM_DISKS; d >= 1; d-- )); do
        PEG_A+=( "$d" )
    done
    PEG_B=()
    PEG_C=()

    # Show the initial state
    render_towers "Initial state — all disks on Peg A"
    printf "  Starting in 1 second…\n"
    sleep 1

    # ── START RECURSION: move all disks from A (0) → C (2) using B (1) ────────
    hanoi "$NUM_DISKS" 0 2 1

    # ── Done ──────────────────────────────────────────────────────────────────
    local optimal=$(( 2**NUM_DISKS - 1 ))
    printf "  ${BOLD}✓  Solved in %d moves!${RESET}   (Optimal: %d)\n" \
           "$MOVE_COUNT" "$optimal"

    if (( MOVE_COUNT == optimal )); then
        printf "  ${BOLD}Perfect — optimal solution achieved.${RESET}\n"
    fi
    printf "\n"
}

main
