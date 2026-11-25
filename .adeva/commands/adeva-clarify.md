---
description: "ADEVA SDD fase 2b: reduce la ambigüedad de la spec con hasta 5 preguntas, una a la vez."
argument-hint: "[foco opcional]"
---

# adeva-clarify

Entrada del usuario: el texto que el usuario escribió junto al comando

## Reglas
- Máximo 5 preguntas por sesión, **una a la vez**. Cada una con 2 a 5 opciones (tabla con tu recomendación primero) o respuesta corta de 5 palabras o menos.
- Pregunta solo lo que cambia el alcance, el modelo de datos, la experiencia o las pruebas. Nada de preferencias cosméticas.
- No agregues detalles de implementación a la spec.

## Pasos
1. Verifica los prerrequisitos:
   ```powershell
   powershell -NoProfile -ExecutionPolicy Bypass -File .adeva/scripts/powershell/check-prerequisites.ps1 -Require "spec" -Json
   ```
   ```bash
   bash .adeva/scripts/bash/check-prerequisites.sh --require "spec" --json
   ```
   Usa la variante de tu sistema operativo: PowerShell en Windows, bash en macOS o Linux.
2. Lee `spec.md` y clasifica la cobertura de estas categorías como Clara / Parcial / Ausente: alcance y fuera de alcance, actores y permisos, modelo de datos y ciclo de vida, flujos y estados, casos límite y errores, contrato observable (resultado, mensajes, orden de validación, precisión y redondeo, límites mínimo y máximo; ningún "sin tope" sin rango), requisitos no funcionales (rendimiento, seguridad, disponibilidad), integraciones externas, restricciones, terminología, criterios de finalización.
3. Prioriza los marcadores `[NEEDS CLARIFICATION]` y luego las categorías Ausente/Parcial de mayor impacto.
4. Después de cada respuesta:
   - Regístrala en `## Clarifications` → `### Sesión AAAA-MM-DD` como `- P: <pregunta> → R: <respuesta>`.
   - Integra la decisión en la sección correspondiente (RF, entidades, casos límite, SC) y elimina el marcador resuelto.
   - Guarda la spec.
5. Termina cuando no queden ambigüedades críticas, el usuario diga "listo" o se llegue a 5 preguntas.
6. Reporta: preguntas hechas, secciones modificadas, tabla de cobertura y siguiente paso (`adeva-qa`).
