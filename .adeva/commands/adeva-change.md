---
description: "ADEVA SDD fase 8: control de cambios. Primero la spec y su diff; el código después de aprobar."
argument-hint: "<descripción del cambio solicitado>"
---

# adeva-change

Entrada del usuario: el texto que el usuario escribió junto al comando

## Reglas
- **No toques código** en esta fase.
- Orden obligatorio: diff de spec → aprobación → actualización en cascada de plan y tareas → regreso a `adeva-implement`.
- Las tareas ya completadas que queden invalidadas no se borran: se marcan `~~tachadas~~` con referencia al CAMBIO y se crean tareas nuevas.

## Pasos
1. Prepara el registro de cambios:
   ```powershell
   powershell -NoProfile -ExecutionPolicy Bypass -File .adeva/scripts/powershell/check-prerequisites.ps1 -Require "spec" -Template "changelog" -Json
   ```
   ```bash
   bash .adeva/scripts/bash/check-prerequisites.sh --require "spec" --template "changelog" --json
   ```
   Usa la variante de tu sistema operativo: PowerShell en Windows, bash en macOS o Linux.
   Usa `TEMPLATE_FILE`.
2. Si la entrada está vacía, pide la descripción del cambio, quién lo solicita y el motivo.
3. Agrega una entrada `CAMBIO-NNN` en `changelog.md` con estado **Propuesto** y el diff propuesto sobre `spec.md` (RF, SC, CF, casos límite).
4. Analiza el impacto en `plan.md`, `tasks.md` y artefactos ADEVA (historia de usuario y casos de prueba aprobados que deben regenerarse). Si ya hay código de la spec y la suite DEV está disponible, apóyate en la capacidad `dev.impact-analysis` (según `.adeva/adeva-tools.md`) con `pr_description` = el CAMBIO propuesto, `system_context_md` = `contexts/SYSTEM_CONTEXT.md` si existe y `report_id` = `NNN-nombre-CAMBIO-NNN`; cita su reporte en el impacto. Sin la suite, haz el mismo análisis rastreando las dependencias en el repositorio.
5. Muestra diff e impacto y **espera aprobación**.
6. Con aprobación: aplica el diff a `spec.md`, cambia el estado a **Aprobado**, actualiza `plan.md` (decisiones y trazabilidad) y `tasks.md`.
7. Si cambió el alcance funcional, regenera la historia con la capacidad ADEVA `qa.user-story` (flujo borrador → aprobación → publicación de `.adeva/adeva-tools.md`, con el mismo `story_name` de la spec) y marca los casos de prueba afectados para regenerarse en `adeva-validate`.
8. Sugiere `adeva-analyze` y luego `adeva-implement`.
