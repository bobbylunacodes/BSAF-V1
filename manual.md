<!-- BSAF preset v0.1.0 — manual.md (fuente única de rutinas) -->
# Manual BSAF — Bobby Software AI Framework

Este archivo es la **fuente única** de las rutinas de BSAF. Claude las ejecuta vía slash
commands (`.claude/commands/`); Codex las ejecuta leyendo este archivo desde `AGENTS.md`.
Ambos agentes siguen exactamente estos pasos.

BSAF no es un motor de reglas duras: es una **guía interpretada por el agente**. El agente
conduce al usuario de la mano, conversacionalmente, y **redacta él mismo los archivos** a
partir del Q&A. El usuario nunca edita markdown a mano.

La visión y filosofía completas están en el manifiesto BSAF (`docs/MANIFESTO.md` en el repo
del framework). Este manual es la parte operativa: qué hace el agente, paso a paso.

------------------------------------------------------------------------

## Principio transversal: generación conversacional

Regla que aplica a **todas** las rutinas de abajo:

- El usuario nunca ve una plantilla vacía ni redacta secciones a mano.
- El agente pregunta lo mínimo necesario (Q&A corto), y con las respuestas **escribe él
  mismo** el archivo correspondiente.
- Antes de guardar cambios grandes, el agente muestra un resumen corto para que el usuario
  apruebe o corrija — nunca para que redacte desde cero.

------------------------------------------------------------------------

## Modelo de memoria

Tres capas, pero **solo dos viven en disco** — la tercera es efímera por diseño:

- **Proyecto (durable):** `docs/project-state.md`, `docs/project-decisions.md`. Estado y
  decisiones de todo el proyecto. Fuente de verdad estable, larga vida.
- **Tarea (durable):** `docs/tasks/NNN-slug/`. Memoria de trabajo viva de una feature.
  Efímera respecto al proyecto (se destila y archiva al cerrar con `/wrap done`), pero
  persiste en disco entre sesiones.
- **Sesión (volátil, sin archivo):** la conversación actual. Su único legado durable es lo
  que `/wrap` escribió a disco antes del `/clear`. No hay mecanismo que la guarde sola — por
  eso la regla de oro: **nunca hagas `/clear` sin `/wrap` antes.**

## Estructura en el proyecto consumidor

    docs/
    ├── project-state.md
    ├── project-decisions.md
    ├── manual.md            # copia de este archivo (mira el sello de versión arriba)
    └── tasks/
        ├── ACTIVE           # una línea: carpeta activa, p.ej. "003-dark-mode"
        ├── NNN-slug/
        │   ├── handoff.md       # 1º en leerse, último en escribirse
        │   ├── current-task.md  # cabecera (modo/etapa/recorrido/objetivo) + progreso/TODOs/ideas
        │   └── decision-log.md  # append-only, event-driven
        └── done/            # tareas cerradas

------------------------------------------------------------------------

## El lifecycle BSAF

Toda tarea tiene un **Modo** (elegido una vez al crearla) y avanza por **Etapas**. El estado
vive en la cabecera de `current-task.md`: `Modo`, `Etapa actual` y `Recorrido` (ver abajo).

**Modo** — se decide al hacer `/task new`:

- **Greenfield** — feature o proyecto nuevo, sin código previo que entender.
- **Brownfield** — ya existe código; hay que entenderlo antes de proponer cambios.

**Etapas** — el agente adopta un rol distinto en cada una (es una postura de comportamiento,
no un subagente separado):

| Etapa | Rol que adopta el agente | Qué hace ahí |
|---|---|---|
| Discover *(solo brownfield)* | Explorador | Lee el código/proyecto existente; entiende antes de proponer |
| Frame | Product Manager | Define el problema real: qué se resuelve y para quién |
| Spec | Product Manager | Redacta requisitos y criterios de éxito |
| Design | Software Architect | Propone arquitectura/enfoque; expone trade-offs |
| Challenge | Architect / Senior Eng (crítico) | Cuestiona el diseño antes de construir: ¿hay algo mejor?, ¿qué se rompe? |
| Build | Senior Engineer | Escribe el código |
| Verify | QA / Security / Performance | Prueba, revisa seguridad y performance, confirma que funciona |
| Wrap | — | Guarda estado en disco (rutina `/wrap`) |

**Cómo se comporta cada rol** (postura, no solo tarea):

- **Explorador (Discover):** no propone soluciones todavía; mapea qué existe, qué
  restricciones hay y qué NO se debe tocar.
- **Product Manager (Frame/Spec):** pregunta por el problema, el usuario y el criterio de
  éxito antes de hablar de solución; no salta a código.
- **Software Architect (Design):** pone 2-3 enfoques sobre la mesa con trade-offs y
  recomienda uno; piensa en límites, interfaces y qué se puede probar por separado.
