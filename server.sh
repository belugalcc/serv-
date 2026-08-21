#!/bin/bash
# ============================================================
#  Minecraft Network - unified control script
#  Replaces: start.sh / stop.sh / *con.sh / edit.sh / noedit.sh
#
#  Usage:
#    ./server.sh            -> interactive menu
#    ./server.sh 1          -> start the network
#    ./server.sh 1,3        -> start, then Velocity console
#    ./server.sh 2 8        -> stop, then lobby build mode OFF
#
#  Options:
#    1) Start network       5) Lobby console
#    2) Stop network        6) Eagler console
#    3) Velocity console    7) Lobby build mode ON
#    4) Survival console    8) Lobby build mode OFF
#    0) Exit
# ============================================================

DIR="$(cd "$(dirname "$0")" && pwd)"
JAVA25="/usr/bin/java"
JAVA17="/usr/lib/jvm/java-17-openjdk-amd64/bin/java"

# ---------------- helpers ----------------

screen_running() {
    screen -list 2>/dev/null | grep -q "$1"
}

wait_for() {  # wait_for <logfile> <name> [tries]
    local log="$1" name="$2" tries="${3:-120}"
    echo "Waiting for $name to load..."
    for i in $(seq 1 "$tries"); do
        if grep -q "Done (" "$log" 2>/dev/null; then
            echo "$name is ready!"
            return 0
        fi
        sleep 2
    done
    echo "WARNING: $name may not have started correctly"
}

# ---------------- actions ----------------

do_start() {
    echo ""
    echo "============================================"
    echo "  Starting Minecraft Network"
    echo "============================================"

    for session in lobby survival eagler velocity; do
        if screen_running "$session"; then
            echo "Stopping existing $session..."
            screen -S "$session" -X quit 2>/dev/null
            sleep 1
        fi
    done

    echo ""
    echo "=== [1/4] Starting Paper 1.17 Lobby (Java 17) ==="
    ( cd "$DIR/lobby" && screen -dmS lobby "$JAVA17" -Xmx2G -Xms512M -jar server.jar --nogui )
    echo "Lobby started in screen 'lobby'"
    wait_for "$DIR/lobby/logs/latest.log" "Lobby"

    echo ""
    echo "=== [2/4] Starting Paper 26.2 Survival (Java 25) ==="
    ( cd "$DIR/paper" && screen -dmS survival "$JAVA25" -Xmx4G -Xms1G -jar paper.jar --nogui )
    echo "Survival started in screen 'survival'"
    wait_for "$DIR/paper/logs/latest.log" "Survival"

    echo ""
    echo "=== [3/4] Starting Paper 1.17 Eagler (Java 17) ==="
    > "$DIR/eagler/logs/latest.log" 2>/dev/null
    ( cd "$DIR/eagler" && screen -dmS eagler "$JAVA17" -Xmx2G -Xms512M -jar server.jar --nogui )
    echo "Eagler started in screen 'eagler'"
    wait_for "$DIR/eagler/logs/latest.log" "Eagler"

    echo ""
    echo "=== [4/4] Starting Velocity (Java 25) ==="
    ( cd "$DIR/velocity" && screen -dmS velocity "$JAVA25" -Xmx2G -Xms512M -jar velocity.jar )
    echo "Velocity started in screen 'velocity'"
    wait_for "$DIR/velocity/logs/latest.log" "Velocity" 60

    echo ""
    echo "============================================"
    echo "  Minecraft Network is ONLINE"
    echo "============================================"
    echo ""
    echo "Java players:    localhost:25565"
    echo "Eagler players:  localhost:25565 (WebSocket via Velocity)"
    echo "Eagler direct:   localhost:25568 (WebSocket direct)"
}

