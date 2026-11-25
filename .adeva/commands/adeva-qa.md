---
description: "ADEVA SDD fase 3: revisión de QA de la spec. Solo detecta vacíos; no los resuelve."
argument-hint: "[NNN-spec opcional]"
---

# adeva-qa

Entrada del usuario: el texto que el usuario escribió junto al comando

## Reglas
- Actúas como QA Engineer. **Solo detectas**: no propones soluciones ni modificas `spec.md` durante la detección.
- Cada hallazgo cita el RF, SC o sección afectada.
- Hallazgos obligatorios: todo término sin límite ("sin tope", "ilimitado", "cualquier valor", "todos", "siempre") sin rango concreto o sin comportamiento al excederlo es un **NC**; todo punto de la lista del contrato observable de `adeva-specify` (resultado, errores, orden, precisión y redondeo, límites, formatos) que la spec no resuelva es una **A**.

## Pasos
1. Prepara la revisión (agrega la opción de feature si el usuario indicó una spec):
   ```powershell
   powershell -NoProfile -ExecutionPolicy Bypass -File .adeva/scripts/powershell/check-prerequisites.ps1 -Require "spec" -Template "qa-review" -Json
   ```
   ```bash
   bash .adeva/scripts/bash/check-prerequisites.sh --require "spec" --template "qa-review" --json
   ```
   Usa la variante de tu sistema operativo: PowerShell en Windows, bash en macOS o Linux.
   Usa `TEMPLATE_FILE`.
2. Lee `spec.md`, la constitución y, si existe, `contexts/SYSTEM_CONTEXT.md`.
3. **Capacidad ADEVA `qa.test-case` como detector de vacíos** (según `.adeva/adeva-tools.md`): si la historia de usuario de la spec está aprobada (campo **Historia ADEVA**), invócala con `work_item_id` = nombre de la carpeta de la spec (`NNN-nombre`), `requirement` = resumen de la spec, `user_story_file` = ruta de la historia aprobada y `coverage_type` = `full` para recibir la plantilla y las reglas del servidor. Con ellas redacta el borrador a partir de la historia y de la spec, con **al menos un caso por RF y por caso límite** (felices, límites, errores y entradas fuera de rango), y envíalo en `draft_test_case_markdown` con el mismo `work_item_id`, solo en borrador (no lo apruebes aquí). Persiste y verifica el borrador según el protocolo de `.adeva/adeva-tools.md`. Todo RF o SC que no pueda convertirse en un caso concreto es un hallazgo **NC** (no comprobable). Sin historia aprobada o sin la suite QA, escribe el mismo borrador en modo manual con el mismo criterio.
4. Llena `qa-review.md`: ambigüedades (A), contradicciones (C), casos límite ausentes (CL), requisitos no comprobables (NC) y conflictos con la constitución (CC). Completa también la tabla del contrato observable.
5. Opcional: si el usuario lo pide, genera además el checklist de requisitos ("tests unitarios" de la spec) con la opción de plantilla `checklist`.
6. Presenta la tabla de Resolución y pide al usuario una decisión por hallazgo. Con sus decisiones, actualiza `spec.md` y marca ☑ en "Reflejado en spec".
7. **Realinea el borrador de casos:** si las decisiones agregaron o modificaron RF, SC o casos límite, actualiza el borrador de casos de prueba con la capacidad `qa.test-case` (nueva llamada de borrador con el mismo `work_item_id`) o, sin proveedor, edítalo tú. Cada RF nuevo o modificado debe tener al menos un caso. Si la historia ADEVA quedó desactualizada, regenérala con `qa.user-story` (mismo `story_name`), con un nuevo ciclo de borrador y aprobación del usuario. Registra en `qa-review.md` qué casos se agregaron o cambiaron.
8. Cuando todos los hallazgos estén resueltos y el borrador de casos esté realineado, cambia el estado de la spec a **Aprobada**, actualiza `specs/README.md` y sugiere `adeva-plan`.
