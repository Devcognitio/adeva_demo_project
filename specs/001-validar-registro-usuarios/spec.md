# [SPEC-001] Validación del registro de usuarios

| Campo | Valor |
| :--- | :--- |
| **Work item** | N/A |
| **Status** | approved |
| **Author** | gboteros-beep |
| **Created** | 2026-11-25 |
| **Approved** | 2026-11-25 |
| **ADEVA story** | [.adeva/approved/user-story/LOCAL-001-validar-registro-usuarios-20261125-182459.md](../../.adeva/approved/user-story/LOCAL-001-validar-registro-usuarios-20261125-182459.md) (reemplaza a la versión 20261125-170708, previa a la revisión de QA) |

> Solo el QUÉ y el POR QUÉ. No se mencionan frameworks, endpoints, tablas ni código.
> Máximo 3 marcadores `[NEEDS CLARIFICATION: pregunta]`; el resto se resuelve con suposiciones documentadas.

## 1. Contexto y problema de negocio
Hoy solo el formulario web revisa los datos del registro, y solo algunos (nombre, email, contraseña, país, género y términos). La app móvil solo revisa que los campos obligatorios no estén vacíos, y el sistema guarda lo que le llegue: un registro hecho por otro canal puede quedar con nombre vacío, edad negativa, un país inexistente o sin aceptar los términos. Además, cuando el email ya está registrado, o cuando cualquier dato es rechazado, el usuario solo ve "Hubo un error al registrar el usuario" y no sabe qué corregir.

Se necesita que el sistema aplique las reglas del registro sin importar el canal, que rechace los datos inválidos explicando todos los problemas a la vez, que impida emails duplicados aunque cambien las mayúsculas, y que web y móvil muestren esos mensajes de la misma forma.

## 2. Actores
- **Usuario final:** se registra desde el formulario web o la app móvil y necesita saber qué corregir cuando su registro es rechazado.
- **Cliente del sistema:** cualquier canal (web, móvil u otro) que envía registros; el sistema debe aplicarle las mismas reglas.

## 3. Historias de usuario (priorizadas)

### US1 — Rechazar registros con datos inválidos (Prioridad: P1)
Como usuario final, quiero que el sistema rechace mi registro cuando algún dato no cumple las reglas y me diga todos los problemas a la vez, para corregirlos en un solo intento y no quedar registrado con datos incorrectos.

**Escenarios de aceptación:**
1. **Dado** un registro con todos los datos válidos y un email nuevo, **cuando** se envía, **entonces** el usuario queda registrado y recibe el mensaje "¡Usuario registrado correctamente!".
2. **Dado** un registro con nombre de 2 caracteres, **cuando** se envía, **entonces** se rechaza, no se guarda nada y se informa "El nombre debe tener entre 3 y 100 caracteres y solo puede contener letras, espacios, apóstrofo y guion".
3. **Dado** un registro con email sin formato válido, contraseña de 5 caracteres y términos sin aceptar, **cuando** se envía, **entonces** se rechaza y se informan los tres mensajes en este orden: email, contraseña, términos.
4. **Dado** un registro con edad 17, **cuando** se envía, **entonces** se rechaza con "La edad debe ser un número entero entre 18 y 120".
5. **Dado** un registro sin teléfono, edad, intereses ni comentarios, y con los datos obligatorios válidos, **cuando** se envía, **entonces** el usuario queda registrado.
6. **Dado** un registro con un país que no está en la lista, **cuando** se envía, **entonces** se rechaza con "Seleccione un país de la lista".

### US2 — Evitar emails duplicados (Prioridad: P2)
Como usuario final, quiero que se me avise con claridad cuando mi email ya está registrado, para saber que ya tengo una cuenta o que debo usar otro email.

