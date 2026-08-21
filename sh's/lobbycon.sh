#!/bin/bash
# Attach to Paper 1.17 Lobby console
screen -r lobby 2>/dev/null || echo "Lobby is not running. Start it first with ./start.sh"