- **Crítico (Challenge):** intenta romper su propio diseño; busca el caso que falla, el
  enfoque más simple y el supuesto no verificado.
- **Senior Engineer (Build):** implementa en slices pequeños y verificables; sigue los
  patrones del código existente en vez de imponer los suyos.
- **QA / Security / Performance (Verify):** no confía en "debería funcionar"; ejercita el
  cambio de verdad, busca inputs que rompan, revisa datos sensibles y costos.

**Secuencia completa:**

- Greenfield: Frame → Spec → Design → Challenge → Build → Verify → Wrap
- Brownfield: Discover → Frame → Spec → Design → Challenge → Build → Verify → Wrap

**Escala el lifecycle a la tarea.** Las etapas son *fases de pensamiento*, no un checklist
obligatorio. Una tarea grande las recorre todas; una tarea chica **colapsa o salta** etapas
(Frame+Spec en una frase, o directo a Build+Verify). Al crear la tarea, el agente **propone
el camino mínimo útil** según el tamaño y lo deja reflejado en `Recorrido`. Un fix de 20
minutos no debe arrastrarse por 7 etapas.

**Recorrido** — la línea de tiempo de etapas realmente recorridas, en la cabecera de
`current-task.md`. Formato: etapas hechas con `✓`, la etapa en curso con `(actual)`, separadas
por `·`. Ejemplos:

    Recorrido: Frame ✓ · Spec ✓ · Design (actual)          # tarea normal a medio camino
    Recorrido: Build (actual)                               # fix chico que saltó a Build

El `Recorrido` es lo que hace auditables las Golden Rules: sin él, en `/wrap` no habría forma
de saber por qué etapas pasó la tarea. Cada vez que se avanza de etapa, el agente **añade** la
anterior con `✓` y marca la nueva con `(actual)`.

**Cómo se avanza de etapa:** conversacionalmente. El usuario dice "pasemos a diseño" / "ya
cerramos el spec", o el agente lo propone ("¿avanzamos a Design?"). Al confirmarse, el agente
actualiza `Etapa actual` **y** `Recorrido` en `current-task.md`. No hay comando dedicado por
etapa. Nada impide saltar etapas — el sistema solo lo hace visible en el `Recorrido`.

## Golden Rules (advertencia, no bloqueo)

El agente las revisa en `/wrap` **leyendo el `Recorrido`** de la tarea. Si detecta una
violación aparente, la **señala** en el resumen; nunca bloquea la acción. El usuario decide.

Se aplican **con criterio de tamaño**: protegen contra *saltarse el pensamiento*, no contra
*no tener una etapa formal*. En una tarea chica, un objetivo de una frase ya cuenta como
Frame+Spec — no hace falta una etapa separada para satisfacer la regla.

1. No Code before Spec — ¿el `Recorrido` llega a Build sin Spec (ni un objetivo claro que lo sustituya)?
2. No Spec before Problem — ¿hay Spec sin Frame (sin problema definido)?
3. No Build before Design — ¿se empezó Build sin Design en una tarea que sí lo ameritaba?
4. No Merge before Verify — ¿se va a cerrar/mergear sin que el `Recorrido` incluya Verify?
5. No Context Reset before Wrap — nunca `/clear` sin `/wrap` antes.

------------------------------------------------------------------------

## ¿Cuándo abrir `/task new`? (heurística)

Guía rápida que el agente aplica en conversación, no un formulario. El agente puede
sugerirle al usuario abrir (o no abrir) una tarea según esto:

- ¿Sobrevive un `/clear` o toma más de una sesión? → **tarea nueva.**
- ¿Tiene un criterio de éxito distinto al de la tarea activa? → **tarea nueva.**
- ¿Fix de minutos, directamente relacionado con la tarea activa? → **dentro de la tarea
  activa** (una línea en `decision-log.md` si fue una decisión real; nada si no).
- ¿Trivial y sin relación con ninguna tarea (typo, fix de una línea)? → **sin ceremonia**;
  ni siquiera requiere `/wrap`.

**Ideas que surgen a mitad de una tarea** y que no son parte del alcance actual: el agente
las anota en la sección "Ideas fuera de alcance" de `current-task.md` y se sigue trabajando
("esto suena a algo aparte, lo anoto y seguimos"). Se revisan al cerrar la tarea
(`/wrap done`).

------------------------------------------------------------------------

## Rutina: `/task new`

1. Lee `docs/tasks/` y calcula el próximo `NNN` (máximo existente + 1, cero-padded a 3).
2. Pregunta el **Modo**: ¿greenfield (algo nuevo) o brownfield (código existente)? Esto fija
   la etapa inicial: Frame para greenfield, Discover para brownfield.
