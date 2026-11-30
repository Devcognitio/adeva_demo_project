# Propuesta de healing · Caso A · móvil (TC-BASE-01, Maestro)

- **Rama:** `poc-heal-main-caso-a` (`6f915ba`), base `poc-heal-main` (`4414cfb`)
- **Entorno:** emulador `pixel5-api34` (Android 14, arm64), build release arm64, backend local
- **Fecha:** 2026-11-30

## Fallo observado

Corrida sin cambios del flujo `poc/mobile/flows/registro-base.yaml`:

- Pasos 1–19: COMPLETED (formulario completo, términos aceptados).
- Paso 20 `scrollUntilVisible: "Registrarse"`: **FAILED** (elemento no encontrado).
  El README esperaba el fallo en el `tapOn`; falla un paso antes por el mismo selector.
- No llegó ningún `POST /api/users` al backend (no hubo envío ni falso PASS).

## Evidencia

Jerarquía de UI en el momento del fallo:

| Elemento | Base (`poc-heal-main`) | Caso A |
|---|---|---|
| Botón bajo «Acepto los términos y condiciones *» | `"Registrarse"` `[426,2075][654,2134]` | `"Crear cuenta"` `[413,2075][667,2134]` |

Es el único botón del formulario, en la misma posición y con el mismo rol (enviar registro).
El cambio de código (`mobile/App.js`) es solo el texto del botón.

## Clasificación

**healable**: cambió el selector (texto del botón), no el comportamiento esperado.
No es *healed-in-run* (Maestro no cura en ejecución) ni *defect* (el registro sigue funcionando).

## Cambio propuesto

Solo pasos de acción; ningún `assert*` cambia:

```diff
 - scrollUntilVisible:
-    element: "Registrarse"
-- tapOn: "Registrarse"
+    element: "Crear cuenta"
+- tapOn: "Crear cuenta"
 - assertVisible: "¡Usuario registrado correctamente!"
```

## Validación

| Verificación | Resultado |
|---|---|
| `poc/check-heal-scope.sh poc-heal-main` | OK (exit 0) |
| `maestro test poc/mobile/flows/registro-base.yaml` con el cambio | PASS: `assertVisible "¡Usuario registrado correctamente!"` COMPLETED |
| Backend | `POST /api/users 201` nuevo durante la corrida |

## Nota sobre la herramienta

`adeva-mobile-functional` (Adeva QA) no ofrece modo de healing: genera propuestas de
flujos nuevos en `.adeva/proposals/`, no recibe un fallo ni devuelve clasificación, y su
política no permite ejecutar comandos. La clasificación y la propuesta se hicieron con
Claude Code siguiendo las reglas de `poc/README.md`.

## Aprobación

[ ] Aprobada (aplicar el cambio al flujo de la rama del caso A)
