# log_entry.py

Appends a dated bullet entry to a named section in `LEARNINGS.md`.

## File

`/mnt/c/Users/barlo/projects/bin/log_entry.py`

## Usage

```
python3 log_entry.py <section> <text...>
```

Appends `- YYYY-MM-DD - <text>` to the `## <section>` block in `LEARNINGS.md`.

## Shell Shortcuts

Install via `log_entry.setup.sh`. Once sourced, use these commands anywhere:

| Command      | Section    | Example                                  |
|--------------|------------|------------------------------------------|
| `slearn`     | Learn      | `slearn decorators are just wrappers`    |
| `stodo`      | Todo       | `stodo refactor the auth module`         |
| `sbook`      | Book       | `sbook The Pragmatic Programmer`         |
| `sidea`      | Idea       | `sidea auto-summarise daily logs at 9pm` |
| `scomplete`  | Complete   | `scomplete finished the MCP server`      |

All arguments after the command name are joined into a single entry — no quotes needed.

## Target file

`/mnt/c/Users/barlo/projects/LEARNINGS.md`

The section header (e.g. `## Learn`) must already exist in that file or the script exits with an error.

## Setup

```bash
bash /mnt/c/Users/barlo/projects/bin/log_entry.setup.sh
source ~/.bashrc
```
