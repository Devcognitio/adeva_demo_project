<!-- ADEVA-SDD START -->
## ADEVA SDD

Este proyecto usa **ADEVA SDD** (Spec-Driven Development de Devco). Reglas para cualquier agente de IA:

- Nada se programa sin `spec.md`, `plan.md` y `tasks.md` aprobados en `specs/NNN-nombre/`. La constitución `.adeva/memory/constitution.md` prevalece sobre todo.
- Flujo: constitution → specify → clarify → qa → plan → tasks → analyze → implement (una tarea por vez) → validate; los cambios de alcance pasan por change.
- Cuando el usuario pida una fase (por ejemplo "`/adeva-specify` …" o "adeva specify …"), abre y sigue al pie de la letra `.adeva/commands/adeva-<fase>.md`, aunque tu agente no tenga ese comando registrado.
- Las herramientas ADEVA (suites QA, DEV y DevSecOps) se piden como capacidades y se resuelven según `.adeva/adeva-tools.md` (ADEVA CLI → MCP → manual). Antes de usarlas verifica qué MCP de Adeva están instalados y disponibles (`/adeva-tools` muestra el estado); sin una suite, sus capacidades van en modo manual o, si no tienen equivalente manual (seguridad, E2E y móvil), se registran como "no ejecutadas" sin bloquear; nunca se inventa un resultado.
- Implementación: test-first, una tarea, marcar `[x]` y detenerse.

| Fase | Comando | Archivo de instrucciones |
| :--- | :--- | :--- |
| 0 Herramientas | `/adeva-tools` | `.adeva/commands/adeva-tools.md` |
| 1 Constitución | `/adeva-constitution` | `.adeva/commands/adeva-constitution.md` |
| 2 Spec | `/adeva-specify` | `.adeva/commands/adeva-specify.md` |
| 2b Clarify | `/adeva-clarify` | `.adeva/commands/adeva-clarify.md` |
| 3 QA | `/adeva-qa` | `.adeva/commands/adeva-qa.md` |
| 4 Plan | `/adeva-plan` | `.adeva/commands/adeva-plan.md` |
| 5 Tareas | `/adeva-tasks` | `.adeva/commands/adeva-tasks.md` |
| 5b Analyze | `/adeva-analyze` | `.adeva/commands/adeva-analyze.md` |
| 6 Implementación | `/adeva-implement` | `.adeva/commands/adeva-implement.md` |
| 7 Validación | `/adeva-validate` | `.adeva/commands/adeva-validate.md` |
| 8 Cambio | `/adeva-change` | `.adeva/commands/adeva-change.md` |
<!-- ADEVA-SDD END -->
