# BSAF-01 — MVP Design Spec

**Fecha:** 2026-07-05
**Estado:** Aprobado por usuario, pendiente de plan de implementación

## Contexto

Existen dos insumos previos:

1. **MDpreset-bobbylunacodes** — un preset de documentación funcional para trabajar con
   Claude Code/Codex. Su mecánica: `manual.md` como fuente única de rutinas, tres slash
   commands delgados (`/task`, `/wrap`, `/project-init`), memoria en dos capas (proyecto/
   tarea) sobre `docs/`, y pointers no-destructivos inyectados en `CLAUDE.md`/`AGENTS.md`.
2. **BSAF Handbook Manifesto v0.2** — un manifiesto conceptual (metodología de ingeniería
   AI-native): lifecycle de etapas (Frame→Spec→Design→Challenge→Build→Verify→Wrap), roles
   de IA por etapa, memoria en tres capas (proyecto/tarea/**sesión**), 5 "golden rules".

BSAF-01 es la fusión de ambos: se parte del código real de MDpreset (fork y evolución
directa, no un `git fork` de GitHub) y se extiende con la capa conceptual del manifiesto,
manteniendo todo utilizable en horas — sin sobre-construir.

## Objetivo

Un preset de documentación instalable que:
- Preserva la mecánica probada de MDpreset (memoria en disco, clearing sobre compacting).
- Añade lifecycle greenfield/brownfield y roles como guía de comportamiento del agente.
- Es 100% conversacional: el usuario nunca edita markdown a mano, el agente redacta todo a
  partir de Q&A.
- No requiere que el usuario lea el manifiesto para operarlo — el manual guía al agente,
  el agente guía al usuario.

## Fuera de alcance (explícitamente, para próximas iteraciones)

- Un slash command dedicado por etapa del lifecycle (`/design`, `/verify`, etc.).
- Subagentes reales por rol (`.claude/agents/*.md`).
- Bloqueo duro de golden rules (hoy son advertencias, no gates).
- Vocabulario, Playbooks, Templates como entregables independientes (roadmap v0.3+ del
  manifiesto original).

## Arquitectura

Se mantiene el patrón de MDpreset: **`manual.md` es la única fuente de verdad de las
rutinas**; los slash commands de Claude son thin wrappers hacia él; Codex lo lee vía
`AGENTS.md`. No hay lógica programática que fuerce el lifecycle — todo es interpretado por
el agente en base al manual, conversacionalmente.

```
BSAF-01/
├── docs/
│   └── MANIFESTO.md          # visión, legible por humanos (no ejecuta rutinas)
├── manual.md                  # fuente única de rutinas (ejecutable por el agente)
├── README.md
├── install.sh                 # instala a ~/.claude/commands/ y ~/.claude/bsaf/
├── AGENTS.md                   # instrucciones para editar ESTE repo (el preset), no se inyecta a nadie
├── CLAUDE.md                   # ídem, para Claude Code editando este repo
├── .claude/commands/
│   ├── task.md
│   ├── wrap.md
│   └── bsaf.md
└── templates/
    ├── project-state.md
    ├── project-decisions.md
    ├── claude-pointer.md       # snippet que /bsaf INYECTA al CLAUDE.md de un proyecto consumidor
    ├── agents-pointer.md       # snippet que /bsaf INYECTA al AGENTS.md de un proyecto consumidor
    └── task/
        ├── current-task.md    # MODIFICADO: + Modo, Etapa actual, Ideas fuera de alcance
        ├── decision-log.md
        └── handoff.md
```

Al instalarse en un proyecto consumidor vía `/bsaf`, el layout de ese proyecto
(`docs/project-state.md`, `docs/tasks/NNN-slug/`, etc.) es idéntico al de MDpreset — sin
cambios estructurales ahí, solo cambia el contenido de `manual.md` y de `current-task.md`.

## Componentes

### 1. Lifecycle (nuevo en `manual.md`)

Dos modos, elegidos una sola vez al crear la tarea:

- **Greenfield:** Frame → Spec → Design → Challenge → Build → Verify → Wrap
- **Brownfield:** Discover → Frame → Spec → Design → Challenge → Build → Verify → Wrap

Cada etapa sugiere un rol que el agente adopta como guía de comportamiento (no un
subagente separado, solo una postura/checklist de prompt):

| Etapa | Rol sugerido | Qué hace el agente ahí |
|---|---|---|
| Discover *(solo brownfield)* | — | Explora el código existente antes de proponer nada |
| Frame | Product Manager | Define el problema real y para quién |
| Spec | Product Manager | Redacta requisitos y criterios de éxito |
| Design | Software Architect | Propone arquitectura/enfoque, trade-offs |
| Challenge | Architect / Senior Eng (modo crítico) | Cuestiona el diseño antes de construir |
| Build | Senior Engineer | Escribe el código |
| Verify | QA / Security / Performance | Prueba, revisa seguridad y performance |
| Wrap | — | Guarda estado en disco |

Las transiciones de etapa son **conversacionales**: el usuario dice "pasemos a diseño" o
el agente lo propone ("¿ya cerramos el spec, avanzamos a Design?"), y el agente actualiza
el campo `Etapa actual` en `current-task.md` él mismo. No existe comando dedicado que la
fuerce.

### 2. Golden Rules (nuevo en `manual.md`, sección advisory)

Las 5 reglas del manifiesto, revisadas por el agente durante `/wrap` como **checklist de
advertencia**, no como gate bloqueante:

- No Code before Spec
- No Spec before Problem
- No Build before Design
- No Merge before Verify
- No Context Reset before Wrap

Si el agente detecta una violación aparente (p. ej. `Etapa actual: Build` pero nunca hubo
`Etapa actual: Spec` registrada), lo señala al usuario en el resumen de `/wrap`. El usuario
decide si le importa o no — nunca bloquea la acción.

### 3. Memoria de 3 capas (documentado en `manual.md`)

- **Proyecto** — `docs/project-state.md`, `docs/project-decisions.md` (igual que MDpreset).
- **Tarea** — `docs/tasks/NNN-slug/*` (igual que MDpreset).
- **Sesión** — la conversación viva; efímera; destruida al `/clear` después de `/wrap`. No
  requiere archivo nuevo, es un concepto documentado para completar el modelo del
  manifiesto.

### 4. `current-task.md` — cambios de template

Se agregan tres piezas a la cabecera/cuerpo existente:

```
# Tarea — <NNN-slug>
**Modo:** <Greenfield|Brownfield>
**Etapa actual:** <Discover|Frame|Spec|Design|Challenge|Build|Verify>
**Objetivo:** <una frase>
**Alcance:** <qué entra / qué no>

## Progreso
...

## TODOs abiertos
...

## Ideas fuera de alcance
<cosas que surgieron a mitad de la tarea, no parte del alcance actual — se revisan en
/wrap done>

## Bugs/riesgos de esta tarea
...
```

### 5. Heurística: ¿cuándo abrir `/task new`?

Documentada en `manual.md` como guía rápida que el agente aplica en conversación, no como
formulario:

- ¿Sobrevive un `/clear` o toma más de una sesión? → tarea nueva.
- ¿Tiene un criterio de éxito distinto al de la tarea activa? → tarea nueva.
- ¿Fix de minutos, directamente relacionado a la tarea activa? → dentro de la tarea activa
  (línea en `decision-log.md` si fue una decisión real, nada más si no).
- ¿Trivial y sin relación a ninguna tarea (typo, fix de una línea)? → sin ceremonia, ni
  siquiera requiere `/wrap`.

Ideas que surgen a mitad de tarea y que **no** son parte del alcance actual: se anotan en
"Ideas fuera de alcance" de `current-task.md` y se sigue trabajando. Se revisan al cerrar
la tarea (`/wrap done`): el agente pregunta si alguna debe convertirse en tarea nueva o
pasar al backlog general (`project-state.md` → "Próximos pasos").

### 6. Generación conversacional (Q&A-driven)

Regla transversal, no una feature aislada: el usuario nunca edita los `.md` a mano.

- **`/task new`**: pregunta greenfield/brownfield, luego hace una mini-entrevista (2-3
  preguntas: qué problema, para quién, qué no entra) y redacta él mismo objetivo/alcance de
  `current-task.md`. El usuario nunca ve una plantilla vacía.
- **Cada etapa** arranca con Q&A corto según su rol (Design pregunta trade-offs, Verify
  pregunta si se probó y riesgos, etc.) y el agente traduce las respuestas a la sección
  correspondiente.
- **`/wrap`**: el agente resume solo lo que pasó en la sesión (progreso, TODOs, decisión) y
  muestra un resumen corto para aprobar/corregir — nunca pide que el usuario redacte desde
  cero.

### 7. `/wrap done` — cambios de rutina

Además de los pasos existentes de MDpreset (destilar a project docs, mover tarea a
`done/`, mostrar diff para aprobar):

- Revisa "Ideas fuera de alcance": para cada una viva, pregunta si se convierte en
  `/task new` ahora o pasa a "Próximos pasos" de `project-state.md`.
- Propone un mensaje de commit de una línea basado en el `decision-log.md` acumulado de la
  tarea — el usuario aprueba o ajusta, no lo escribe desde cero.

### 8. Rebranding e instalación

- Repo nuevo: **BSAF-01** (privado).
- `install.sh`: destino `~/.claude/bsaf/` (antes `~/.claude/mdpreset/`) — convive sin
  conflicto si el usuario todavía tiene MDpreset instalado en su carpeta original.
- `/task` y `/wrap` mantienen el mismo nombre — cero fricción; si ya estaban instalados
  desde MDpreset, se sobrescriben con la versión BSAF.
- `/project-init` se renombra a **`/bsaf`** — nombre más memorable y evita choque si el
  usuario todavía tiene el `/project-init` de MDpreset instalado (pueden convivir).
- `README.md`, `CLAUDE.md`/`AGENTS.md` (del propio repo BSAF-01, instrucciones para quien
  edite el preset): referencias "MDpreset" → "BSAF".
- El manifiesto (`BSAF_Handbook_Manifesto_v0.2.md`) se copia a `docs/MANIFESTO.md` — queda
  como documento de visión, separado del `manual.md` operativo.

## Flujo de extremo a extremo (ejemplo)

1. Usuario corre `/task new "agregar dark mode"` en un proyecto con BSAF instalado.
2. Agente pregunta: ¿greenfield o brownfield? → "greenfield".
3. Agente hace mini-entrevista PM (problema/para quién/qué no entra), redacta
   `current-task.md` con `Modo: Greenfield`, `Etapa actual: Frame`, objetivo y alcance ya
   llenos.
4. Sesión avanza. Usuario dice "pasemos a diseño" → agente actualiza `Etapa actual:
   Design`, adopta postura de Architect, pregunta trade-offs.
5. A mitad de sesión surge una idea no relacionada → agente la anota en "Ideas fuera de
   alcance" y sigue.
6. `/wrap` → agente resume progreso/TODOs, revisa golden rules (¿hubo Build sin Spec
   registrado? no en este caso), reescribe `handoff.md`.
7. Sesiones después, tarea completa → `/wrap done` → destila a `project-state.md`/
   `project-decisions.md`, revisa "Ideas fuera de alcance" (usuario decide backlog vs.
   tarea nueva), propone commit message, mueve la tarea a `done/`.

## Validación

Walkthrough manual end-to-end antes de dar por cerrado el MVP:
1. `./install.sh` en local, confirmar que deja comandos en `~/.claude/commands/` y material
   en `~/.claude/bsaf/`.
2. `/bsaf` en un proyecto de prueba vacío, confirmar estructura `docs/` y pointers.
3. `/task new` completo (greenfield y brownfield) confirmando que el agente redacta el
   archivo, no el usuario.
4. Cambio de etapa conversacional, confirmar que se actualiza el campo.
5. `/wrap` y `/wrap done` completos, confirmando resumen agente-redactado, golden rules
   advisory, manejo de "Ideas fuera de alcance", y propuesta de commit message.

No hay tests automatizados aplicables (es un preset de documentación/markdown, no
código ejecutable) — la validación es funcional/manual.
