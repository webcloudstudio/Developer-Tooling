#!/usr/bin/env bash
# Adds log_entry.py shell shortcuts to ~/.bashrc if not already present.

BASHRC="$HOME/.bashrc"
MARKER="# LEARNINGS.md shortcuts"

if grep -qF "$MARKER" "$BASHRC"; then
    echo "Shortcuts already present in $BASHRC — nothing to do."
    exit 0
fi

cat >> "$BASHRC" << 'EOF'

# LEARNINGS.md shortcuts
_log_entry() { python3 /mnt/c/Users/barlo/projects/bin/log_entry.py "$@"; }
slearn()    { _log_entry Learn    "$*"; }
stodo()     { _log_entry Todo     "$*"; }
sbook()     { _log_entry Book     "$*"; }
sidea()     { _log_entry Idea     "$*"; }
scomplete() { _log_entry Complete "$*"; }
EOF

echo "Shortcuts added to $BASHRC."
echo "Run: source $BASHRC"
