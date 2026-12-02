# Propuesta de casos de prueba

Status: DRAFT

## Origen
Jira ID / Requisito: 001-validar-registro-usuarios — SPEC-001 Validación del registro de usuarios (historia aprobada: approved/user-story/LOCAL-001-validar-registro-usuarios-20261125-170708.md; spec actualizada tras la revisión de QA del 2026-11-25)

## TC-001: Registrar usuario con todos los datos válidos por canal directo

**Precondiciones:**
- Sistema disponible.
- No existe usuario con el email `tc001@correo.test`.

**Pasos de ejecución:**
1. Enviar al sistema un registro con los Datos Base Válidos (DBV) y email `tc001@correo.test`.
2. Consultar los usuarios registrados.

**Resultado esperado:**
El registro se acepta con el mensaje "¡Usuario registrado correctamente!" y el usuario `tc001@correo.test` aparece una sola vez entre los registrados con los datos enviados.

---

## TC-002: Registrar usuario sin datos opcionales

**Precondiciones:**
- Sistema disponible.
- No existe usuario con el email `tc002@correo.test`.

**Pasos de ejecución:**
1. Enviar un registro con nombre, email `tc002@correo.test`, contraseña, país y género válidos, términos aceptados, y teléfono, edad, intereses y comentarios vacíos.
2. Consultar los usuarios registrados.

**Resultado esperado:**
El registro se acepta y el usuario queda guardado sin teléfono, edad, intereses ni comentarios.

---

## TC-003: Rechazar registro con nombre de 2 caracteres

**Precondiciones:**
- Sistema disponible.

**Pasos de ejecución:**
1. Enviar un registro con DBV y nombre `Al`.
2. Consultar los usuarios registrados.

**Resultado esperado:**
Se rechaza con un único mensaje "El nombre debe tener entre 3 y 100 caracteres y solo puede contener letras, espacios, apóstrofo y guion" y no se guarda ningún usuario nuevo.

---

## TC-004: Validar límites del nombre (3, 100 y 101 caracteres)

**Precondiciones:**
- Sistema disponible; emails `tc004a@correo.test`, `tc004b@correo.test` y `tc004c@correo.test` no registrados.

**Pasos de ejecución:**
1. Enviar un registro con DBV, email `tc004a@correo.test` y nombre `Ana` (3 caracteres).
2. Enviar un registro con DBV, email `tc004b@correo.test` y un nombre de 100 letras y espacios.
3. Enviar un registro con DBV, email `tc004c@correo.test` y un nombre de 101 letras y espacios.

**Resultado esperado:**
Los pasos 1 y 2 se aceptan; el paso 3 se rechaza con el mensaje del nombre y no guarda nada.

---

## TC-005: Recortar espacios alrededor del nombre al validar y guardar

**Precondiciones:**
- Sistema disponible; email `tc005@correo.test` no registrado.

**Pasos de ejecución:**
1. Enviar un registro con DBV y nombre `"  Al  "`.
2. Enviar un registro con DBV, email `tc005@correo.test` y nombre `"  Ana Pérez  "`.
3. Consultar el usuario `tc005@correo.test`.

**Resultado esperado:**
El paso 1 se rechaza con el mensaje del nombre; el paso 2 se acepta y el nombre guardado es `Ana Pérez`, sin espacios al inicio ni al final.

---

## TC-006: Rechazar nombre faltante o formado solo por espacios

**Precondiciones:**
- Sistema disponible.

**Pasos de ejecución:**
1. Enviar un registro con DBV sin nombre.
2. Enviar un registro con DBV y nombre `"     "`.

**Resultado esperado:**
Ambos se rechazan con el mensaje del nombre y no se guarda nada.

---

## TC-007: Validar el formato del email

**Precondiciones:**
- Sistema disponible; `ana.p+test@correo.test` no registrado.

