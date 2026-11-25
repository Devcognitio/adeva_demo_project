# SYSTEM_CONTEXT.md
## Contexto del sistema

Este documento describe el **contexto funcional y las reglas de negocio** del sistema, para que desarrolladores, QA, analistas y agentes automatizados entiendan **cómo funciona el sistema y cuáles son sus reglas de negocio**.

Este archivo **debe ser completado y mantenido por el equipo del proyecto**.

---

# 1. Descripción del sistema

Nombre del sistema:  
Adeva Test App (`adeva-demo-project`)

Visión general:  
Aplicación de demostración para probar las herramientas ADEVA. Permite registrar usuarios mediante un formulario (web y móvil) y simular pagos con tarjeta. Los datos se guardan en SQL Server a través de una API REST. No procesa pagos reales: el pago es una simulación que siempre se registra como exitoso.

Tipo de aplicación:  
- Web (frontend estático HTML/CSS/JS)
- Móvil (React Native + Expo)
- API (REST con Node.js + Express)

---

# 2. Dominio de negocio

Dominio: demo / pruebas — registro de usuarios y pagos simulados (transacciones).

Descripción del dominio:

Sistema de referencia para ejercitar flujos típicos de una aplicación de consumo: alta de usuarios con datos de perfil (país, género, intereses, aceptación de términos) y registro de pagos con tarjeta. Su propósito es servir de objetivo para pruebas funcionales, no funcionales y de seguridad; no tiene usuarios reales ni dinero real.

---

# 3. Actores del sistema

### Actor 1
Nombre:  
Usuario final

Descripción:  
Persona que usa el formulario web o la app móvil para registrarse y para hacer un pago simulado.

Permisos principales:
- Registrarse completando el formulario de registro.
- Realizar un pago simulado ingresando monto y número de tarjeta.

---

### Actor 2
Nombre:  
Cliente de la API

Descripción:  
Cualquier cliente HTTP (frontend web, app móvil, `curl`, herramientas de prueba) que consume la API REST directamente. No hay autenticación: cualquier cliente con acceso a la red puede usar todos los endpoints.

Permisos principales:
- Listar todos los usuarios (`GET /api/users`).
- Crear usuarios (`POST /api/users`).
- Crear transacciones (`POST /api/transactions`).
- Consultar los endpoints disponibles (`GET /`).

---

### Actor 3
Nombre:  
Base de datos SQL Server

Descripción:  
Sistema de persistencia (`AdevaDemoDB`) que guarda usuarios y transacciones y aplica las restricciones de integridad (unicidad de email, campos obligatorios).

---

# 4. Funcionalidades principales

### Funcionalidad 1

Nombre:  
Registro de usuarios

Descripción:  
El usuario completa el formulario con nombre completo, email, contraseña, teléfono, edad, país, género, intereses, comentarios y aceptación de términos. El cliente valida los campos y envía `POST /api/users`; la API guarda el usuario y devuelve el registro creado (incluido su `Id` y `CreatedAt`).

Actores involucrados:
- Usuario final
- Cliente de la API
- Base de datos SQL Server

---

### Funcionalidad 2

Nombre:  
Listado de usuarios

Descripción:  
`GET /api/users` devuelve todos los usuarios registrados con todos sus campos.

Actores involucrados:
- Cliente de la API

---

### Funcionalidad 3

Nombre:  
Pago simulado

Descripción:  
El usuario ingresa un monto y un número de tarjeta (página web `transaction.html` o pestaña de transacción de la app móvil). El cliente envía `POST /api/transactions`; la API guarda el monto y los últimos 4 dígitos de la tarjeta con estado `Success` y devuelve la transacción creada.

Actores involucrados:
- Usuario final
- Cliente de la API
- Base de datos SQL Server

---

### Funcionalidad 4

Nombre:  
Descubrimiento de endpoints

Descripción:  
`GET /` devuelve un mensaje de bienvenida y la lista de endpoints de la API.

Actores involucrados:
- Cliente de la API

---

# 5. Reglas de negocio

### Regla 1
Descripción:  
El email de un usuario es único. Registrar un email existente falla (restricción `UNIQUE` en `Users.Email`).

---

### Regla 2
Descripción:  
Nombre completo, email, contraseña, país y género son obligatorios para registrar un usuario (columnas `NOT NULL`).

---

### Regla 3
Descripción:  
El formulario web valida antes de enviar: nombre de al menos 3 caracteres, email con formato válido, contraseña de al menos 6 caracteres y país seleccionado.

---

