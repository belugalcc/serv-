#!/bin/bash
# Stop script for the Minecraft network
# Stops: Velocity → Eagler → Survival → Lobby

DIR="$(cd "$(dirname "$0")" && pwd)"

echo "============================================"
echo "  Stopping Minecraft Network"
echo "============================================"

echo ""
echo "=== [1/4] Stopping Velocity ==="
if screen -list 2>/dev/null | grep -q "velocity"; then
    screen -S velocity -X quit 2>/dev/null
    echo "Velocity stopped."
else
    echo "Velocity was not running."
fi

echo ""
echo "=== [2/4] Stopping Eagler ==="
if screen -list 2>/dev/null | grep -q "eagler"; then
    screen -S eagler -X stuff "stop$(printf '\r')" 2>/dev/null
    sleep 8
    if screen -list 2>/dev/null | grep -q "eagler"; then
        screen -S eagler -X quit 2>/dev/null
    fi
    echo "Eagler stopped."
else
    echo "Eagler was not running."
fi

echo ""
echo "=== [3/4] Stopping Paper 26.2 Survival ==="
if screen -list 2>/dev/null | grep -q "survival"; then
    screen -S survival -X stuff "stop$(printf '\r')" 2>/dev/null
    sleep 10
    if screen -list 2>/dev/null | grep -q "survival"; then
        screen -S survival -X quit 2>/dev/null
    fi
    echo "Survival stopped."
else
    echo "Survival was not running."
fi

echo ""
echo "=== [4/4] Stopping Paper 1.17 Lobby ==="
if screen -list 2>/dev/null | grep -q "lobby"; then
    screen -S lobby -X stuff "stop$(printf '\r')" 2>/dev/null
    sleep 8
    if screen -list 2>/dev/null | grep -q "lobby"; then
        screen -S lobby -X quit 2>/dev/null
    fi
    echo "Lobby stopped."
else
    echo "Lobby was not running."
fi

echo ""
echo "============================================"
echo "  Minecraft Network is OFFLINE"
echo "============================================"
