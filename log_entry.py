#!/usr/bin/env python3
"""Append a dated entry to a section in LEARNINGS.md."""
import sys
import re
from datetime import date

LEARNINGS = "/mnt/c/Users/barlo/projects/LEARNINGS.md"

def log_entry(section, text):
    today = date.today().strftime("%Y-%m-%d")
    entry = f"- {today} - {text}\n"

    with open(LEARNINGS, "r") as f:
        content = f.read()

    header = f"## {section}"
    if header not in content:
        print(f"Section '{header}' not found in {LEARNINGS}")
        sys.exit(1)

    # Insert before the next ## heading or at end of file
    pattern = rf"(## {re.escape(section)}\n)(.*?)(\n## |\Z)"
    def replacer(m):
        return m.group(1) + m.group(2) + entry + m.group(3)

    new_content = re.sub(pattern, replacer, content, flags=re.DOTALL)

    with open(LEARNINGS, "w") as f:
        f.write(new_content)

    print(f"Logged to {section}: {today} - {text}")

if __name__ == "__main__":
    if len(sys.argv) < 3:
        print("Usage: log_entry.py <section> <text>")
        sys.exit(1)
    section = sys.argv[1]
    text = " ".join(sys.argv[2:])
    log_entry(section, text)