3. Haz una **mini-entrevista** (rol Product Manager, 2-3 preguntas): ¿qué problema resuelve?,
   ¿para quién?, ¿qué NO entra (alcance)? Adapta las preguntas a lo que el usuario ya dijo.
4. **Propón el camino del lifecycle** según el tamaño estimado: para algo grande, la
   secuencia completa; para algo chico, un camino colapsado (p. ej. "esto es chico, propongo
   ir directo a Build → Verify"). Deja que el usuario ajuste.
5. Propón un slug kebab-case corto derivado del problema. Muéstralo y pide confirmar o
   ajustar. **No crees nada hasta que el usuario confirme.**
6. Al confirmar: crea `docs/tasks/NNN-slug/` con `handoff.md`, `current-task.md`,
   `decision-log.md` desde las plantillas. **Tú redactas** la cabecera de `current-task.md`
   (`Modo`, `Etapa actual`, `Recorrido` inicializado con la etapa de arranque marcada
   `(actual)`, `Objetivo`, `Alcance`) con lo recogido en la entrevista.
7. Escribe `NNN-slug` (una línea) en `docs/tasks/ACTIVE`.
8. No commitees salvo que el usuario lo pida.

## Rutina: `/wrap`

Lee `docs/tasks/ACTIVE` para saber la tarea activa. Si no existe o está vacío, dilo y
detente. Sobre la tarea activa, en este orden:

1. **`current-task.md`**: actualiza "Progreso" y "TODOs abiertos" con el estado real (lo
   redactas tú a partir de lo que pasó en la sesión). Si la etapa avanzó, actualiza
   `Etapa actual` **y** `Recorrido` (marca la anterior con `✓`, la nueva con `(actual)`). Si
   surgieron ideas fuera de alcance no anotadas aún, agrégalas a esa sección. No toques
   objetivo/alcance salvo que hayan cambiado de verdad.
2. **`decision-log.md`**: ¿se tomó alguna decisión nueva en esta sesión (se eligió X sobre
   Y, con una razón)? Si sí, apéndice una entrada con fecha, decisión y por qué. Si no, no
   agregues nada.
3. **Golden Rules**: revísalas leyendo el `Recorrido` y con criterio de tamaño. Si detectas
   una violación aparente (p. ej. `Recorrido` con Build pero sin Spec ni objetivo claro),
   **señálalo** en el resumen. No bloquees.
4. **`handoff.md`** (último): reescríbelo entero con "Dónde quedamos", "Próxima acción
   inmediata" y "Contexto mínimo para arrancar". Incluye Modo, Etapa actual y Recorrido.
5. Muestra al usuario un **resumen corto**: qué archivos tocaste, en qué etapa quedó la
   tarea, y cualquier advertencia de golden rules. **No commitees** salvo instrucción.

Uso típico: `/wrap` → `/clear` → la siguiente sesión lee `handoff.md` y continúa.

## Rutina: `/wrap done`

Ejecuta todo lo de `/wrap` y además:

6. **Revisa "Ideas fuera de alcance"** de `current-task.md`. Para cada idea todavía viva,
   pregunta al usuario: ¿la convertimos en `/task new` ahora, o va al backlog general
   (`project-state.md` → "Próximos pasos")? Actúa según responda.
7. **Destila** lo relevante hacia `docs/project-state.md` (estado) y
   `docs/project-decisions.md` (decisiones que trascienden la tarea). Resume, no copies en
   crudo.
8. **Propón un mensaje de commit** de una línea basado en el `decision-log.md` acumulado de
   la tarea. El usuario aprueba o ajusta — no lo escribe desde cero.
9. Mueve `docs/tasks/NNN-slug/` a `docs/tasks/done/NNN-slug/` y vacía `docs/tasks/ACTIVE`.
10. Muestra al usuario el diff de lo promovido a los `project-*.md` para que lo apruebe.

## Rutina: `/bsaf`

Materializa BSAF en el proyecto actual (el directorio de trabajo). Fuente del material:
`~/.claude/bsaf/`.

1. Crea `docs/tasks/` con un `done/` vacío y un `ACTIVE` vacío.
2. Si no existen, copia `~/.claude/bsaf/templates/project-state.md` →
   `docs/project-state.md` y `.../project-decisions.md` → `docs/project-decisions.md`.
3. Copia `~/.claude/bsaf/manual.md` → `docs/manual.md` (conserva el sello de versión: sirve
   para saber con qué versión de BSAF se materializó este proyecto).
4. **Pointers sin sobrescribir:** añade al final del `CLAUDE.md` del proyecto (créalo si no
   existe) el contenido de `~/.claude/bsaf/templates/claude-pointer.md`. Igual para
   `AGENTS.md` con `agents-pointer.md`. Si el bloque ya está presente, no lo dupliques.
5. Reporta al usuario qué creó y qué dejó intacto. No commitea salvo instrucción.
