---
description: Crea una nueva tarea de trabajo BSAF (interactivo, sugiere modo, número y slug)
argument-hint: "new <descripción breve>"
---

Ejecuta la rutina `/task new` definida en `~/.claude/bsaf/manual.md` (sección "Rutina:
/task new"). Es interactivo y conversacional: pregunta el modo (greenfield/brownfield), hace
una mini-entrevista de Product Manager, y **redacta tú mismo** la cabecera de la tarea con
las respuestas. Sugiere número y slug, y espera confirmación antes de crear.

Argumento recibido: $ARGUMENTS

Lee primero `~/.claude/bsaf/manual.md`; si no existe, lee `docs/manual.md` del proyecto.