**Escenarios de aceptación:**
1. **Dado** un usuario registrado con `ana@correo.com`, **cuando** se registra otro usuario con datos válidos y el email `ana@correo.com`, **entonces** se rechaza, no se guarda nada y se informa "Este email ya está registrado".
2. **Dado** un usuario registrado con `ana@correo.com`, **cuando** se registra otro con ` Ana@Correo.COM ` (mayúsculas y espacios al inicio y al final), **entonces** se rechaza con "Este email ya está registrado".
3. **Dado** un registro con email ya registrado y contraseña de 3 caracteres, **cuando** se envía, **entonces** se rechaza informando solo el mensaje de la contraseña (el duplicado se verifica cuando todos los datos son válidos).
4. **Dado** un registro válido con email ` Luis@Correo.com `, **cuando** se registra, **entonces** el email queda guardado como `luis@correo.com`.

### US3 — Ver los mensajes en web y móvil (Prioridad: P3)
Como usuario final, quiero ver en el formulario que uso (web o móvil) los mismos mensajes que da el sistema, para corregir mis datos sin adivinar.

**Escenarios de aceptación:**
1. **Dado** el formulario web con edad 130, **cuando** el usuario intenta registrarse, **entonces** el formulario muestra "La edad debe ser un número entero entre 18 y 120" junto al campo edad, sin enviar el registro.
2. **Dado** la app móvil con nombre de 2 caracteres, **cuando** el usuario intenta registrarse, **entonces** la app muestra el mensaje del nombre sin enviar el registro.
3. **Dado** un email ya registrado, **cuando** el usuario se registra con él desde la web, **entonces** el formulario muestra "Este email ya está registrado" junto al campo email y conserva los datos ingresados.
4. **Dado** un email ya registrado, **cuando** el usuario se registra con él desde la app móvil, **entonces** la app muestra "Este email ya está registrado" y conserva los datos ingresados.
5. **Dado** un registro válido, **cuando** el usuario se registra desde la web o la app móvil, **entonces** se muestra "¡Usuario registrado correctamente!" y el formulario queda vacío.

## 4. Requisitos funcionales (sintaxis EARS)

### Reglas por dato (US1)

| Orden | Dato | Obligatorio | Regla | Mensaje |
| :---: | :--- | :---: | :--- | :--- |
| 1 | Nombre completo | Sí | Entre 3 y 100 caracteres, contados sin los espacios al inicio y al final y con los espacios internos repetidos reducidos a uno; solo letras (incluidas las acentuadas y la ñ), espacios, apóstrofo (`'`) y guion (`-`) | El nombre debe tener entre 3 y 100 caracteres y solo puede contener letras, espacios, apóstrofo y guion |
| 2 | Email | Sí | Hasta 254 caracteres, sin espacios internos y con exactamente una `@`; antes de la `@`, al menos un carácter entre letras sin acentos, dígitos y `.` `_` `-` `+`; después, un dominio de letras sin acentos, dígitos y guiones con al menos un punto; en ninguna de las dos partes puede haber un punto al inicio, al final ni dos puntos seguidos | Ingrese un email válido de hasta 254 caracteres |
| 3 | Contraseña | Sí | Entre 6 y 64 caracteres, contados tal como se escriben; no puede estar formada solo por espacios | La contraseña debe tener entre 6 y 64 caracteres y no puede estar formada solo por espacios |
| 4 | Teléfono | No | Sin contar los espacios al inicio y al final: entre 7 y 20 caracteres, con al menos 7 dígitos y solo dígitos, espacios, `+`, `-` y paréntesis | El teléfono debe tener entre 7 y 20 caracteres, al menos 7 dígitos, y solo puede contener dígitos, espacios, +, - y paréntesis |
| 5 | Edad | No | Sin contar los espacios al inicio y al final, solo dígitos, con valor entre 18 y 120 (los ceros a la izquierda se aceptan: `025` es 25) | La edad debe ser un número entero entre 18 y 120 |
| 6 | País | Sí | Uno de: España, México, Argentina, Colombia, Chile, Perú, Otro | Seleccione un país de la lista |
| 7 | Género | Sí | Uno de: Masculino, Femenino, Otro | Seleccione un género de la lista |
| 8 | Intereses | No | Cero a cuatro intereses distintos de: Deportes, Música, Tecnología, Lectura | Seleccione intereses de la lista |
| 9 | Comentarios | No | Hasta 500 caracteres, sin contar los espacios al inicio y al final | Los comentarios pueden tener hasta 500 caracteres |
| 10 | Términos y condiciones | Sí | Aceptados con un valor afirmativo: "sí" o "verdadero" | Debe aceptar los términos y condiciones |

