# Corrida web · TC-BASE-01 · `poc-heal-main` (línea base)

- **Fecha:** 2026-11-30 · **Commit:** `4414cfb` · **Ejecutor:** Claude Code + Playwright MCP (sin scripts)
- **Plan:** `poc/web/TC-BASE-01.plan.md` · **Oráculo:** comportamiento observado en `main`

| # | Tipo | Resultado | Acción MCP | Elemento | Evidencia |
|---|---|---|---|---|---|
| 0 | PRECONDICIÓN | PASS | — | — | `GET localhost:3000/` → 200, conectado a `AdevaDemoDB` |
| 0b | PRECONDICIÓN | PASS | — | — | `npx serve frontend -l 8080` responde |
| 1 | ACCIÓN | PASS | `browser_navigate` | `http://localhost:8080/index.html` (redirige a `/`) | — |
| 2 | ESPERADO | PASS | `browser_snapshot` | heading «Formulario de Registro» | — |
| 3 | ACCIÓN | PASS | `browser_fill_form` | textbox «Nombre Completo *» | — |
| 4 | ACCIÓN | PASS | `browser_fill_form` | textbox «Email *» (`ana.poc+1796066250@example.com`) | — |
| 5 | ACCIÓN | PASS | `browser_fill_form` | textbox «Contraseña *» (aleatoria, no registrada) | — |
| 6 | ACCIÓN | PASS | `browser_fill_form` | combobox «País *» → Colombia | — |
| 7 | ACCIÓN | PASS | `browser_fill_form` | radio «Femenino» | — |
| 8 | ACCIÓN | PASS | `browser_fill_form` | checkbox «Acepto los términos y condiciones *» | — |
| 9 | ACCIÓN | PASS | `browser_click` | button «Enviar» | Backend: `POST /api/users 201` |
| 10 | ESPERADO | PASS | `browser_find` | — | «¡Formulario enviado con éxito! ✓» (coincide textualmente) |
| 11 | ESPERADO | PASS | `browser_click` (sin diálogo) | — | No apareció ningún diálogo |
| 12 | ESPERADO | PASS | `browser_find` | textbox «Nombre Completo *» | Solo placeholder, sin valor |

## Veredicto

**PASS**, sin desviaciones.

## Desviaciones curadas

Ninguna.

## Defectos

Ninguno.

## Notas

- `npx serve` redirige `/index.html` a `/` (cleanUrls); no afecta al plan.
- Consola: solo un 404 de `favicon.ico`, sin relación con el flujo.
