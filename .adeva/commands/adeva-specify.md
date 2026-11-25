---
description: "ADEVA SDD fase 2: entrevista y redacta la spec (QUÉ y POR QUÉ, RF en EARS) y la historia de usuario ADEVA."
argument-hint: "<descripción de la funcionalidad> [work item]"
---

# adeva-specify

Entrada del usuario: el texto que el usuario escribió junto al comando

## Reglas
- Solo el QUÉ y el POR QUÉ. Prohibido mencionar frameworks, lenguajes, endpoints, tablas, APIs o estructura de código.
- Escribe para un público de negocio.
- RF en sintaxis EARS, numerados `RF-NN` y etiquetados con su historia `[USn]`.
- Historias priorizadas (P1 = MVP), cada una comprobable de forma independiente con escenarios Dado / Cuando / Entonces.
- Criterios de éxito `SC-NN` medibles y agnósticos de tecnología.
- **Sin promesas abiertas.** Términos como "sin tope", "ilimitado", "cualquier valor", "todos" o "siempre" no pueden quedar solos en un RF o SC: cada uno se acompaña de un rango concreto o del comportamiento definido al exceder el límite (por ejemplo, "hasta 1 000 000; por encima se rechaza con un mensaje"). Una promesa sin límite no se puede probar ni cumplir.
- Máximo 3 marcadores `[NEEDS CLARIFICATION: pregunta]`, solo para decisiones con impacto en alcance, seguridad o experiencia. Lo demás se resuelve con suposiciones razonables documentadas en la sección 8.

## Pasos
1. Si la entrada está vacía, detente y pide la descripción.
2. Genera un nombre corto de 2 a 4 palabras en kebab-case y crea la spec (una sola vez por funcionalidad):
   ```powershell
   powershell -NoProfile -ExecutionPolicy Bypass -File .adeva/scripts/powershell/new-feature.ps1 -Name "<nombre-corto>" -Title "<Título>" -WorkItem "<ID o N/A>" -Json
   ```
   ```bash
   bash .adeva/scripts/bash/new-feature.sh --name "<nombre-corto>" --title "<Título>" --work-item "<ID o N/A>" --json
   ```
   Usa la variante de tu sistema operativo: PowerShell en Windows, bash en macOS o Linux.
   Usa `SPEC_FILE` y `FEATURE_DIR` de la salida JSON.
3. Lee `.adeva/memory/constitution.md` y, si existe, `contexts/SYSTEM_CONTEXT.md`.
4. **Entrevista:** haz como máximo 6 preguntas, **una a la vez**, cada una con 2 a 4 opciones y tu recomendación. Detente cuando las respuestas sean suficientes. Antes de terminar, repasa esta **lista del contrato observable** (en lenguaje de negocio, sin tecnología) y prioriza en tus preguntas los puntos con mayor impacto que la descripción no resuelva:
   - **Resultado:** qué entrega la funcionalidad y con qué forma o precisión (por ejemplo, un monto con 2 decimales).
   - **Errores:** qué entradas se rechazan, cómo se avisa y qué dice el mensaje.
   - **Orden:** si hay varias entradas inválidas o varias reglas a la vez, cuál se aplica o se informa primero.
   - **Precisión y redondeo:** dónde se redondea (en cada paso o solo al final) y con qué regla.
   - **Límites:** mínimo y máximo de cada dato, y qué pasa fuera de ellos (ver la regla "Sin promesas abiertas").
   - **Mayúsculas, formatos y tipos admitidos** de cada entrada textual o numérica.
   Lo que no se pregunte queda como suposición explícita en la sección 8.
5. Llena `spec.md` respetando la estructura de la plantilla.
6. Autoevalúa: ¿hay detalles de implementación? ¿Cada RF es comprobable y sin ambigüedad? ¿Cada historia tiene escenarios? ¿Cada punto de la lista del contrato observable está cubierto por un RF, una suposición o el fuera de alcance? ¿Queda algún término sin límite? Corrige antes de mostrar.
7. **Capacidad ADEVA `qa.user-story`** (según `.adeva/adeva-tools.md`): invócala con `requirement` = resumen de la spec, `acceptance_criteria` = escenarios y RF, `story_name` = nombre de la carpeta de la spec (`NNN-nombre`; no le preguntes el nombre al usuario, solo infórmalo), y sigue el flujo borrador → aprobación → publicación y el protocolo de persistencia de `.adeva/adeva-tools.md`. Registra la ruta en el campo **Historia ADEVA** de la spec. Sin proveedor ADEVA: deja el campo en "pendiente".
8. Informa la ruta de la spec, los marcadores pendientes y el siguiente paso: `adeva-clarify` si hay marcadores, si no `adeva-qa`.