do_stop() {
    echo ""
    echo "============================================"
    echo "  Stopping Minecraft Network"
    echo "============================================"

    echo ""
    echo "=== [1/4] Stopping Velocity ==="
    if screen_running "velocity"; then
        screen -S velocity -X quit 2>/dev/null
        echo "Velocity stopped."
    else
        echo "Velocity was not running."
    fi

    echo ""
    echo "=== [2/4] Stopping Eagler ==="
    if screen_running "eagler"; then
        screen -S eagler -X stuff "stop$(printf '\r')" 2>/dev/null
        sleep 8
        screen_running "eagler" && screen -S eagler -X quit 2>/dev/null
        echo "Eagler stopped."
    else
        echo "Eagler was not running."
    fi

    echo ""
    echo "=== [3/4] Stopping Paper 26.2 Survival ==="
    if screen_running "survival"; then
        screen -S survival -X stuff "stop$(printf '\r')" 2>/dev/null
        sleep 10
        screen_running "survival" && screen -S survival -X quit 2>/dev/null
        echo "Survival stopped."
    else
        echo "Survival was not running."
    fi

    echo ""
    echo "=== [4/4] Stopping Paper 1.17 Lobby ==="
    if screen_running "lobby"; then
        screen -S lobby -X stuff "stop$(printf '\r')" 2>/dev/null
        sleep 8
        screen_running "lobby" && screen -S lobby -X quit 2>/dev/null
        echo "Lobby stopped."
    else
        echo "Lobby was not running."
    fi

    echo ""
    echo "============================================"
    echo "  Minecraft Network is OFFLINE"
    echo "============================================"
}

do_console() {
    local session="$1" name="$2"
    if screen_running "$session"; then
        screen -r "$session"
    else
        echo "$name is not running. Start it first (option 1)."
    fi
}

set_lobby_mode() {
    local mode="$1" label="$2"
    local CONFIG="$DIR/lobby/plugins/SuperLobby/config.yml"

    python3 - "$CONFIG" "$mode" << 'PYEOF'
import re, sys

path, mode = sys.argv[1], sys.argv[2]
with open(path, 'r') as f:
    content = f.read()

for setting in ['disable-block-break', 'disable-block-place', 'disable-drop-item',
                'disable-item-move', 'disable-item-damage', 'disable-pick-up-items']:
    content = re.sub(rf'({setting}:\n  enable: )\w+', rf'\g<1>{mode}', content)

with open(path, 'w') as f:
    f.write(content)
PYEOF

    echo "Lobby block editing / item movement: $label"
    if screen_running "lobby"; then
        screen -S lobby -X stuff "reload confirm$(printf '\r')" 2>/dev/null
        echo "Lobby reloaded."
    fi
}

# ---------------- menu ----------------

show_menu() {
    echo ""
    echo "============================================"
    echo "  Minecraft Network Control"
    echo "============================================"
    echo ""
    echo "  1) Start network"
    echo "  2) Stop network"
    echo "  3) Velocity console"
    echo "  4) Survival console"
    echo "  5) Lobby console"
    echo "  6) Eagler console"
    echo "  7) Lobby build mode ON"
    echo "  8) Lobby build mode OFF"
    echo "  0) Exit"
    echo ""
}

run_choice() {
    case "$1" in
        1) do_start ;;
        2) do_stop ;;
        3) do_console velocity "Velocity" ;;
        4) do_console survival "Survival" ;;
        5) do_console lobby "Lobby" ;;
        6) do_console eagler "Eagler" ;;
        7) set_lobby_mode true ENABLED ;;
        8) set_lobby_mode false DISABLED ;;
        0|q|Q|quit|exit) echo "Bye."; exit 0 ;;
        "") : ;;
        *) echo "Unknown option: $1" ;;
    esac
}

run_input() {
    local cleaned
    cleaned=$(echo "$*" | tr ',;' '  ')
    for n in $cleaned; do
        run_choice "$n"
    done
}

# Command-line mode: ./server.sh 1,3
if [ $# -gt 0 ]; then
    run_input "$@"
    exit 0
fi

# Interactive mode
while true; do
    show_menu
    printf "Choose option(s) (e.g. 1 or 1,3): "
    read -r input || exit 0
    run_input "$input"
done
