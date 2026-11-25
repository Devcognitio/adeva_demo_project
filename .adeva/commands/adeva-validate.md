---
description: "ADEVA SDD fase 7: valida RF por RF con evidencia, code review ADEVA independiente y veredicto final."
argument-hint: "[work item opcional]"
---

# adeva-validate

Entrada del usuario: el texto que el usuario escribió junto al comando

## Reglas
- Cada RF, SC y CF necesita evidencia concreta (test, reporte ADEVA o verificación manual descrita). Sin evidencia = ⬜ sin verificar.
- **Revisión independiente.** El code review lo hace un revisor distinto del autor del código: un subagente sin el historial de la implementación, otra sesión, otro modelo o una persona. El revisor recibe el código, la spec, la constitución y los casos aprobados, nunca el razonamiento del autor. Si la capacidad responde que delega la revisión al agente (por ejemplo `mode: delegated_to_user_agent_llm`), esa revisión también debe hacerla un revisor independiente, no tú.
- **Reproducción.** Antes de reportar un hallazgo del revisor, el autor lo reproduce (prueba, comando o sonda). Lo que no se reproduce se descarta con una nota; no se inventan ni se exageran hallazgos.
- **Criterio de salida** (los valores salen de la constitución). Una ronda de revisión aprueba solo si se cumplen las tres condiciones: puntaje ≥ mínimo, cero hallazgos Críticos o Altos abiertos, y cada hallazgo Medio con una decisión documentada (corregir o aceptar). Los Bajos pueden quedar como observaciones.
- **Rondas.** Si la ronda no aprueba, los defectos se vuelven tareas nuevas en `tasks.md`; tras corregirlos se abre otra ronda con un revisor independiente nuevo, centrada en las correcciones y sus regresiones. Al alcanzar el máximo de rondas de la constitución, no abras otra: presenta al responsable las opciones (cerrar con limitaciones aceptadas, abrir `adeva-change` o suspender) y espera su decisión.
- El veredicto es uno de:
  - **SPEC CUMPLIDA:** todo está ✅, todas las puertas de calidad aplicables pasan y la revisión fue independiente. Una puerta o prueba registrada como "no ejecutada" por una capacidad con `manual_mode: none` (ver `.adeva/adeva-tools.md`) no aplica: no bloquea este veredicto y queda visible en `validation.md`.
  - **SPEC CUMPLIDA CON LIMITACIONES ACEPTADAS:** todas las puertas aplicables pasan, la revisión fue independiente y cada elemento que no está ✅ está cubierto por una limitación de la tabla. Ninguna limitación puede ser Crítica ni Alta, y la aceptación la da el responsable de forma explícita (tú nunca aceptas una limitación por tu cuenta).
  - **CUMPLIMIENTO PARCIAL:** falta alguna puerta aplicable, hay elementos ⚠️ o ⬜ sin limitación aceptada, o no hubo revisión independiente.
  - **SPEC NO CUMPLIDA:** algún RF ❌ o un hallazgo Crítico o Alto abierto.
- No corrijas código aquí. Los fallos se convierten en tareas nuevas o en `adeva-change`.

## Pasos
1. Prepara la validación:
   ```powershell
   powershell -NoProfile -ExecutionPolicy Bypass -File .adeva/scripts/powershell/check-prerequisites.ps1 -Require "tasks" -Template "validation" -Json
   ```
   ```bash
   bash .adeva/scripts/bash/check-prerequisites.sh --require "tasks" --template "validation" --json
   ```
   Usa la variante de tu sistema operativo: PowerShell en Windows, bash en macOS o Linux.
   Usa `TEMPLATE_FILE`. Si ya existe `validation.md` de una ronda anterior, abre la ronda siguiente y deja referencia a la anterior (commit, puntaje y hallazgos).
2. Verifica que todas las tareas estén `[x]`; si no, lista las pendientes.
3. Ejecuta la suite de pruebas y la compilación del proyecto; registra la salida.
4. **Capacidad ADEVA `qa.test-case`:** si aún no hay casos aprobados para la historia, parte del borrador de `adeva-qa` (o redáctalo con la plantilla que devuelve la capacidad con `coverage_type` = `full` y `user_story_file`: felices, límites y errores, al menos uno por RF), envíalo con `work_item_id` = `NNN-nombre` (o el ID real del work item) y llévalo a aprobados con el flujo borrador → aprobación → publicación de `.adeva/adeva-tools.md`.
5. **Revisión de código** (según `.adeva/adeva-tools.md`), siempre a cargo de un revisor independiente que recibe los archivos tocados según `tasks.md`, la historia y los casos aprobados:
   - Con la suite QA: capacidad `qa.code-review` con `work_item_id` (o `NNN-nombre` sin work item). El servidor delega la revisión; el revisor la redacta y se envía en `final_code_review_markdown`.
   - Sin la suite QA pero con DEV: capacidad `dev.pr-review` con `diff` de los cambios de la spec y `report_id` = `NNN-nombre`, como base de la revisión.
   - Sin ninguna: el revisor la hace en modo manual.
   En todos los casos el informe, en `code-reviews/<work_item_id>-review.md`, incluye puntaje `X/100` trazado a RF y casos, hallazgos por severidad con evidencia, quién revisó y uno de los veredictos canónicos (`✔ Approved with recommendations`, `⚠ Fix before merge`, `✖ Not approved`). Persístelo y verifícalo según el protocolo.
6. **Puerta de seguridad** (con la suite DevSecOps disponible): capacidad `devsecops.secret-scanning` sobre los archivos tocados; si el código construye prompts, orquesta agentes o expone tools a un LLM, también `devsecops.sast-llm`; luego `devsecops.security-gate` en modo `application` para consolidar. `BLOCK` cuenta como hallazgo Crítico y `WARN` como Medio en el criterio de salida. Sin la suite, no la simules ni la hagas a mano: regístrala como "no ejecutada: <motivo>" (normalmente "no incluida en el plan") en las secciones 3 y 5 de `validation.md`. No aplica, así que no bloquea el veredicto.
7. Reproduce cada hallazgo y aplica el criterio de salida. Si la ronda no aprueba, crea las tareas de corrección, registra la ronda en `validation.md` con veredicto parcial o no cumplido y **detente**.
8. Si quedan hallazgos o elementos ⚠️ que el responsable decida aceptar, regístralos en la tabla de limitaciones con su condición, severidad, decisión, responsable y fecha.
9. **Capacidad ADEVA `qa.non-functional`** (si el plan la prevé): solo con el veredicto `✔ Approved with recommendations`. Invócala con `work_item_id` y `code_review_markdown` = contenido completo de `code-reviews/<work_item_id>-review.md` (el servidor lo exige), y persiste la propuesta.
10. Llena `validation.md` RF por RF, criterios, evidencia ADEVA (con el proveedor de cada capacidad: mcp de qué suite, manual o no ejecutada), revisión, puertas, limitaciones y veredicto. Si alguna capacidad fue en manual o quedó no ejecutada, llena también *Cobertura con los MCP de Adeva* con lo que quedó fuera y qué habría aportado cada suite (ver `.adeva/adeva-tools.md`); si todo pasó por los MCP, borra esa sección.
11. Actualiza estado y fase en `spec.md` y `specs/README.md` (Cumplida / Cumplida con limitaciones / Parcial / No cumplida).
