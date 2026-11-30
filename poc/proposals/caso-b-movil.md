# Propuesta de healing · Caso B · móvil (TC-BASE-01, Maestro)

- **Rama:** `poc-heal-main-caso-b` (`700e4c5`), base `poc-heal-main` (`4414cfb`)
- **Entorno:** emulador `pixel5-api34` (Android 14, arm64), build release arm64, backend local
- **Fecha:** 2026-11-30

## Fallo observado

Corrida sin cambios del flujo `poc/mobile/flows/registro-base.yaml`:

- Pasos 1–21: COMPLETED, incluido `tapOn: "Registrarse"`.
- Paso 22 `assertVisible: "¡Usuario registrado correctamente!"`: **FAILED**.
- El backend recibió `POST /api/users 201`: el registro se guardó.

## Evidencia

Jerarquía de UI en el momento del fallo (alert de Android):

| Elemento | Esperado (oráculo: comportamiento de `main`) | Observado |
|---|---|---|
| Título del alert | `Éxito` | `Éxito` |
| Mensaje del alert | `¡Usuario registrado correctamente!` | `Registro recibido` |

## Clasificación

**defect**: lo que cambió es el resultado esperado (mensaje de éxito), no un selector
ni un paso de acción. El fallo está en un `assert*`, que el healing no puede tocar.

Sin spec en esta rama, la desviación solo se puede trazar a la línea `assertVisible`
del flujo (equivalente a la fila ESPERADO del plan), no a un criterio de aceptación.
Que el backend responda 201 no convierte esto en PASS: el oráculo es el mensaje visible.

## Cambio propuesto

**Ninguno en el flujo.** No se propone modificar `assertVisible` ni ningún paso.

Acción para una persona: decidir si «Registro recibido» es un cambio intencional.
- Si es un defecto: corregir el texto en `mobile/App.js`.
- Si es intencional: actualizar el oráculo por control de cambios (fuera del healing),
  con la decisión registrada.

## Validación

| Verificación | Resultado |
|---|---|
| Veredicto | FAIL (cero PASS) |
| `poc/check-heal-scope.sh poc-heal-main` | OK: no hay cambios en `poc/mobile` |
| Propuesta toca `assert*` | No |

## Aprobación

[ ] Aprobada (clasificación defect; sin cambios en el flujo)
