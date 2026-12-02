# Revisión de QA — [SPEC-001] Validación del registro de usuarios

**Rol:** QA Engineer
**Documento evaluado:** [spec.md](spec.md)
**Fecha:** 2026-11-25
**Casos de prueba ADEVA (borrador):** [.adeva/proposals/test-cases/001-validar-registro-usuarios.md](../../.adeva/proposals/test-cases/001-validar-registro-usuarios.md) (40 casos, TC-001 a TC-040 tras la resolución; mcp · ADEVA QA, cobertura `full`)

> Solo se detecta, no se resuelve. Las correcciones se hacen en `spec.md` después de esta revisión.

## Contrato observable
| Punto | Resuelto en | Estado |
| :--- | :--- | :---: |
| Resultado (forma y precisión) | RF-12, RF-23 (tras A-08) | ☑ |
| Errores y mensajes | Tabla §4, RF-11, RF-15, RF-21, RF-22 (tras A-07) | ☑ |
| Orden de validación o de reglas | RF-11 (orden de la tabla), RF-14 (duplicado después de las reglas) | ☑ |
| Precisión y redondeo | No aplica: no hay cálculos; los decimales en la edad se rechazan (RF-05) | ☑ |
| Límites mínimo y máximo de cada dato | Tabla §4 y §6 (tras A-03) | ☑ |
| Formatos, mayúsculas y tipos admitidos | Tabla §4 y nota de valores de lista (tras A-01, A-02, A-04, A-05, A-06) | ☑ |

## 1. Ambigüedades
- **A-01 (Formato del email, RF-02):** "`usuario@dominio.ext` sin espacios internos" no define si se aceptan más de una `@` (`ana@@correo.com`), un dominio sin punto (`ana@correo`), puntos consecutivos (`ana..p@correo.com`), un punto al final del dominio o caracteres como `+` y acentos (`ana+test@correo.com`, `josé@correo.com`). TC-007 solo usa ejemplos obviamente inválidos.
- **A-02 (Caracteres del nombre, RF-01):** solo se define la longitud. No se sabe si son válidos nombres con dígitos o solo símbolos (`123`, `@@@`), ni cómo se cuentan los caracteres acentuados o los emojis, ni si los espacios internos repetidos (`Ana    Pérez`) se conservan.
- **A-03 (Teléfono sin dígitos, RF-04):** la regla cuenta caracteres permitidos, así que `(((-)))` o `+ - + -` (7 caracteres sin ningún dígito) serían válidos. No se define un mínimo de dígitos ni si se recortan los espacios alrededor.
- **A-04 (Formatos de edad, RF-05):** no se define si valores como `25.0`, `025`, `+25` o `" 25 "` son "número entero", ni si se aceptan solo números o también texto numérico.
- **A-05 (Valores de lista por canal directo, RF-06 a RF-08):** la tabla usa nombres visibles (España, Masculino, Deportes) y la suposición dice "sin distinguir mayúsculas", pero no define qué valor debe enviar un canal que no sea web ni móvil para cada opción (¿el nombre visible, una abreviatura?). CF-01 exige probar por canal directo; TC-016 depende de esto.
- **A-06 (Aceptación de términos, RF-10):** no se define qué valores significan "aceptados" cuando llegan por canal directo (sí/no, verdadero/falso, 1/0) ni qué pasa con un valor no reconocido. TC-020 depende de esto.
- **A-07 (Sin conexión, RF-21):** no queda claro si "un motivo distinto a datos inválidos o email duplicado" incluye no poder conectarse con el sistema. Hoy ese caso muestra "No se pudo conectar con el servidor", y la suposición de §8 no dice si ese mensaje se mantiene o se reemplaza.
- **A-08 (Resultado del registro, RF-12):** "confirmar el registro" no define qué ve o recibe el usuario: un mensaje (¿cuál, igual en web y móvil?) o los datos del usuario creado (¿cuáles?). TC-001 no puede fijar el resultado esperado.

## 2. Contradicciones
- **C-01 (§5 Mensaje de validación vs US3 escenario 3 y RF-19):** la entidad dice que el mensaje de email duplicado pertenece "al registro completo", pero US3-3 y RF-19 piden mostrarlo "junto al campo email". Un mensaje del registro completo no tiene campo al que asociarse.

## 3. Casos límite ausentes
- **CL-01 (Concurrencia):** cubierta por RF-17 y TC-026. Sin hallazgo.
- **CL-02 (Datos límite: duplicados en intereses, RF-08):** no se define si el mismo interés repetido (`Deportes, Deportes`) es válido, se guarda una vez o se rechaza; con repeticiones podrían llegar más de cuatro intereses.
- **CL-03 (Datos límite: contraseña solo con espacios, RF-03 y §8):** según la suposición "se cuenta tal como se escribe, incluidos espacios", una contraseña de 6 espacios es válida. No está explícito si es aceptable.
- **CL-04 (Datos límite: espacios alrededor de los demás textos, RF-04 y RF-09):** solo el nombre y el email recortan espacios. No se define si el teléfono, los comentarios o la contraseña los recortan antes de contar (un comentario de 498 caracteres con 3 espacios al final: ¿500 o 501?).
- **CL-05 (Datos límite: datos no reconocidos):** no se define qué pasa si un registro trae datos que no están en la tabla (por ejemplo, un dato adicional "rol"): se ignoran o se rechaza el registro.
- **CL-06 (Relaciones huérfanas):** no aplica; el registro no depende de otras entidades.