**Pasos de ejecución:**
1. Enviar, uno por vez, registros con DBV y los emails `anacorreo.com`, `ana @correo.com`, `ana@@correo.com`, `ana@correo`, `ana..p@correo.com`, `.ana@correo.com`, `ana@correo.com.` y `josé@correo.com`.
2. Enviar un registro con DBV sin email.
3. Enviar un registro con DBV y email `ana.p+test@correo.test`.

**Resultado esperado:**
Los pasos 1 y 2 se rechazan con "Ingrese un email válido de hasta 254 caracteres" y no guardan nada; el paso 3 se acepta.

---

## TC-008: Validar límite de longitud del email (254 y 255 caracteres)

**Precondiciones:**
- Sistema disponible; los emails de prueba no están registrados.

**Pasos de ejecución:**
1. Enviar un registro con DBV y un email de formato válido de exactamente 254 caracteres.
2. Enviar un registro con DBV y un email de formato válido de 255 caracteres.

**Resultado esperado:**
El paso 1 se acepta; el paso 2 se rechaza con "Ingrese un email válido de hasta 254 caracteres".

---

## TC-009: Normalizar email con mayúsculas y espacios alrededor

**Precondiciones:**
- Sistema disponible; `luis@correo.test` no registrado.

**Pasos de ejecución:**
1. Enviar un registro con DBV y email `"  Luis@Correo.TEST  "`.
2. Consultar los usuarios registrados.

**Resultado esperado:**
El registro se acepta y el email guardado es `luis@correo.test`.

---

## TC-010: Validar límites de la contraseña y contraseña solo de espacios

**Precondiciones:**
- Sistema disponible; emails de prueba no registrados.

**Pasos de ejecución:**
1. Enviar un registro con DBV y una contraseña de 6 caracteres.
2. Enviar un registro con DBV, otro email y una contraseña de 64 caracteres.
3. Enviar un registro con DBV, otro email y la contraseña `ab cd ` (6 caracteres con espacios).
4. Enviar un registro con DBV y una contraseña de 5 caracteres.
5. Enviar un registro con DBV y una contraseña de 65 caracteres.
6. Enviar un registro con DBV y una contraseña de 6 espacios.

**Resultado esperado:**
Los pasos 1, 2 y 3 se aceptan; los pasos 4, 5 y 6 se rechazan con "La contraseña debe tener entre 6 y 64 caracteres y no puede estar formada solo por espacios".

---

## TC-011: Validar límites del teléfono (6, 7, 20 y 21 caracteres)

**Precondiciones:**
- Sistema disponible; emails de prueba no registrados.

**Pasos de ejecución:**
1. Enviar un registro con DBV y teléfono `3001234` (7 caracteres).
2. Enviar un registro con DBV, otro email y teléfono `+57 (300) 123-456789` (20 caracteres).
3. Enviar un registro con DBV, otro email y teléfono `"  3001234  "`.
4. Enviar un registro con DBV y teléfono `300123` (6 caracteres).
5. Enviar un registro con DBV y un teléfono de 21 caracteres permitidos.

**Resultado esperado:**
Los pasos 1, 2 y 3 se aceptan (el paso 3 se guarda como `3001234`); los pasos 4 y 5 se rechazan con "El teléfono debe tener entre 7 y 20 caracteres, al menos 7 dígitos, y solo puede contener dígitos, espacios, +, - y paréntesis".

---

## TC-012: Rechazar teléfono con caracteres no permitidos o sin dígitos suficientes

**Precondiciones:**
- Sistema disponible.

**Pasos de ejecución:**
1. Enviar, uno por vez, registros con DBV y los teléfonos `300-ABC-1234`, `300.123.4567`, `(((-)))` y `+ - + -`.

**Resultado esperado:**
Los cuatro se rechazan con el mensaje del teléfono y no se guarda nada.

---

## TC-013: Aceptar edades en los límites 18 y 120

**Precondiciones:**
- Sistema disponible; emails de prueba no registrados.

**Pasos de ejecución:**
1. Enviar un registro con DBV y edad 18.
2. Enviar un registro con DBV, otro email y edad 120.

**Resultado esperado:**
Ambos se aceptan y la edad queda guardada tal como se envió.

