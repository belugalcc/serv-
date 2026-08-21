#!/bin/bash
# Attach to Paper 26.2 Survival console
screen -r survival 2>/dev/null || echo "Survival is not running. Start it first with ./start.sh"