Los valores de país, género e intereses se reconocen por su nombre tal como aparece en la tabla (con sus tildes), sin distinguir mayúsculas, sin importar el canal que envíe el registro.

- **RF-01 (Unwanted behavior) [US1]:** Si el nombre completo falta o no cumple la regla de la fila 1, el sistema debe considerarlo inválido con el mensaje de la fila 1.
- **RF-02 (Unwanted behavior) [US1]:** Si el email falta o no cumple la regla de la fila 2, el sistema debe considerarlo inválido con el mensaje de la fila 2.
- **RF-03 (Unwanted behavior) [US1]:** Si la contraseña falta, tiene menos de 6 o más de 64 caracteres, o está formada solo por espacios, el sistema debe considerarla inválida con el mensaje de la fila 3.
- **RF-04 (Unwanted behavior) [US1]:** Si se informa un teléfono que, sin los espacios al inicio y al final, tiene menos de 7 o más de 20 caracteres, menos de 7 dígitos o caracteres distintos de dígitos, espacios, `+`, `-` y paréntesis, el sistema debe considerarlo inválido con el mensaje de la fila 4.
- **RF-05 (Unwanted behavior) [US1]:** Si se informa una edad que, sin los espacios al inicio y al final, no está formada solo por dígitos o cuyo valor está fuera de 18 a 120, el sistema debe considerarla inválida con el mensaje de la fila 5.
- **RF-06 (Unwanted behavior) [US1]:** Si el país falta o no es uno de la lista de la fila 6, el sistema debe considerarlo inválido con el mensaje de la fila 6.
- **RF-07 (Unwanted behavior) [US1]:** Si el género falta o no es uno de la lista de la fila 7, el sistema debe considerarlo inválido con el mensaje de la fila 7.
- **RF-08 (Unwanted behavior) [US1]:** Si se informa algún interés que no está en la lista de la fila 8, el sistema debe considerar inválidos los intereses con el mensaje de la fila 8. Un interés repetido cuenta una sola vez y no es error.
- **RF-09 (Unwanted behavior) [US1]:** Si los comentarios, sin los espacios al inicio y al final, superan 500 caracteres, el sistema debe considerarlos inválidos con el mensaje de la fila 9.
- **RF-10 (Unwanted behavior) [US1]:** Si los términos y condiciones no llegan con un valor afirmativo ("sí" o "verdadero", sin distinguir mayúsculas), el sistema debe considerarlos no aceptados con el mensaje de la fila 10. Cualquier otro valor, o su ausencia, cuenta como no aceptado.
- **RF-11 (Unwanted behavior) [US1]:** Si uno o más datos son inválidos según RF-01 a RF-10, el sistema debe rechazar el registro sin guardar nada e informar en una sola respuesta un mensaje por cada dato inválido, asociado a su dato y en el orden de la tabla (columna *Orden*).
- **RF-12 (Event-driven) [US1]:** Cuando todos los datos son válidos y el email no está registrado, el sistema debe guardar el usuario y responder con el mensaje "¡Usuario registrado correctamente!".
- **RF-13 (Ubiquitous) [US1]:** El sistema debe guardar el nombre sin espacios al inicio y al final y con los espacios internos repetidos reducidos a uno; el teléfono y los comentarios sin espacios al inicio y al final; y cada interés una sola vez. La contraseña se guarda tal como se escribió.
- **RF-14 (State-driven) [US2]:** Mientras haya algún dato inválido, el sistema no debe verificar si el email ya está registrado; esa verificación se hace solo cuando todos los datos son válidos.
- **RF-15 (Unwanted behavior) [US2]:** Si el email ya está registrado, comparado sin distinguir mayúsculas y sin los espacios al inicio y al final, el sistema debe rechazar el registro sin guardar nada con el mensaje "Este email ya está registrado", asociado al dato email.
- **RF-16 (Ubiquitous) [US2]:** El sistema debe guardar el email en minúsculas y sin espacios al inicio ni al final.
- **RF-17 (Unwanted behavior) [US2]:** Si llegan al mismo tiempo dos registros válidos con el mismo email (según RF-15), el sistema debe guardar solo uno y rechazar el otro con el mensaje de RF-15.
- **RF-18 (Ubiquitous) [US3]:** El formulario web y la app móvil deben aplicar, antes de enviar el registro, las reglas RF-01 a RF-10 con los mismos mensajes de la tabla; si hay datos inválidos no deben enviar el registro, y deben mostrar los mensajes: la web, cada uno junto a su campo; la app móvil, todos en el orden de la tabla.
- **RF-19 (Event-driven) [US3]:** Cuando el sistema rechaza un registro hecho desde el formulario web porque el email ya está registrado, el formulario debe mostrar "Este email ya está registrado" junto al campo email y conservar los datos ingresados.
- **RF-20 (Event-driven) [US3]:** Cuando el sistema rechaza un registro hecho desde la app móvil porque el email ya está registrado, la app debe mostrar "Este email ya está registrado" y conservar los datos ingresados.
- **RF-21 (Unwanted behavior) [US3]:** Si el sistema responde con un error que no es de datos inválidos ni de email duplicado, el formulario web y la app móvil deben mostrar "Hubo un error al registrar el usuario. Intente de nuevo más tarde." y conservar los datos ingresados.
- **RF-22 (Unwanted behavior) [US3]:** Si el formulario web o la app móvil no logran comunicarse con el sistema, deben mostrar "No se pudo conectar con el servidor" y conservar los datos ingresados.
- **RF-23 (Event-driven) [US3]:** Cuando el sistema confirma el registro, el formulario web y la app móvil deben mostrar "¡Usuario registrado correctamente!" y dejar el formulario vacío.
- **RF-24 (Ubiquitous) [US1]:** El sistema debe ignorar, sin guardarlos y sin rechazar el registro por ellos, los datos que lleguen en el registro y no estén en la tabla de la sección 4.

