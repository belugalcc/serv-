#!/bin/bash
# Attach to Velocity console (also handles EaglerXServer)
screen -r velocity 2>/dev/null || echo "Velocity is not running. Start it first with ./start.sh"
