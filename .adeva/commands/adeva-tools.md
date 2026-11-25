---
description: "ADEVA SDD fase 0: verifica qué MCP de Adeva (QA, DEV, DevSecOps) están instalados y disponibles, y con qué proveedor se resolverá cada capacidad."
argument-hint: "[suite opcional: qa | dev | devsecops]"
---

# adeva-tools

Entrada del usuario: el texto que el usuario escribió junto al comando

## Reglas
- **Solo lectura.** No modificas archivos del proyecto ni de configuración.
- No inventes estados: lo que no puedas comprobar queda **no verificado**.
- No invoques capacidades que generen artefactos para "probar" una suite. Si una suite figura como instalada, su permiso real se confirma en la primera invocación de una fase.

## Pasos
1. Lee `.adeva/adeva-tools.json` (configuración: `provider`, `suites` habilitadas) y `.adeva/adeva-capabilities.json` (catálogo: `suites`, `capabilities`). Si `adeva-capabilities.json` no existe, el kit está desactualizado: indica que se reinstale y usa el catálogo que traiga `adeva-tools.json`.
2. Aplica la **Verificación de herramientas ADEVA** de `.adeva/adeva-tools.md` a cada suite (o solo a la indicada en la entrada):
   - Si eres ADEVA CLI, usa el estado *Adeva MCP status* de tus instrucciones de sistema, que incluye el plan de la cuenta.
   - En cualquier otro agente, revisa tus herramientas: servidor con alguno de los `server_hints` y su `marker_tool`.
3. Muestra una tabla por suite: suite, estado (`disponible`, `no instalada`, `sin permiso`, `con error`, `deshabilitada`, `no verificada`), servidor o prefijo detectado y número de herramientas de Adeva encontradas.
4. Muestra una segunda tabla por capacidad del catálogo: capacidad, fases que la usan (`used_by`) y cómo se resolverá hoy: `mcp` de qué suite, `manual` (si su `manual_mode` es `equivalent`) o "no incluida en el plan" (si es `none`: no se ejecuta y no bloquea). Para las que van a manual, indica qué se pierde (por ejemplo, la publicación automática o la plantilla del servidor).
5. Si `provider` no es `auto`, indícalo: manda sobre la verificación.
6. Si alguna suite no está disponible, muestra para esas suites la tabla *Qué agrega cada suite* de `.adeva/adeva-tools.md` (sin el MCP frente a con el MCP), indica que los MCP de Adeva vienen con los planes de pago y cómo obtenerlos, y aclara que ADEVA SDD funciona completo sin ellos: nada queda bloqueado.
7. Sugiere el siguiente paso: `adeva-constitution` si el proyecto aún no tiene constitución, o la fase en curso según `specs/README.md`.
