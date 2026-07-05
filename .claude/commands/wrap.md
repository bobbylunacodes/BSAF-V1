---
description: Cierra la sesión BSAF guardando estado de la tarea activa (usa "done" para cerrar la tarea)
argument-hint: "[done]"
---

Ejecuta la rutina `/wrap` definida en `~/.claude/bsaf/manual.md` (sección "Rutina: /wrap").
Si el argumento es `done`, ejecuta además la sección "Rutina: /wrap done".

Argumento recibido: $ARGUMENTS

Lee primero `~/.claude/bsaf/manual.md`; si no existe, lee `docs/manual.md` del proyecto.
Sigue los pasos al pie de la letra: redacta tú los resúmenes (el usuario no escribe), revisa
las Golden Rules como advertencia, y con `done` propón un mensaje de commit. No hagas git
commit ni push salvo que se te pida.
