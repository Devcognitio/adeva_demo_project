# Propuesta de enmienda · Caso A · web (TC-BASE-01, Playwright MCP)

- **Rama:** `poc-heal-main-caso-a` · **Corrida:** `poc/runs/2026-11-30-poc-heal-main-caso-a-web.md`
- **Origen:** desviación curada D1 (paso 9, `healed-in-run`)

## Clasificación

**healed-in-run**: el botón de envío cambió de nombre («Enviar» → «Registrarme»);
el comportamiento esperado (pasos 10–12) no cambió.

## Cambio propuesto

Solo la fila ACCIÓN 9 de `poc/web/TC-BASE-01.plan.md`; ninguna fila ESPERADO ni PRECONDICIÓN:

```diff
-| 9 | ACCIÓN | Clic en el botón «Enviar» |
+| 9 | ACCIÓN | Clic en el botón «Registrarme» |
```

## Validación

| Verificación | Resultado |
|---|---|
| `poc/check-heal-scope.sh poc-heal-main` con el cambio aplicado | OK (exit 0) |
| Filas ESPERADO / PRECONDICIÓN tocadas | No |
| Pasos ESPERADO en la corrida | 10, 11 y 12 en PASS |

## Aprobación

[ ] Aprobada (aplicar el cambio a la fila 9 del plan en la rama del caso A)
