#!/bin/bash
# Start script for the Minecraft network
# Starts: Lobby → Survival → Eagler → Velocity

DIR="$(cd "$(dirname "$0")" && pwd)"
JAVA25="/usr/bin/java"
JAVA17="/usr/lib/jvm/java-17-openjdk-amd64/bin/java"

echo "============================================"
echo "  Starting Minecraft Network"
echo "============================================"

# Kill any existing instances
for session in lobby survival eagler velocity; do
    if screen -list 2>/dev/null | grep -q "$session"; then
        echo "Stopping existing $session..."
        screen -S "$session" -X quit 2>/dev/null
        sleep 1
    fi
done

echo ""
echo "=== [1/4] Starting Paper 1.17 Lobby (Java 17) ==="
cd "$DIR/lobby"
screen -dmS lobby $JAVA17 -Xmx2G -Xms512M -jar server.jar --nogui
echo "Lobby started in screen 'lobby'"

echo "Waiting for Lobby to load..."
for i in $(seq 1 120); do
    if grep -q "Done (" "$DIR/lobby/logs/latest.log" 2>/dev/null; then
        echo "Lobby is ready!"
        break
    fi
    sleep 2
done
if ! grep -q "Done (" "$DIR/lobby/logs/latest.log" 2>/dev/null; then
    echo "WARNING: Lobby may not have started correctly"
fi

echo ""
echo "=== [2/4] Starting Paper 26.2 Survival (Java 25) ==="
cd "$DIR/paper"
screen -dmS survival $JAVA25 -Xmx4G -Xms1G -jar paper.jar --nogui
echo "Survival started in screen 'survival'"

echo "Waiting for Survival to load..."
for i in $(seq 1 120); do
    if grep -q "Done (" "$DIR/paper/logs/latest.log" 2>/dev/null; then
        echo "Survival is ready!"
        break
    fi
    sleep 2
done
if ! grep -q "Done (" "$DIR/paper/logs/latest.log" 2>/dev/null; then
    echo "WARNING: Survival may not have started correctly"
fi

echo ""
echo "=== [3/4] Starting Paper 1.17 Eagler (Java 17) ==="
cd "$DIR/eagler"
> "$DIR/eagler/logs/latest.log" 2>/dev/null
screen -dmS eagler $JAVA17 -Xmx2G -Xms512M -jar server.jar --nogui
echo "Eagler started in screen 'eagler'"

echo "Waiting for Eagler to load..."
for i in $(seq 1 120); do
    if grep -q "Done (" "$DIR/eagler/logs/latest.log" 2>/dev/null; then
        echo "Eagler is ready!"
        break
    fi
    sleep 2
done
if ! grep -q "Done (" "$DIR/eagler/logs/latest.log" 2>/dev/null; then
    echo "WARNING: Eagler may not have started correctly"
fi

echo ""
echo "=== [4/4] Starting Velocity (Java 25) ==="
cd "$DIR/velocity"
screen -dmS velocity $JAVA25 -Xmx2G -Xms512M -jar velocity.jar
echo "Velocity started in screen 'velocity'"

echo "Waiting for Velocity to load..."
for i in $(seq 1 60); do
    if grep -q "Done (" "$DIR/velocity/logs/latest.log" 2>/dev/null; then
        echo "Velocity is ready!"
        break
    fi
    sleep 2
done
if ! grep -q "Done (" "$DIR/velocity/logs/latest.log" 2>/dev/null; then
    echo "WARNING: Velocity may not have started correctly"
fi

echo ""
echo "============================================"
echo "  Minecraft Network is ONLINE"
echo "============================================"
echo ""
echo "Java players:    localhost:25565"
echo "Eagler players:  localhost:25565 (WebSocket via Velocity)"
echo "Eagler direct:   localhost:25568 (WebSocket direct)"
echo ""
echo "Console access:"
echo "  ./velocon.sh   - Velocity console"
echo "  ./papercon.sh  - Survival console"
echo "  ./lobbycon.sh  - Lobby console"
echo "  ./eagcon.sh    - Eagler console"
echo ""
echo "Stop: ./stop.sh"