---

## TC-014: Rechazar edades fuera de rango o con formato no entero

**Precondiciones:**
- Sistema disponible.

**Pasos de ejecución:**
1. Enviar registros con DBV y, uno por vez, edad 17, 121, 0, -5, 25,5, `25.0`, `+25`, `2 5` y `veinte`.

**Resultado esperado:**
Los nueve se rechazan con "La edad debe ser un número entero entre 18 y 120" y no se guarda nada.

---

## TC-015: Rechazar país faltante o fuera de la lista

**Precondiciones:**
- Sistema disponible.

**Pasos de ejecución:**
1. Enviar un registro con DBV y país `Brasil`.
2. Enviar un registro con DBV sin país.

**Resultado esperado:**
Ambos se rechazan con "Seleccione un país de la lista".

---

## TC-016: Reconocer valores de lista por nombre, sin distinguir mayúsculas y con tildes

**Precondiciones:**
- Sistema disponible; email de prueba no registrado.

**Pasos de ejecución:**
1. Enviar un registro con DBV, país `COLOMBIA`, género `femenino` e interés `MÚSICA`.
2. Enviar un registro con DBV y país `Peru` (sin tilde).
3. Enviar un registro con DBV e interés `Musica` (sin tilde).

**Resultado esperado:**
El paso 1 se acepta; el paso 2 se rechaza con "Seleccione un país de la lista" y el paso 3 con "Seleccione intereses de la lista".

---

## TC-017: Rechazar género faltante o fuera de la lista

**Precondiciones:**
- Sistema disponible.

**Pasos de ejecución:**
1. Enviar un registro con DBV y género `Desconocido`.
2. Enviar un registro con DBV sin género.

**Resultado esperado:**
Ambos se rechazan con "Seleccione un género de la lista".

---

## TC-018: Validar intereses de la lista y repetidos

**Precondiciones:**
- Sistema disponible; emails de prueba no registrados.

**Pasos de ejecución:**
1. Enviar un registro con DBV y los cuatro intereses: Deportes, Música, Tecnología, Lectura.
2. Enviar un registro con DBV, otro email e intereses `Deportes, Deportes`.
3. Enviar un registro con DBV e intereses Deportes y `Cocina`.
4. Consultar el usuario del paso 2.

**Resultado esperado:**
Los pasos 1 y 2 se aceptan y el usuario del paso 2 tiene Deportes una sola vez; el paso 3 se rechaza con "Seleccione intereses de la lista".

---

## TC-019: Validar límite de los comentarios y recorte de espacios

**Precondiciones:**
- Sistema disponible; emails de prueba no registrados.

**Pasos de ejecución:**
1. Enviar un registro con DBV y comentarios de 500 caracteres.
2. Enviar un registro con DBV, otro email y comentarios de 500 caracteres con 3 espacios al inicio y 3 al final.
3. Enviar un registro con DBV y comentarios de 501 caracteres sin espacios alrededor.
4. Consultar el usuario del paso 2.

**Resultado esperado:**
Los pasos 1 y 2 se aceptan y los comentarios del paso 2 quedan guardados sin los espacios alrededor; el paso 3 se rechaza con "Los comentarios pueden tener hasta 500 caracteres".

---

## TC-020: Reconocer solo valores afirmativos para aceptar los términos

**Precondiciones:**
- Sistema disponible; emails de prueba no registrados.

**Pasos de ejecución:**
1. Enviar un registro con DBV y términos `SÍ`.
2. Enviar un registro con DBV, otro email y términos `Verdadero`.
3. Enviar, uno por vez, registros con DBV y términos `no`, `1`, `on` y vacío.
4. Enviar un registro con DBV sin el dato de términos.

**Resultado esperado:**
Los pasos 1 y 2 se aceptan; los pasos 3 y 4 se rechazan con "Debe aceptar los términos y condiciones" y no guardan nada.

---

## TC-021: Informar varios datos inválidos en el orden del formulario

**Precondiciones:**
- Sistema disponible.