## 5. Entidades clave
- **Usuario:** persona registrada. Atributos de negocio: nombre completo, email (único sin distinguir mayúsculas), contraseña, teléfono, edad, país, género, intereses, comentarios, aceptación de términos y fecha de registro.
- **Solicitud de registro:** datos que envía un canal para crear un usuario. Resulta en un usuario registrado o en un rechazo.
- **Mensaje de validación:** texto que explica por qué un dato fue rechazado. Siempre pertenece a un dato concreto (el de email duplicado pertenece al dato email) y tiene una posición fija en el orden del formulario.

## 6. Casos límite (perspectiva de negocio)
1. Nombre de exactamente 3 y de exactamente 100 caracteres: válidos. De 2 y de 101: inválidos.
2. Nombre `"  Al  "` (2 caracteres con espacios alrededor): inválido, porque los espacios al inicio y al final no cuentan.
3. Nombre formado solo por espacios: inválido (equivale a faltante).
4. Email de exactamente 254 caracteres con formato válido: válido. De 255: inválido.
5. Email con espacios al inicio o al final pero sin espacios internos: válido; se guarda sin esos espacios y en minúsculas.
6. Email con un espacio interno (`ana @correo.com`): inválido.
7. Contraseña de exactamente 6 y de exactamente 64 caracteres: válidas. De 5 y de 65: inválidas.
8. Teléfono de exactamente 7 y de exactamente 20 caracteres permitidos, con al menos 7 dígitos: válidos. De 6, de 21 o con letras: inválidos.
9. Edad 18 y 120: válidas. 17, 121, 0, negativa, decimal (25,5) o texto: inválidas.
10. Edad, teléfono, intereses y comentarios vacíos: se consideran no informados y el registro es válido si el resto lo es.
11. Comentarios de exactamente 500 caracteres: válidos. De 501: inválidos.
12. Los cuatro intereses seleccionados: válido. Un interés que no está en la lista: inválido.
13. Los 10 datos inválidos a la vez: se informan los mensajes de los 10 datos en el orden de la tabla.
14. Email duplicado y otro dato inválido a la vez: solo se informa el dato inválido (RF-14).
15. Dos registros simultáneos con el mismo email: solo uno queda registrado (RF-17).
16. Nombre con dígitos o símbolos (`123`, `@@@`, `Ana2`) o con emojis: inválido. Nombres con tilde, ñ, apóstrofo o guion (`María-José O'Neill`): válidos.
17. Nombre `Ana    Pérez` (espacios internos repetidos): válido; se guarda como `Ana Pérez`.
18. Emails `ana@@correo.com`, `ana@correo`, `ana..p@correo.com`, `.ana@correo.com`, `ana@correo.com.` y `josé@correo.com`: inválidos. `ana.p+test@correo.com`: válido.
19. Teléfono `(((-)))` o `+ - + -` (7 caracteres sin dígitos): inválido.
20. Edad `025`: válida (25). Edad `25.0`, `+25` o `2 5`: inválidas. Edad `" 30 "`: válida.
21. Contraseña de 6 espacios: inválida. Contraseña de 6 caracteres que incluye espacios (`ab cd ` ): válida.
22. Intereses `Deportes, Deportes`: válido; se guarda Deportes una sola vez.
23. Comentarios de 500 caracteres más espacios al inicio o al final: válidos; se guardan sin esos espacios.
24. Valores de lista con otras mayúsculas (`COLOMBIA`, `femenino`): válidos. Sin la tilde (`Peru`, `Musica`): inválidos.
25. Términos con valor "SÍ" o "Verdadero": aceptados. Con "1", "no", "on" o vacío: no aceptados.
26. Registro con un dato que no está en la tabla (por ejemplo, "rol"): se registra ignorando ese dato.

