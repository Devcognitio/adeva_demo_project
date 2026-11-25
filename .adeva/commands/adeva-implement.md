---
description: "ADEVA SDD fase 6: implementa UNA tarea con test-first, la marca y se detiene."
argument-hint: "[T00N opcional; por defecto la siguiente pendiente]"
---

# adeva-implement

Entrada del usuario: el texto que el usuario escribió junto al comando

## Reglas (no negociables)
- **Una sola tarea por invocación.** Al terminarla: marca `[x]`, muestra la evidencia y **PÁRATE**. No empieces la siguiente sin orden explícita.
- **Test-first:** escribe el test, ejecútalo y muestra que falla; luego implementa hasta verlo en verde. Muestra la salida de la suite.
- Respeta la constitución y el plan. Si la tarea exige algo no previsto en la spec o el plan, detente y sugiere `adeva-change`.
- No toques archivos fuera del alcance de la tarea.

## Pasos
1. Verifica los prerrequisitos:
   ```powershell
   powershell -NoProfile -ExecutionPolicy Bypass -File .adeva/scripts/powershell/check-prerequisites.ps1 -Require "tasks" -Json
   ```
   ```bash
   bash .adeva/scripts/bash/check-prerequisites.sh --require "tasks" --json
   ```
   Usa la variante de tu sistema operativo: PowerShell en Windows, bash en macOS o Linux.
2. Si existe `checklists/`, verifica que no tenga ítems sin marcar; si los hay, pregunta si se continúa.
3. Si `adeva-analyze` reportó hallazgos CRITICAL sin resolver, detente.
4. Selecciona la tarea: la indicada en la entrada o la primera `- [ ]` cuyas dependencias estén completas. Muestra su ID, descripción, RF y "Hecho cuando".
5. Ejecuta el ciclo test-first y verifica las puertas de calidad de la constitución (compilación, tests).
6. **Tareas de pruebas funcionales ADEVA** (fase de Pulido), según `.adeva/adeva-tools.md`:
   - API → capacidad `qa.api-testing` (ejecución solo con `curl` directo; persiste el reporte con los resultados).
   - Web E2E → capacidad `qa.functional-automation` (ejecución con Playwright vía el MCP de ADEVA QA; sin scripts locales).
   - Móvil → capacidad `qa.mobile-functional` (Maestro, vía el MCP de ADEVA QA).
   - Sin el MCP de ADEVA QA, las E2E y móviles no se ejecutan ni se generan scripts para reemplazarlas: anota en la tarea "no ejecutada: <motivo>" (normalmente "no incluida en el plan"), márcala `[x]` y continúa. Las de API con `curl` sí se ejecutan en cualquier plan.
   - Ampliar cobertura de código ya existente (tareas cuyo "Hecho cuando" lo pida) → capacidad `dev.test-generator` con `full_files` o `diff` del código y `report_id` = ID de la tarea. Solo propone pruebas: cada una se escribe, se ejecuta y se revisa como cualquier test. Nunca reemplaza el test-first de una tarea nueva.
   Las de QA requieren casos de prueba aprobados (`approved/test-cases/`) y el `work_item_id`.
7. Marca la tarea `[x]` en `tasks.md` solo si su "Hecho cuando" se cumple. Actualiza la fase en `specs/README.md` a **6. Implementación**.
8. Reporta: tarea completada, archivos tocados, salida de la suite, próxima tarea sugerida. **PÁRATE.**
9. Cuando no queden tareas, sugiere `adeva-validate`.
