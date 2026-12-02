# Propuesta de historia de usuario

Status: APPROVED

## Title
SPEC-001 — Validación del registro de usuarios

## Historia de usuario

Como usuario final que se registra desde el formulario web o la app móvil
Quiero que el sistema revise mis datos, me diga a la vez todo lo que debo corregir y me avise con claridad si mi email ya está registrado
Para registrarme en un solo intento y que nadie quede registrado con datos incorrectos o con un email repetido

## Criterios de aceptación

### Escenario 1 — Registro válido
Dado un registro con todos los datos válidos y un email que no está registrado
Cuando se envía
Entonces el usuario queda registrado con el email en minúsculas y el nombre sin espacios al inicio ni al final, y recibe la confirmación del registro

### Escenario 2 — Registro válido sin datos opcionales
Dado un registro sin teléfono, edad, intereses ni comentarios, con nombre, email, contraseña, país y género válidos y los términos aceptados
Cuando se envía
Entonces el usuario queda registrado

### Escenario 3 — Un dato inválido
Dado un registro con un nombre de 2 caracteres
Cuando se envía
Entonces se rechaza, no se guarda nada y se informa "El nombre debe tener entre 3 y 100 caracteres"

### Escenario 4 — Varios datos inválidos a la vez
Dado un registro con email sin formato válido, contraseña de 5 caracteres y términos sin aceptar
Cuando se envía
Entonces se rechaza sin guardar nada y se informan los tres mensajes en este orden: "Ingrese un email válido de hasta 254 caracteres", "La contraseña debe tener entre 6 y 64 caracteres", "Debe aceptar los términos y condiciones"

### Escenario 5 — Edad fuera de rango
Dado un registro con edad 17 (o 121, o decimal)
Cuando se envía
Entonces se rechaza con "La edad debe ser un número entero entre 18 y 120"

### Escenario 6 — Valor fuera de la lista
Dado un registro con un país que no está en la lista (España, México, Argentina, Colombia, Chile, Perú, Otro)
Cuando se envía
Entonces se rechaza con "Seleccione un país de la lista"

### Escenario 7 — Email duplicado
Dado un usuario registrado con ana@correo.com
Cuando otro usuario se registra con datos válidos y el email " Ana@Correo.COM "
Entonces se rechaza sin guardar nada con "Este email ya está registrado"

### Escenario 8 — Email duplicado con otro dato inválido
Dado un usuario registrado con ana@correo.com
Cuando otro usuario se registra con ese email y una contraseña de 3 caracteres
Entonces se rechaza informando solo "La contraseña debe tener entre 6 y 64 caracteres"

### Escenario 9 — Mensajes en el formulario web
Dado el formulario web con edad 130
Cuando el usuario intenta registrarse
Entonces el formulario muestra "La edad debe ser un número entero entre 18 y 120" junto al campo edad, sin enviar el registro

### Escenario 10 — Mensajes en la app móvil
Dado un email ya registrado
Cuando el usuario se registra con él desde la app móvil
Entonces la app muestra "Este email ya está registrado" y conserva los datos ingresados

## Notas
- Reglas por dato (orden de los mensajes): 1 nombre 3–100 caracteres · 2 email válido hasta 254 · 3 contraseña 6–64 · 4 teléfono opcional 7–20 (dígitos, espacios, +, -, paréntesis) · 5 edad opcional entera 18–120 · 6 país de la lista · 7 género de la lista (Masculino, Femenino, Otro) · 8 intereses opcionales de la lista (Deportes, Música, Tecnología, Lectura) · 9 comentarios hasta 500 · 10 términos aceptados.
- El duplicado de email se verifica solo cuando todos los datos son válidos, comparando sin mayúsculas y sin espacios alrededor; si llegan dos registros simultáneos con el mismo email, solo uno queda registrado.
- Web y móvil aplican las mismas reglas y mensajes antes de enviar; ante un rechazo conservan los datos ingresados. Ante un error inesperado muestran "Hubo un error al registrar el usuario. Intente de nuevo más tarde.".
- Fuera de alcance: cifrado de contraseñas, autenticación, revalidar usuarios existentes.
- Trazabilidad: specs/001-validar-registro-usuarios/spec.md (US1, US2, US3; RF-01 a RF-21).

## Aprobación

[x] Approved