## 7. Criterios de éxito (medibles y agnósticos de tecnología)
- **SC-01:** El 100 % de los casos de prueba con algún dato fuera de las reglas de la tabla terminan rechazados y sin usuario guardado.
- **SC-02:** Ante un registro con N datos inválidos (1 ≤ N ≤ 10), el usuario recibe los N mensajes en un solo intento.
- **SC-03:** En la validación de la spec, después de ejecutar todos los casos de email duplicado (incluidos los simultáneos), hay 0 pares de usuarios creados durante esas pruebas cuyos emails coincidan sin distinguir mayúsculas, ni entre sí ni con usuarios anteriores.
- **SC-04:** Para el mismo dato inválido, el formulario web, la app móvil y el sistema muestran el mismo texto en el 100 % de los casos de prueba.
- **SC-05:** Un registro válido sigue completándose en el primer intento: el 100 % de los casos de prueba felices quedan registrados.

## 8. Suposiciones
- Los textos de los mensajes son los de la tabla de la sección 4; reemplazan a los actuales del formulario web, que no mencionan los máximos.
- No se verifica que el email exista ni que reciba correos; solo su formato (fila 2).
- La contraseña se cuenta tal como se escribe, incluidos espacios; no se exige combinación de letras y números.
- Los usuarios registrados antes de esta entrega no se revalidan ni se corrigen; pero sus emails cuentan para detectar duplicados (comparados sin distinguir mayúsculas).
- Al rechazar un registro, los formularios conservan todos los datos ingresados, incluida la contraseña, para que el usuario solo corrija lo señalado.
- El mensaje de registro exitoso es "¡Usuario registrado correctamente!" en web y móvil; reemplaza al actual de la web ("¡Formulario enviado con éxito! ✓").
- El orden de los mensajes es el orden de los campos en el formulario (columna *Orden* de la tabla).
- Revelar que un email ya está registrado es aceptable porque el sistema es un demo sin inicio de sesión.
- Las reglas se prueban con test-first en el sistema. El comportamiento de los formularios web y móvil se verifica con los casos de prueba funcionales de ADEVA QA; esa excepción a test-first se documenta en el plan.

