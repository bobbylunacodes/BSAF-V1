#!/usr/bin/env bash
set -euo pipefail

SRC="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
DEST_CMD="$HOME/.claude/commands"
DEST_HOME="$HOME/.claude/bsaf"

mkdir -p "$DEST_CMD" "$DEST_HOME"

# Respalda cualquier comando existente antes de sobrescribirlo (p. ej. un MDpreset previo).
# OJO: fuera de $DEST_CMD — una subcarpeta ahí la carga Claude Code como namespace de comandos.
BACKUP="$DEST_HOME/command-backup"
backed_up=0
for cmd in wrap task bsaf; do
  if [ -f "$DEST_CMD/$cmd.md" ]; then
    mkdir -p "$BACKUP"
    cp "$DEST_CMD/$cmd.md" "$BACKUP/$cmd.md"
    backed_up=1
  fi
done

cp "$SRC/.claude/commands/wrap.md" "$DEST_CMD/wrap.md"
cp "$SRC/.claude/commands/task.md" "$DEST_CMD/task.md"
cp "$SRC/.claude/commands/bsaf.md" "$DEST_CMD/bsaf.md"

cp "$SRC/manual.md" "$DEST_HOME/manual.md"
rm -rf "$DEST_HOME/templates"
cp -R "$SRC/templates" "$DEST_HOME/templates"

echo "BSAF instalado:"
echo "  comandos → $DEST_CMD (wrap, task, bsaf)"
echo "  material → $DEST_HOME (manual.md, templates/)"
if [ "$backed_up" -eq 1 ]; then
  echo "  respaldo de comandos previos → $BACKUP"
fi
