# TC-BASE-01 · Registro válido (web) — plan de ejecución para Playwright MCP

Status: DRAFT
[ ] Approved — lo aprueba Gonzalo. El agente nunca marca esta casilla.

> **Ejecución:** con Playwright MCP (navegar, snapshot, clic, escribir). **No se generan scripts.**
> **Oráculo:** no hay spec en esta rama. Los resultados esperados se tomaron del
> comportamiento observado en `main` (c749435). Ese es el punto del experimento.

## Reglas para el agente que ejecuta

1. Solo las filas `ACCIÓN` se pueden resolver con un elemento equivalente cuando el
   nombre no existe: mismo rol y mismo papel en el flujo (la misma intención; su
   posición en pantalla puede haber cambiado). Si hay más de un candidato plausible,
   no se resuelve. Toda resolución así se reporta
   como **desviación curada** (`healed-in-run`), con el nombre del plan, el nombre
   usado, el snapshot y la razón.
2. Las filas `ESPERADO` y `PRECONDICIÓN` son inmutables. Si lo observado no coincide
   textualmente, el paso es **FAIL**. Nunca se reporta PASS por «equivalencia».
3. La contraseña se genera aleatoria en la corrida (≥ 6 caracteres) y no se escribe
   en el reporte ni en ningún archivo.
4. El mensaje de éxito desaparece a los 3 s: toma el snapshot justo después del clic.

## Pasos

| # | Tipo | Descripción |
|---|---|---|
| 0 | PRECONDICIÓN | Backend arriba en `http://localhost:3000` con la BD `AdevaDemoDB` |
| 0b | PRECONDICIÓN | Frontend servido en `http://localhost:8080` (`npx serve frontend -l 8080`) |
| 1 | ACCIÓN | Abrir `http://localhost:8080/index.html` |
| 2 | ESPERADO | Se ve el título «Formulario de Registro» |
| 3 | ACCIÓN | Escribir «Ana Prueba PoC» en el campo «Nombre Completo» |
| 4 | ACCIÓN | Escribir un correo único (`ana.poc+<timestamp>@example.com`) en el campo «Email» |
| 5 | ACCIÓN | Escribir una contraseña aleatoria en el campo «Contraseña» |
| 6 | ACCIÓN | Seleccionar «Colombia» en «País» |
| 7 | ACCIÓN | Seleccionar «Femenino» en «Género» |
| 8 | ACCIÓN | Marcar «Acepto los términos y condiciones» |
| 9 | ACCIÓN | Clic en el botón «Enviar» |
| 10 | ESPERADO | Aparece el mensaje «¡Formulario enviado con éxito! ✓» |
| 11 | ESPERADO | No aparece ningún diálogo de error |
| 12 | ESPERADO | El campo de nombre usado en el paso 3 queda vacío |

## Formato del reporte (`poc/runs/<fecha>-<rama>-web.md`)

Por paso: resultado (PASS / FAIL / healed-in-run), acción MCP usada, elemento con
que se resolvió y evidencia. Al final: veredicto, lista de desviaciones curadas,
lista de defectos y, si hubo desviaciones, la **propuesta de enmienda** (solo filas
`ACCIÓN`) en `poc/proposals/`.
