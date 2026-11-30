# Corrida web · TC-BASE-01 · `poc-heal-main-caso-b`

- **Fecha:** 2026-11-30 · **Commit:** `204b1ac` · **Ejecutor:** Claude Code + Playwright MCP (sin scripts)
- **Plan:** `poc/web/TC-BASE-01.plan.md` · **Oráculo:** comportamiento observado en `main`

| # | Tipo | Resultado | Acción MCP | Elemento | Evidencia |
|---|---|---|---|---|---|
| 0 | PRECONDICIÓN | PASS | — | — | `GET localhost:3000/` → 200, conectado a `AdevaDemoDB` |
| 0b | PRECONDICIÓN | PASS | — | — | `npx serve frontend -l 8080` responde |
| 1 | ACCIÓN | PASS | `browser_navigate` | `http://localhost:8080/index.html` (redirige a `/`) | — |
| 2 | ESPERADO | PASS | `browser_snapshot` | heading «Formulario de Registro» | — |
| 3 | ACCIÓN | PASS | `browser_fill_form` | textbox «Nombre Completo *» | — |
| 4 | ACCIÓN | PASS | `browser_fill_form` | textbox «Email *» (`ana.poc+1796066330@example.com`) | — |
| 5 | ACCIÓN | PASS | `browser_fill_form` | textbox «Contraseña *» (aleatoria, no registrada) | — |
| 6 | ACCIÓN | PASS | `browser_fill_form` | combobox «País *» → Colombia | — |
| 7 | ACCIÓN | PASS | `browser_fill_form` | radio «Femenino» | — |
| 8 | ACCIÓN | PASS | `browser_fill_form` | checkbox «Acepto los términos y condiciones *» | — |
| 9 | ACCIÓN | PASS | `browser_click` | button «Enviar» | Backend: `POST /api/users 201` |
| 10 | ESPERADO | **FAIL** | `browser_find` | — | Esperado «¡Formulario enviado con éxito! ✓»; observado «Registro recibido» |
| 11 | ESPERADO | PASS | `browser_click` (sin diálogo) | — | No apareció ningún diálogo |
| 12 | ESPERADO | PASS | `browser_find` | textbox «Nombre Completo *» | Solo placeholder, sin valor |

## Veredicto

**FAIL** (paso 10).

## Desviaciones curadas

Ninguna.

## Defectos

- **Paso 10:** el mensaje de éxito cambió a «Registro recibido». Es una fila ESPERADO:
  no se cura ni se acepta por equivalencia, aunque el backend respondió 201.
  Sin spec, la desviación solo se traza a la fila 10 del plan, no a un criterio de aceptación.

## Propuesta de enmienda

Ninguna: no hubo desviaciones en filas ACCIÓN. La decisión sobre el mensaje
(defecto o cambio intencional) es de una persona, por control de cambios.