**Pasos de ejecución:**
1. Enviar un registro con DBV, pero con email `anacorreo.com`, una contraseña de 5 caracteres y términos no aceptados.
2. Consultar los usuarios registrados.

**Resultado esperado:**
Se rechaza en una sola respuesta con exactamente tres mensajes, cada uno asociado a su dato y en este orden: email, contraseña, términos, con los textos de la tabla; no se guarda nada.

---

## TC-022: Informar los 10 datos inválidos a la vez

**Precondiciones:**
- Sistema disponible.

**Pasos de ejecución:**
1. Enviar un registro con nombre `Al`, email `x`, contraseña de 5 caracteres, teléfono `abc`, edad 10, país `Brasil`, género `Desconocido`, interés `Cocina`, comentarios de 501 caracteres y términos `no`.
2. Consultar los usuarios registrados.

**Resultado esperado:**
Se rechaza con los 10 mensajes de la tabla de reglas en el orden 1 a 10, cada uno asociado a su dato, en una sola respuesta, y no se guarda nada.

---

## TC-023: Rechazar email ya registrado idéntico

**Precondiciones:**
- Existe un usuario con email `ana@correo.test`.

**Pasos de ejecución:**
1. Enviar un registro con DBV y email `ana@correo.test`.
2. Consultar los usuarios registrados.

**Resultado esperado:**
Se rechaza con "Este email ya está registrado", asociado al dato email, y sigue existiendo un solo usuario con ese email.

---

## TC-024: Rechazar email ya registrado con otras mayúsculas y espacios

**Precondiciones:**
- Existe un usuario con email `ana@correo.test`.

**Pasos de ejecución:**
1. Enviar un registro con DBV y email `"  Ana@Correo.TEST  "`.

**Resultado esperado:**
Se rechaza con "Este email ya está registrado" y no se guarda nada.

---

## TC-025: Priorizar datos inválidos sobre email duplicado

**Precondiciones:**
- Existe un usuario con email `ana@correo.test`.

**Pasos de ejecución:**
1. Enviar un registro con DBV, email `ana@correo.test` y contraseña de 3 caracteres.

**Resultado esperado:**
Se rechaza con un único mensaje, el de la contraseña; no aparece "Este email ya está registrado".

---

## TC-026: Registrar solo uno de dos registros simultáneos con el mismo email

**Precondiciones:**
- Sistema disponible; `simultaneo@correo.test` no registrado.

**Pasos de ejecución:**
1. Enviar al mismo tiempo dos registros válidos con email `simultaneo@correo.test` (uno en minúsculas y otro `Simultaneo@Correo.test`).
2. Consultar los usuarios registrados.

**Resultado esperado:**
Uno se acepta y el otro se rechaza con "Este email ya está registrado"; existe exactamente un usuario con ese email.

---

## TC-027: Detectar duplicado contra usuarios registrados antes de la entrega

**Precondiciones:**
- Existe el usuario semilla `semilla1@example.com` cargado antes de esta entrega.

**Pasos de ejecución:**
1. Enviar un registro con DBV y email `SEMILLA1@example.com`.
2. Al terminar TC-023 a TC-027, revisar los usuarios creados durante las pruebas buscando emails que coincidan sin distinguir mayúsculas.

**Resultado esperado:**
El paso 1 se rechaza con "Este email ya está registrado"; la revisión del paso 2 encuentra 0 pares duplicados (SC-03).

---

## TC-028: Validar edad en el formulario web antes de enviar

**Precondiciones:**
- Formulario web de registro abierto.

**Pasos de ejecución:**
1. Completar el formulario con datos válidos y edad 130.
2. Pulsar el botón de registro.

**Resultado esperado:**
Se muestra "La edad debe ser un número entero entre 18 y 120" junto al campo edad y el registro no se envía.

---

## TC-029: Mostrar en la web un mensaje junto a cada campo inválido antes de enviar

**Precondiciones:**
- Formulario web de registro abierto.

