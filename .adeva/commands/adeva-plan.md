---
description: "ADEVA SDD fase 4: plan técnico (el CÓMO, sin código) con Constitution Check gate y trazabilidad."
argument-hint: "[restricciones o preferencias técnicas]"
---

# adeva-plan

Entrada del usuario: el texto que el usuario escribió junto al comando

## Reglas
- Sin código fuente. Se permiten nombres de componentes, rutas de archivos, tablas y contratos.
- Cada decisión técnica lleva justificación y **alternativa descartada**.
- **GATE:** el Constitution Check debe pasar antes del diseño y se revisa de nuevo al final. Si un principio no se cumple y no está justificado en *Complexity Tracking*, **detente con ERROR** y explica qué falta.
- No inventes requisitos: todo componente se traza a uno o más RF.

## Pasos
1. Prepara el plan:
   ```powershell
   powershell -NoProfile -ExecutionPolicy Bypass -File .adeva/scripts/powershell/check-prerequisites.ps1 -Require "spec" -Template "plan" -Json
   ```
   ```bash
   bash .adeva/scripts/bash/check-prerequisites.sh --require "spec" --template "plan" --json
   ```
   Usa la variante de tu sistema operativo: PowerShell en Windows, bash en macOS o Linux.
   Usa `TEMPLATE_FILE`.
2. Verifica que la spec esté **Aprobada** y que `qa-review.md` no tenga hallazgos sin resolver. Si no, detente y sugiere `adeva-qa`.
3. Lee la spec, la constitución y `contexts/SYSTEM_CONTEXT.md` (si no existe, sugiere `adeva-constitution`). Explora el código existente para reutilizar componentes y respetar convenciones.
4. Llena el **Contexto técnico**. Lo desconocido se marca `NEEDS CLARIFICATION` y se resuelve en **Investigación** (decisión, razón, alternativas).
5. Ejecuta el **Constitution Check**.
6. Diseña: componentes afectados, modelo de datos, contratos, flujo principal, decisiones técnicas.
7. Define la **estrategia de pruebas**. Si la spec promete aritmética exacta, rangos amplios o abiertos, conversiones o reglas combinatorias, incluye **pruebas diferenciales o por propiedades** contra un oráculo independiente (una implementación de referencia simple o una propiedad que siempre deba cumplirse) y casos en los extremos del tipo de dato (valores muy grandes, muy pequeños, precisión máxima). Indica también qué capacidades ADEVA aplican (catálogo en `.adeva/adeva-capabilities.json`): `qa.api-testing`, `qa.functional-automation`, `qa.mobile-functional`, `qa.non-functional`, `qa.test-data`, `dev.test-generator` y la puerta de seguridad (`devsecops.secret-scanning`, `devsecops.sast-llm` si hay integración con LLM, `devsecops.security-gate`). Para cada una anota cómo se resolverá según la verificación de `.adeva/adeva-tools.md`: por MCP, en modo manual o "no incluida en el plan" (las de `manual_mode: none`: seguridad, E2E y móvil). Lo no incluido no bloquea, pero el plan debe dejarlo visible.
8. Vuelve a ejecutar el Constitution Check y completa la **Matriz de trazabilidad**: todos los RF deben aparecer.
9. Muestra un resumen y espera aprobación. Siguiente paso: `adeva-tasks`.
