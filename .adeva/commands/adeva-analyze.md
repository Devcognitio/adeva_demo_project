---
description: "ADEVA SDD fase 5b: análisis de consistencia entre spec, plan y tareas. Solo lectura."
argument-hint: "[foco opcional]"
---

# adeva-analyze

Entrada del usuario: el texto que el usuario escribió junto al comando

## Reglas
- **Solo lectura**: no modifiques ningún archivo. Ofrece las correcciones y espera aprobación.
- Un conflicto con la constitución es siempre **CRITICAL** y bloquea `adeva-implement`.
- Máximo 50 hallazgos; agrupa el resto en un resumen.

## Pasos
1. Verifica los prerrequisitos:
   ```powershell
   powershell -NoProfile -ExecutionPolicy Bypass -File .adeva/scripts/powershell/check-prerequisites.ps1 -Require "tasks" -Json
   ```
   ```bash
   bash .adeva/scripts/bash/check-prerequisites.sh --require "tasks" --json
   ```
   Usa la variante de tu sistema operativo: PowerShell en Windows, bash en macOS o Linux.
2. Lee constitución, `spec.md`, `qa-review.md`, `plan.md` y `tasks.md`.
3. Detecta:
   - **Duplicación:** requisitos casi idénticos.
   - **Ambigüedad:** adjetivos sin métrica (rápido, seguro, intuitivo), marcadores sin resolver.
   - **Subespecificación:** RF sin resultado medible, tareas que referencian componentes no definidos.
   - **Constitución:** violaciones de cualquier principio o puerta de calidad.
   - **Cobertura:** RF sin tarea, tareas sin RF, RF sin prueba prevista en el plan, SC sin forma de medirse, valores de SC o casos límite sin tarea de prueba, "Hecho cuando" de pruebas que asume que todo falla cuando una tarea previa ya lo cumple, y promesas de exactitud o rangos abiertos sin prueba diferencial o por propiedades.
   - **Inconsistencia:** terminología distinta para lo mismo, orden de tareas que contradice dependencias.
4. Asigna severidad: CRITICAL, HIGH, MEDIUM o LOW.
5. Reporta en el chat:
   - Tabla `ID | Categoría | Severidad | Ubicación | Resumen | Recomendación`.
   - Tabla de cobertura `RF | ¿Tiene tarea? | IDs de tarea | ¿Tiene prueba?`.
   - Métricas: total de RF, total de tareas, % de cobertura, conteo por severidad.
6. Si hay CRITICAL, recomienda corregir antes de implementar. Pregunta si deseas que proponga las ediciones concretas.