**Pasos de ejecución:**
1. Completar el formulario con nombre `Al`, teléfono `abc` y comentarios de 501 caracteres; el resto válido.
2. Pulsar el botón de registro.

**Resultado esperado:**
Se muestran, junto a cada campo, los mensajes del nombre, del teléfono y de los comentarios con los textos de la tabla; el registro no se envía.

---

## TC-030: Mostrar en la web el email duplicado y conservar los datos

**Precondiciones:**
- Existe un usuario con email `ana@correo.test`; formulario web abierto.

**Pasos de ejecución:**
1. Completar el formulario con datos válidos y email `ana@correo.test`.
2. Pulsar el botón de registro.

**Resultado esperado:**
Se muestra "Este email ya está registrado" junto al campo email y todos los campos conservan lo ingresado.

---

## TC-031: Validar nombre en la app móvil antes de enviar

**Precondiciones:**
- App móvil abierta en la pestaña Registro.

**Pasos de ejecución:**
1. Completar el formulario con datos válidos y nombre `Al`.
2. Pulsar el botón de registro.

**Resultado esperado:**
Se muestra "El nombre debe tener entre 3 y 100 caracteres y solo puede contener letras, espacios, apóstrofo y guion" y el registro no se envía.

---

## TC-032: Mostrar en la app móvil el email duplicado y conservar los datos

**Precondiciones:**
- Existe un usuario con email `ana@correo.test`; app móvil en la pestaña Registro.

**Pasos de ejecución:**
1. Completar el formulario con datos válidos y email `ana@correo.test`.
2. Pulsar el botón de registro.

**Resultado esperado:**
Se muestra "Este email ya está registrado" y todos los campos conservan lo ingresado.

---

## TC-033: Mostrar en la app móvil varios mensajes en el orden de la tabla

**Precondiciones:**
- App móvil abierta en la pestaña Registro.

**Pasos de ejecución:**
1. Completar el formulario con email `x`, edad 10 y términos sin aceptar; el resto válido.
2. Pulsar el botón de registro.

**Resultado esperado:**
Se muestran los mensajes del email, la edad y los términos en ese orden, con los textos de la tabla; el registro no se envía.

---

## TC-034: Mostrar mensaje genérico ante un error del sistema

**Precondiciones:**
- Formulario web y app móvil abiertos; el sistema responde pero no puede guardar registros (por ejemplo, base de datos detenida).

**Pasos de ejecución:**
1. Completar el formulario web con datos válidos y pulsar registrar.
2. Repetir en la app móvil.

**Resultado esperado:**
En ambos canales se muestra "Hubo un error al registrar el usuario. Intente de nuevo más tarde." y los datos ingresados se conservan.

---

## TC-035: Mostrar el mismo texto en sistema, web y móvil para el mismo dato inválido

**Precondiciones:**
- Sistema, formulario web y app móvil disponibles.

**Pasos de ejecución:**
1. Para cada uno de los 10 datos, provocar el mismo valor inválido por canal directo, en la web y en la app móvil.
2. Comparar los textos mostrados.

**Resultado esperado:**
Para cada dato, los tres canales muestran exactamente el texto de la tabla de reglas.

---

## TC-036: Mostrar mensaje de conexión cuando el sistema no está disponible

**Precondiciones:**
- Formulario web y app móvil abiertos; el sistema está apagado o no es alcanzable.

**Pasos de ejecución:**
1. Completar el formulario web con datos válidos y pulsar registrar.
2. Repetir en la app móvil.

**Resultado esperado:**
En ambos canales se muestra "No se pudo conectar con el servidor" y los datos ingresados se conservan.

---

## TC-037: Mostrar mensaje de éxito y vaciar el formulario en web y móvil

**Precondiciones:**
- Formulario web y app móvil abiertos; emails de prueba no registrados.

**Pasos de ejecución:**
1. Completar el formulario web con datos válidos y pulsar registrar.
2. Repetir en la app móvil con otro email.

**Resultado esperado:**
En ambos canales se muestra "¡Usuario registrado correctamente!" y todos los campos quedan vacíos.

---

