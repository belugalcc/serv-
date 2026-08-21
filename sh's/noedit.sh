#!/bin/bash
# Disable block editing and item movement in the lobby

DIR="$(cd "$(dirname "$0")" && pwd)"
CONFIG="$DIR/lobby/plugins/SuperLobby/config.yml"

cat > /tmp/superlobby_noedit.py << 'PYEOF'
import re, sys

with open(sys.argv[1], 'r') as f:
    content = f.read()

for setting in ['disable-block-break', 'disable-block-place', 'disable-drop-item',
                'disable-item-move', 'disable-item-damage', 'disable-pick-up-items']:
    pattern = rf'({setting}:\n  enable: )\w+'
    content = re.sub(pattern, r'\1true', content)

with open(sys.argv[1], 'w') as f:
    f.write(content)

print("Block editing: DISABLED")
print("Item movement: DISABLED")
PYEOF

python3 /tmp/superlobby_noedit.py "$CONFIG"

screen -S lobby -X stuff "reload confirm$(printf '\r')" 2>/dev/null
echo "Lobby reloaded."
