---
description: "ADEVA SDD fase 5: desglosa el plan en micro-tareas de 20 a 30 minutos, trazadas a RF."
argument-hint: "[preferencias de orden o alcance, p. ej. solo MVP]"
---

# adeva-tasks

Entrada del usuario: el texto que el usuario escribió junto al comando

## Reglas
- Formato estricto: `- [ ] T001 [P] [US1] Descripción con ruta exacta`, seguido de `**RF:** … · **Hecho cuando:** …`.
  - IDs consecutivos `T001`, `T002`…
  - `[P]` solo si toca archivos distintos y no depende de tareas pendientes.
  - `[USn]` obligatorio en las fases de historias; prohibido en Setup, Fundacional y Pulido.
- Cada tarea dura entre 20 y 30 minutos y su "Hecho cuando" es una condición binaria y verificable.
- Fases: Setup → Fundacional (bloquea las historias) → una fase por historia en orden de prioridad → Pulido y cierre.
- Dentro de cada historia: tests → modelos → servicios → interfaz.
- **"Hecho cuando" en tareas de prueba:** indica qué pruebas deben fallar y cuáles pueden pasar ya por tareas anteriores (TDD incremental). Ejemplo: "fallan `test_x` y `test_y`; `test_z` pasa ya por T005". Una tarea cuyas pruebas pasan todas desde el inicio no aporta un ciclo rojo → verde: fusiónala o explica qué verifica.
- Todo RF aparece en al menos una tarea.
- **Todo valor concreto** listado en un SC, en los casos límite de la spec o en los casos de prueba aprobados o en borrador aparece en al menos una tarea de prueba.
- Si el plan prevé pruebas diferenciales o por propiedades, hay al menos una tarea para ellas, con el oráculo y el volumen en el "Hecho cuando".

## Pasos
1. Prepara las tareas:
   ```powershell
   powershell -NoProfile -ExecutionPolicy Bypass -File .adeva/scripts/powershell/check-prerequisites.ps1 -Require "plan" -Template "tasks" -Json
   ```
   ```bash
   bash .adeva/scripts/bash/check-prerequisites.sh --require "plan" --template "tasks" --json
   ```
   Usa la variante de tu sistema operativo: PowerShell en Windows, bash en macOS o Linux.
   Usa `TEMPLATE_FILE`.
2. Lee `spec.md` y `plan.md` (estrategia de pruebas y trazabilidad).
3. Genera `tasks.md`.
4. **Capacidad ADEVA `qa.test-data`** (según `.adeva/adeva-tools.md`): si el plan requiere datos de prueba y existe `contexts/SYSTEM_CONTEXT.md`, incluye una tarea fundacional para generarlos. Si el usuario lo pide ahora, invócala solo como propuesta en borrador; nunca ejecutes inserciones ni limpiezas sin aprobación explícita (modo de aprobación manual).
5. Incluye en Pulido las tareas de pruebas funcionales ADEVA previstas en el plan.
6. **Cruce de cobertura:** lista cada valor de los SC, de los casos límite y de los casos de prueba, y la tarea que lo prueba. Agrega tareas para los faltantes antes de reportar y muestra el cruce en el reporte.
7. Reporta: total de tareas, tareas por historia, oportunidades de paralelismo, MVP sugerido (US1) y siguiente paso: `adeva-analyze` (recomendado) o `adeva-implement`.