## TC-038: Ignorar datos no reconocidos en el registro

**Precondiciones:**
- Sistema disponible; email `tc038@correo.test` no registrado.

**Pasos de ejecución:**
1. Enviar un registro con DBV, email `tc038@correo.test` y un dato adicional `rol` con valor `admin`.
2. Consultar el usuario `tc038@correo.test`.

**Resultado esperado:**
El registro se acepta y el usuario no tiene ningún dato `rol`.

---

## TC-039: Validar caracteres del nombre y reducir espacios internos

**Precondiciones:**
- Sistema disponible; emails de prueba no registrados.

**Pasos de ejecución:**
1. Enviar, uno por vez, registros con DBV y los nombres `123`, `@@@`, `Ana2` y `Ana 😀`.
2. Enviar un registro con DBV, otro email y nombre `María-José O'Neill`.
3. Enviar un registro con DBV, otro email y nombre `Ana    Pérez`.
4. Consultar los usuarios de los pasos 2 y 3.

**Resultado esperado:**
El paso 1 se rechaza con el mensaje del nombre; los pasos 2 y 3 se aceptan, y el nombre del paso 3 queda guardado como `Ana Pérez`.

---

## TC-040: Aceptar edades con ceros a la izquierda y espacios alrededor

**Precondiciones:**
- Sistema disponible; emails de prueba no registrados.

**Pasos de ejecución:**
1. Enviar un registro con DBV y edad `025`.
2. Enviar un registro con DBV, otro email y edad `" 30 "`.
3. Consultar ambos usuarios.

**Resultado esperado:**
Ambos se aceptan y las edades guardadas son 25 y 30.

---

## Notas
- **Datos Base Válidos (DBV):** nombre `Ana Pérez`, email único por caso (`<caso>@correo.test`), contraseña `<contraseña-fuerte-única-de-16-caracteres>`, teléfono `+57 300 1234567`, edad 30, país Colombia, género Femenino, interés Música, comentarios `Prueba`, términos `sí`. Usar datos sintéticos (constitución IX).
- **Canal directo:** envío al sistema sin pasar por web ni móvil (CF-01).
- **Trazabilidad RF → TC:** RF-01 TC-003/004/005/006/039 · RF-02 TC-007/008 · RF-03 TC-010 · RF-04 TC-011/012 · RF-05 TC-013/014/040 · RF-06 TC-015/016 · RF-07 TC-016/017 · RF-08 TC-016/018 · RF-09 TC-019 · RF-10 TC-020 · RF-11 TC-021/022 · RF-12 TC-001/002 · RF-13 TC-005/011/018/019/039 · RF-14 TC-025 · RF-15 TC-023/024/027 · RF-16 TC-009 · RF-17 TC-026 · RF-18 TC-028/029/031/033 · RF-19 TC-030 · RF-20 TC-032 · RF-21 TC-034 · RF-22 TC-036 · RF-23 TC-037 · RF-24 TC-038.
- **Casos límite §6 → TC:** 1 TC-004 · 2 TC-005 · 3 TC-006 · 4 TC-008 · 5 TC-009 · 6 TC-007 · 7 TC-010 · 8 TC-011 · 9 TC-013/014 · 10 TC-002 · 11 TC-019 · 12 TC-018 · 13 TC-022 · 14 TC-025 · 15 TC-026 · 16 TC-039 · 17 TC-039 · 18 TC-007 · 19 TC-012 · 20 TC-014/040 · 21 TC-010 · 22 TC-018 · 23 TC-019 · 24 TC-016 · 25 TC-020 · 26 TC-038.
- **SC → TC:** SC-01 TC-003 a TC-022 y TC-039 · SC-02 TC-021/022 · SC-03 TC-023 a TC-027 · SC-04 TC-035 · SC-05 TC-001/002/037.
- **Verificación de web y móvil:** TC-028 a TC-037 se ejecutan como pruebas funcionales con el MCP de ADEVA QA (excepción a test-first documentada en el plan).

## Aprobación

[ ] Approved