### Regla 4
Descripción:  
La API acepta los campos del usuario en camelCase o PascalCase (`fullName` o `FullName`, `email` o `Email`, etc.).

---

### Regla 5
Descripción:  
Los intereses se reciben como arreglo o como texto y se guardan como texto separado por comas.

---

### Regla 6
Descripción:  
La aceptación de términos solo se considera verdadera si se envía `true`, `"true"` o `1`; cualquier otro valor se guarda como falso.

---

### Regla 7
Descripción:  
En un pago solo se guardan los últimos 4 dígitos de la tarjeta; si no se envía tarjeta se guarda `0000`. Un monto no numérico se guarda como `0`.

---

### Regla 8
Descripción:  
Todo pago se registra con estado `Success`: no hay pasarela de pago ni rechazo de transacciones.

---

# 6. Estados del sistema

### Entidad

Nombre:  
Transacción (`Transactions`)

Estados posibles:

- `Success`

Transiciones:

La transacción se crea directamente en estado `Success` y no cambia de estado. No existen estados pendiente, rechazado ni cancelado.

---

### Entidad

Nombre:  
Usuario (`Users`)

Estados posibles:

- Registrado

Transiciones:

El usuario queda registrado al crearse. No hay activación, bloqueo ni eliminación.

---

# 7. Integraciones externas

### Integración 1

Nombre:  
SQL Server 2022

Tipo:  
- Proveedor (base de datos en contenedor Docker `mcr.microsoft.com/mssql/server:2022-latest`)

Descripción:  
Persistencia de usuarios y transacciones en la base `AdevaDemoDB`, accedida desde la API con el driver `mssql`. El esquema y los datos semilla se crean con `database/init.sql`.

---

### Integración 2

Nombre:  
Pasarela de pagos

Descripción:  
No existe. El pago es simulado; no hay servicios de terceros integrados.

---

# 8. Arquitectura del sistema

Componentes principales:

- Frontend web: páginas estáticas `index.html` (registro) y `transaction.html` (pago) con JavaScript vanilla.
- App móvil: React Native 0.86 + Expo SDK 57, un único `App.js` con pestañas Registro y Transacción.
- Backend: API REST en Node.js + Express 5 (`backend/src`: `index.js`, `routes.js`, `db.js`).
- Base de datos: SQL Server 2022 en Docker Compose.

Descripción:

El frontend web y la app móvil llaman por HTTP a la API REST (puerto `PORT`, por defecto 3000, con CORS abierto). La API usa un pool de conexiones `mssql` configurado por variables de entorno y ejecuta consultas parametrizadas contra SQL Server.

---

# 9. Flujo principal del sistema

Registro:

usuario abre el formulario de registro (web o móvil)  
↓  
completa sus datos y envía  
↓  
el cliente valida los campos  
↓  
`POST /api/users`  
↓  
la API normaliza los campos (camelCase/PascalCase, intereses, términos) e inserta en `Users`  
↓  
devuelve `201` con el usuario creado, o `500` con el mensaje de error (por ejemplo, email duplicado)

Pago simulado:

usuario abre la pantalla de pago (web o móvil)  
↓  
ingresa monto y número de tarjeta  
↓  
`POST /api/transactions`  
↓  
la API guarda monto, últimos 4 dígitos y estado `Success` en `Transactions`  
↓  
devuelve `201` con la transacción creada

---

# 10. Restricciones del sistema

- Los endpoints no tienen autenticación ni autorización.
- La configuración de la base de datos va por variables de entorno (`DB_USER`, `DB_PASSWORD`, `DB_HOST`, `DB_NAME`, `DB_PORT`, `DB_ENCRYPT`, `DB_TRUST_SERVER_CERTIFICATE`) y el puerto de la API por `PORT`.
- La API depende de que SQL Server esté disponible; sin base de datos los endpoints responden `500`.
- Ejecutar `init.sql` borra y recrea las tablas (se pierden los datos).
- Las transacciones no se asocian a un usuario (`UserId` existe pero la API no lo llena).

---

# 11. Consideraciones importantes

- Es un entorno de demostración: no debe usarse con datos personales reales ni tarjetas reales.
- Deuda de seguridad conocida: contraseñas guardadas en texto plano, credenciales de la base de datos en `docker-compose.yml`, CORS abierto y ausencia de autenticación.
- La API devuelve los mensajes de error internos de la base de datos al cliente.
- `backend/README.md` documenta endpoints (`/api/accounts`, `GET /api/transactions`) que no existen en el código.