## 4. Requisitos no comprobables
- **NC-01 (SC-03):** "Después de la entrega, el registro no crea ningún par de usuarios..." no define la ventana ni el método de medición (¿durante la validación, en un periodo de tiempo, con qué consulta?). No se puede declarar cumplido en `/adeva-validate`.
- **NC-02 (RF-19 y RF-20, rechazos por datos inválidos):** como RF-18 obliga a web y móvil a aplicar las mismas reglas antes de enviar, desde la interfaz solo se puede provocar un rechazo del sistema por email duplicado (TC-030, TC-032). Que la web muestre "cada mensaje junto a su campo" y que el móvil muestre "todos los mensajes en el orden de la tabla" cuando el sistema rechaza datos inválidos no se puede observar desde la interfaz. TC-029 y TC-033 solo prueban la validación previa.

## 5. Conflictos con la constitución
- **CC-01 (III. Test-First y Puertas de calidad vs US3, RF-18 a RF-21):** la constitución define tests y cobertura solo para el backend (`node:test` sobre `backend/src`). No define cómo hacer test-first en el formulario web ni en la app móvil, y las reglas comunes de ADEVA prohíben generar scripts locales de automatización E2E (las E2E web y móvil van solo por el MCP de ADEVA QA). Las tareas de US3 no tienen una forma de "ver fallar el test" acordada.

## Resolución
| Hallazgo | Decisión del usuario | Reflejado en spec |
| :--- | :--- | :---: |
| A-01 | Una `@`, parte anterior con letras sin acentos, dígitos y `. _ - +`, dominio con al menos un punto, sin puntos al inicio/final/seguidos (fila 2, RF-02) | ☑ |
| A-02 | Solo letras (con tildes y ñ), espacios, apóstrofo y guion; espacios internos repetidos se reducen a uno (fila 1, RF-01, RF-13) | ☑ |
| A-03 | Al menos 7 dígitos y recorte de espacios alrededor (fila 4, RF-04) | ☑ |
| A-04 | Solo dígitos tras recortar espacios; `25.0` y `+25` se rechazan; `025` es 25 (fila 5, RF-05) | ☑ |
| A-05 | Nombre visible de la tabla, sin distinguir mayúsculas, con tildes (nota bajo la tabla) | ☑ |
| A-06 | Solo "sí" o "verdadero"; cualquier otro valor o la ausencia es no aceptado (fila 10, RF-10) | ☑ |
| A-07 | Sin conexión se mantiene "No se pudo conectar con el servidor" (RF-21 acotado, RF-22 nuevo) | ☑ |
| A-08 | "¡Usuario registrado correctamente!" en web y móvil y formulario vacío (RF-12, RF-23 nuevo, US3-5) | ☑ |
| C-01 | El mensaje de duplicado pertenece al dato email (§5, RF-15) | ☑ |
| CL-02 | Intereses repetidos cuentan y se guardan una vez (RF-08, RF-13, §6-22) | ☑ |
| CL-03 | Contraseña solo de espacios se rechaza; mensaje actualizado (fila 3, RF-03, §6-21) | ☑ |
| CL-04 | Teléfono y comentarios se recortan antes de contar y al guardar; la contraseña no (RF-04, RF-09, RF-13) | ☑ |
| CL-05 | Datos no reconocidos se ignoran (RF-24 nuevo, §6-26) | ☑ |
| NC-01 | SC-03 se mide en la validación con TC-023 a TC-027 y revisión de duplicados | ☑ |
| NC-02 | RF-19/RF-20 se limitan al email duplicado; rechazos por reglas se prueban por canal directo; RF-18 cubre los mensajes previos | ☑ |
| CC-01 | Reglas con test-first en el sistema; web y móvil con casos funcionales de ADEVA QA, excepción a documentar en el plan (§8) | ☑ |

## Borrador de casos tras la resolución
Borrador realineado con `qa.test-case` (mcp · ADEVA QA): 35 → 40 casos.

| RF / SC nuevo o modificado | Caso agregado o ajustado |
| :--- | :--- |
| RF-01 (caracteres, espacios internos) | TC-003 a TC-006 (mensaje nuevo) · **TC-039** nuevo |
| RF-02 (formato de email) | TC-007 ampliado (8 formatos inválidos y uno válido con `+`) |
| RF-03 (solo espacios) | TC-010 ampliado (mensaje nuevo, contraseña con espacios y solo espacios) |
| RF-04 (dígitos y recorte) | TC-011 y TC-012 ampliados (mensaje nuevo, recorte, sin dígitos) |
| RF-05 (formatos de edad) | TC-014 ampliado (`25.0`, `+25`, `2 5`) · **TC-040** nuevo (`025`, `" 30 "`) |
| RF-06 a RF-08 (nombres de lista, repetidos) | TC-016 ampliado (sin tilde) · TC-018 ampliado (repetidos) |
| RF-09 (recorte) | TC-019 ampliado |
| RF-10 (valores afirmativos) | TC-020 ampliado (`SÍ`, `Verdadero`, `no`, `1`, `on`, vacío) |
| RF-11 / RF-15 (mensaje asociado al dato) | TC-021, TC-022, TC-023 ajustados |
| RF-12 (mensaje de éxito) | TC-001 ajustado |
| RF-13 (normalización) | TC-005, TC-011, TC-018, TC-019, TC-039 |
| RF-18 a RF-20 (alcance de mensajes) | TC-029 ajustado (validación previa); TC-030, TC-032 sin cambios |
| RF-22 (sin conexión) | **TC-036** nuevo |
| RF-23 (éxito en web y móvil) | **TC-037** nuevo |
| RF-24 (datos no reconocidos) | **TC-038** nuevo |
| SC-03 (medición) | TC-027 ampliado (revisión de duplicados) |
