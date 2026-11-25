---
description: "ADEVA SDD fase 1: crea o enmienda la constitución del proyecto y el contexto del sistema."
argument-hint: "[principios, stack o enmienda a aplicar]"
---

# adeva-constitution

Entrada del usuario: el texto que el usuario escribió junto al comando

## Reglas
- Solo puedes modificar `.adeva/memory/constitution.md` y `contexts/SYSTEM_CONTEXT.md`.
- Los principios I a VI (base ADEVA SDD) no se eliminan ni se debilitan; solo pueden endurecerse.
- Ningún `[PLACEHOLDER]` puede quedar sin resolver. Si falta un dato, pregunta (una pregunta a la vez, máximo 5).
- Máximo una línea de regla por principio del proyecto; deben ser verificables, no aspiracionales.

## Pasos
1. Lee `.adeva/memory/constitution.md`, el README del proyecto y los manifiestos (package.json, *.csproj, pyproject, pom.xml…) para inferir stack, arquitectura y convenciones.
2. **Capacidad ADEVA `qa.system-context`** (resuélvela según `.adeva/adeva-tools.md`): si no existe `contexts/SYSTEM_CONTEXT.md`, invócala con lo inferido (`project_name`, `technology_stack`, `business_domain`, `main_features`, `business_rules`, `external_integrations`, `system_restrictions`) y persiste el resultado según el protocolo de persistencia de `.adeva/adeva-tools.md`. Si ningún proveedor ADEVA está disponible, redacta tú `contexts/SYSTEM_CONTEXT.md` con esas mismas secciones.
3. Redacta los principios VII–IX, puertas de calidad, idioma, cobertura mínima (líneas y ramas), puntaje mínimo de code review y el criterio de salida de la validación (máximo de rondas de revisión; sugiere 3).
4. Calcula la nueva versión (MAJOR / MINOR / PATCH según la Gobernanza) y actualiza fechas ISO (`Ratificada` solo la primera vez; `Última enmienda` siempre).
5. Reescribe el comentario *Sync Impact Report* al inicio: versión anterior → nueva, principios cambiados, secciones agregadas o eliminadas, plantillas de `.adeva/templates/` y specs abiertas en `specs/` que requieren revisión.
6. Muestra el diff y espera aprobación antes de guardar.
7. Sugiere el mensaje de commit: `docs: constitución vX.Y.Z (<resumen>)`.
