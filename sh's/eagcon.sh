#!/bin/bash
# Attach to Eagler Paper 1.17 server console
screen -r eagler 2>/dev/null || echo "Eagler server is not running. Start it first with ./start.sh"