## 9. Fuera de alcance
- Guardar las contraseñas de forma irreversible y dejar de mostrarlas al consultar o registrar usuarios (spec propia).
- Autenticación o inicio de sesión.
- Ocultar los detalles internos de los errores inesperados del sistema (spec propia); aquí solo se define el mensaje que muestran los formularios.
- Verificar que el email exista (correo de confirmación).
- Corregir o depurar usuarios ya registrados, incluidos posibles duplicados existentes que solo difieran en mayúsculas.
- Validaciones de los pagos simulados.

## 10. Criterios de finalización
- [ ] **CF-01:** Cada regla RF-01 a RF-10 rechaza sus valores inválidos y acepta sus valores límite válidos, comprobado por canal directo al sistema (sin pasar por web ni móvil).
- [ ] **CF-02:** Un registro con varios datos inválidos devuelve todos los mensajes en el orden de la tabla y no guarda nada.
- [ ] **CF-03:** Un email ya registrado, con cualquier combinación de mayúsculas y espacios alrededor, se rechaza con "Este email ya está registrado".
- [ ] **CF-04:** El formulario web y la app móvil aplican las reglas antes de enviar, muestran los mensajes de la tabla, el de email duplicado, el de error y el de conexión conservando los datos, y el de éxito dejando el formulario vacío.
- [ ] **CF-05:** Un registro válido sin datos opcionales queda guardado, con email en minúsculas, nombre normalizado y sin datos no reconocidos.

## Clarifications

### Sesión 2026-11-25 (revisión de QA)
- P: ¿Qué formato de email se acepta? (A-01) → R: Exactamente una `@`, parte anterior con letras sin acentos, dígitos y `. _ - +`, dominio con al menos un punto, sin puntos al inicio, al final ni seguidos, sin espacios.
- P: ¿Qué caracteres admite el nombre? (A-02) → R: Letras (con tildes y ñ), espacios, apóstrofo y guion; los espacios internos repetidos se reducen a uno.
- P: ¿El teléfono necesita dígitos? (A-03) → R: Al menos 7 dígitos, recortando los espacios alrededor.
- P: ¿Qué formatos de edad son enteros? (A-04) → R: Solo dígitos tras recortar espacios alrededor; `25.0` y `+25` se rechazan.
- P: ¿Qué valor envía un canal directo para país, género e intereses? (A-05) → R: El nombre visible de la tabla, sin distinguir mayúsculas.
- P: ¿Qué cuenta como términos aceptados? (A-06) → R: Solo "sí" o "verdadero"; cualquier otro valor o la ausencia es no aceptado.
- P: ¿RF-21 cubre la falta de conexión? (A-07) → R: No; sin conexión se mantiene "No se pudo conectar con el servidor" (RF-22).
- P: ¿Qué recibe el usuario al registrarse? (A-08) → R: "¡Usuario registrado correctamente!" en web y móvil, y el formulario queda vacío (RF-12, RF-23).
- P: ¿A qué pertenece el mensaje de email duplicado? (C-01) → R: Al dato email.
- P: ¿Intereses repetidos? (CL-02) → R: Cuentan y se guardan una sola vez; no es error.
- P: ¿Contraseña solo de espacios? (CL-03) → R: Se rechaza.
- P: ¿Se recortan espacios en teléfono y comentarios? (CL-04) → R: Sí, antes de contar y al guardar; la contraseña no.
- P: ¿Datos no reconocidos? (CL-05) → R: Se ignoran (RF-24).
- P: ¿Cómo se mide SC-03? (NC-01) → R: En la validación, con los casos de email duplicado y una revisión de duplicados sin distinguir mayúsculas.
- P: ¿Cómo se prueban RF-19/RF-20? (NC-02) → R: Se limitan al email duplicado; los rechazos por reglas se prueban por canal directo.
- P: ¿Cómo se cumple test-first en web y móvil? (CC-01) → R: Reglas con test-first en el sistema; web y móvil con los casos funcionales de ADEVA QA, como excepción documentada en el plan.
