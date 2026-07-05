#!/usr/bin/env bash
set -euo pipefail

SRC="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
DEST_CMD="$HOME/.claude/commands"
DEST_HOME="$HOME/.claude/bsaf"

mkdir -p "$DEST_CMD" "$DEST_HOME"
cp "$SRC/.claude/commands/wrap.md" "$DEST_CMD/wrap.md"
cp "$SRC/.claude/commands/task.md" "$DEST_CMD/task.md"
cp "$SRC/.claude/commands/bsaf.md" "$DEST_CMD/bsaf.md"

cp "$SRC/manual.md" "$DEST_HOME/manual.md"
rm -rf "$DEST_HOME/templates"
cp -R "$SRC/templates" "$DEST_HOME/templates"

echo "BSAF instalado:"
echo "  comandos → $DEST_CMD (wrap, task, bsaf)"
echo "  material → $DEST_HOME (manual.md, templates/)"
