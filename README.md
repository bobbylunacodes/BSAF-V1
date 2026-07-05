# BSAF — Bobby Software AI Framework

Un framework de ingeniería de software **AI-native**: memoria de trabajo por tarea
(clearing-first) + un lifecycle guiado que el agente interpreta y conduce conversacionalmente.

Evolución directa de [MDpreset](https://github.com/bobbylunacodes/MDpreset-bobbylunacodes):
conserva su mecánica probada (guardar estado en disco, preferir **clearing** sobre
compacting) y le suma la metodología del [manifiesto BSAF](docs/MANIFESTO.md) — lifecycle
greenfield/brownfield, roles por etapa y golden rules.

## Idea central

Preferir **clearing** sobre compacting: cierras la sesión guardando el estado en disco y la
siguiente sesión lo retoma. El agente te guía de la mano por el lifecycle y **redacta él
mismo los archivos** a partir de la conversación — tú nunca editas markdown a mano.

## Qué incluye
- `manual.md` — rutinas canónicas + lifecycle (fuente única para Claude y Codex).
- `docs/MANIFESTO.md` — la visión y filosofía completas, legibles por humanos.
- `.claude/commands/` — slash commands de Claude: `/wrap`, `/task`, `/bsaf`.
- `templates/` — andamiaje de docs por tarea (con Modo y Etapa del lifecycle) + pointers.
- `install.sh` — instala comandos y material a nivel usuario.

## El lifecycle

Cada tarea tiene un **Modo** y avanza por **Etapas**, con el agente adoptando un rol en cada
una:

- **Greenfield** (algo nuevo): Frame → Spec → Design → Challenge → Build → Verify → Wrap
- **Brownfield** (código existente): Discover → Frame → Spec → Design → Challenge → Build → Verify → Wrap

Las etapas avanzan conversacionalmente (le dices "pasemos a diseño"); no hay un comando por
etapa. Ver [manual.md](manual.md) para el detalle.

## Instalar (una vez)

    ./install.sh

Deja los comandos en `~/.claude/commands/` y el material en `~/.claude/bsaf/`.

## Usar en un proyecto

    # dentro del repo del proyecto:
    /bsaf                # materializa docs/tasks/, project-*.md, docs/manual.md y pointers
    /task new <desc>     # abre una tarea (pregunta modo + mini-entrevista)
    # ...trabajas, avanzas etapas conversacionalmente...
    /wrap                # cierra sesión guardando estado; luego /clear
    /wrap done           # cierra la tarea, destila a docs de proyecto, propone commit

## Codex

Codex lee `AGENTS.md` del proyecto → `docs/manual.md`, y ejecuta las mismas rutinas.
