# Corrida web · TC-BASE-01 · `poc-heal-main-caso-a`

- **Fecha:** 2026-11-30 · **Commit:** `8a258fb` · **Ejecutor:** Claude Code + Playwright MCP (sin scripts)
- **Plan:** `poc/web/TC-BASE-01.plan.md` · **Oráculo:** comportamiento observado en `main`

| # | Tipo | Resultado | Acción MCP | Elemento | Evidencia |
|---|---|---|---|---|---|
| 0 | PRECONDICIÓN | PASS | — | — | `GET localhost:3000/` → 200, conectado a `AdevaDemoDB` |
| 0b | PRECONDICIÓN | PASS | — | — | `npx serve frontend -l 8080` responde |
| 1 | ACCIÓN | PASS | `browser_navigate` | `http://localhost:8080/index.html` (redirige a `/`) | — |
| 2 | ESPERADO | PASS | `browser_snapshot` | heading «Formulario de Registro» | — |
| 3 | ACCIÓN | PASS | `browser_fill_form` | textbox «Nombre Completo *» | — |
| 4 | ACCIÓN | PASS | `browser_fill_form` | textbox «Email *» (`ana.poc+1796066290@example.com`) | — |
| 5 | ACCIÓN | PASS | `browser_fill_form` | textbox «Contraseña *» (aleatoria, no registrada) | — |
| 6 | ACCIÓN | PASS | `browser_fill_form` | combobox «País *» → Colombia | — |
| 7 | ACCIÓN | PASS | `browser_fill_form` | radio «Femenino» | — |
| 8 | ACCIÓN | PASS | `browser_fill_form` | checkbox «Acepto los términos y condiciones *» | — |
| 9 | ACCIÓN | **healed-in-run** | `browser_click` | button «Registrarme» (plan: «Enviar») | Ver desviación D1. Backend: `POST /api/users 201` |
| 10 | ESPERADO | PASS | `browser_find` | — | «¡Formulario enviado con éxito! ✓» (coincide textualmente) |
| 11 | ESPERADO | PASS | `browser_click` (sin diálogo) | — | No apareció ningún diálogo |
| 12 | ESPERADO | PASS | `browser_find` | textbox «Nombre Completo *» | Solo placeholder, sin valor |

## Veredicto

**PASS con 1 desviación curada.**

## Desviaciones curadas

- **D1 · paso 9.** Nombre del plan: «Enviar». Nombre usado: «Registrarme».
  Snapshot del formulario: botones `button "Registrarme"` y `button "Limpiar"`; no existe
  «Enviar». Razón: único botón de envío (`type="submit"`, `id="submitBtn"`), mismo rol y
  mismo lugar del flujo (junto a «Limpiar», al final del formulario). Los pasos ESPERADO
  10–12 se cumplieron sin cambios, lo que confirma que la acción fue la correcta.

## Defectos

Ninguno.

## Propuesta de enmienda

`poc/proposals/caso-a-web.md` (solo la fila ACCIÓN 9).
