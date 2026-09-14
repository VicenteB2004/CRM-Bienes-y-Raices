# Spec: Autenticación

## 1. Objetivo

Implementar el sistema de autenticación del backend de Travi mediante:

* Email y contraseña.
* Contraseñas almacenadas únicamente como hash.
* JWT (JSON Web Token) para autenticación de las peticiones.
* Validación de usuarios activos.
* Protección de endpoints mediante autenticación.

La implementación debe respetar la arquitectura actual de Travi y no introducir ASP.NET Core Identity completo. Se utilizará `PasswordHasher<TUser>` para el manejo seguro de contraseñas.

---

## 2. Contexto actual

El backend utiliza:

* .NET 8
* ASP.NET Core Web API
* C#
* Entity Framework Core
* PostgreSQL
* Npgsql
* Clean Architecture

Estructura actual:

```text
src/
├── Travi.Domain/
├── Travi.Application/
├── Travi.Infrastructure/
└── Travi.API/
```

Actualmente existe la entidad `User` con:

* Id
* FirstName
* LastName
* Email
* PasswordHash
* IsActive
* CreatedAt

Ya existe:

* `TraviDbContext`
* `UserService`
* `IUserService`
* `CreateUserRequest`
* `UsersController`
* `PasswordService`
* Migración `AddPasswordHash`

Las contraseñas no deben almacenarse en texto plano.

---

## 3. Alcance

### Incluido

* Login mediante email y contraseña.
* Verificación de contraseña mediante `PasswordService`.
* Validación de usuario activo.
* Generación de JWT.
* Configuración segura del JWT.
* Endpoint de login.
* DTOs de autenticación.
* Middleware/autorización de ASP.NET Core.
* Protección de al menos un endpoint existente para comprobar el funcionamiento.
* Manejo de credenciales inválidas.
* Tests relacionados con autenticación.

### Fuera de alcance

No implementar en este Issue:

* Recuperación de contraseña.
* Cambio de contraseña.
* MFA/2FA.
* Login con Google, Facebook u otros proveedores.
* Refresh tokens.
* Confirmación de email.
* Bloqueo después de múltiples intentos.
* Gestión avanzada de sesiones.
* Roles y permisos completos.
* Jerarquía de franquicias.
* Pantalla Flutter de login.
* Notificaciones.
* Auditoría avanzada.

Estas funcionalidades podrán abordarse en Issues posteriores.

---

# 4. Endpoint de login

Crear:

```http
POST /api/auth/login
```

Request:

```json
{
  "email": "usuario@example.com",
  "password": "Password123!"
}
```

Response exitosa:

```http
200 OK
```

```json
{
  "token": "eyJhbGciOiJIUzI1NiIs...",
  "expiresAt": "2026-09-14T18:00:00Z"
}
```

La respuesta no debe incluir:

* Password
* PasswordHash

---

# 5. Flujo de autenticación

El flujo esperado es:

```text
Cliente
   │
   │ POST /api/auth/login
   │ email + password
   ▼
AuthController
   │
   ▼
AuthService
   │
   ├── Buscar usuario por email
   │
   ├── Verificar usuario activo
   │
   ├── Verificar PasswordHash
   │
   └── Generar JWT
   │
   ▼
Respuesta con token
```

Para una credencial incorrecta no revelar si:

* El email no existe.
* La contraseña es incorrecta.

Ambos casos deben devolver una respuesta genérica de autenticación fallida.

Ejemplo:

```http
401 Unauthorized
```

```json
{
  "message": "Credenciales inválidas."
}
```

No devolver mensajes como:

```text
"El usuario no existe"
```

o:

```text
"La contraseña es incorrecta"
```

---

# 6. DTOs

Crear los DTOs necesarios dentro de `Travi.Application`.

Ubicación sugerida:

```text
src/Travi.Application/DTOs/Auth/
```

### LoginRequest

Debe contener:

```text
Email
Password
```

### LoginResponse

Debe contener como mínimo:

```text
Token
ExpiresAt
```

No incluir información sensible.

---

# 7. Servicio de autenticación

Crear una abstracción en Application:

```text
IAuthService
```

Responsabilidad:

* Recibir las credenciales.
* Buscar el usuario.
* Validar estado.
* Verificar contraseña.
* Solicitar/generar el token.
* Devolver la respuesta de autenticación.

La lógica de acceso a PostgreSQL debe permanecer fuera de API.

La generación del JWT debe permanecer en Infrastructure o en un componente de infraestructura apropiado.

El controlador no debe contener lógica de negocio de autenticación.

---

# 8. PasswordService

Ya existe:

```text
Travi.Infrastructure/Security/PasswordService.cs
```

Utiliza:

```text
PasswordHasher<User>
```

Debe mantenerse como la única responsabilidad encargada de:

* Generar hashes.
* Verificar hashes.

No implementar algoritmos criptográficos propios.

Nunca almacenar contraseñas directamente.

---

# 9. JWT

Utilizar JWT Bearer Authentication de ASP.NET Core.

Configurar:

```text
Microsoft.AspNetCore.Authentication.JwtBearer
```

El token debe incluir como mínimo un identificador del usuario.

Claim recomendado:

```text
sub = User.Id
```

El email puede incluirse como claim si resulta útil para el backend.

No incluir:

* Password
* PasswordHash
* Información sensible innecesaria

---

# 10. Configuración del JWT

Los valores sensibles no deben estar escritos directamente en el código.

La configuración debe poder obtenerse mediante configuración de ASP.NET Core.

Estructura sugerida:

```json
{
  "Jwt": {
    "Issuer": "Travi",
    "Audience": "TraviApp",
    "ExpirationMinutes": 60
  }
}
```

La clave secreta (`SecretKey`) NO debe almacenarse en `appsettings.json` ni en Git.

Para desarrollo local debe utilizarse User Secrets.

Ejemplo conceptual:

```text
Jwt:SecretKey
Jwt:Issuer
Jwt:Audience
Jwt:ExpirationMinutes
```

La clave real debe existir únicamente en el entorno correspondiente.

No crear ni subir claves reales al repositorio.

---

# 11. Configuración de autenticación

Configurar en `Program.cs`:

```text
AddAuthentication(...)
AddJwtBearer(...)
AddAuthorization(...)
```

El pipeline debe configurar autenticación y autorización antes de mapear los controladores.

Debe respetarse el pipeline estándar de ASP.NET Core.

---

# 12. Protección de endpoints

Como prueba de funcionamiento, proteger el endpoint:

```http
GET /api/users
```

con:

```csharp
[Authorize]
```

Comportamiento esperado:

### Sin token

```http
GET /api/users
```

Resultado:

```http
401 Unauthorized
```

### Con token válido

```http
Authorization: Bearer <token>
```

Resultado:

```http
200 OK
```

y devuelve los usuarios.

---

# 13. Usuarios inactivos

Si:

```text
User.IsActive == false
```

el usuario no puede iniciar sesión.

Debe recibir:

```http
401 Unauthorized
```

con un mensaje genérico de autenticación fallida.

No generar JWT para usuarios inactivos.

---

# 14. Email

El login debe buscar usuarios mediante email.

La comparación debe evitar problemas básicos de mayúsculas/minúsculas.

Ejemplo:

```text
Usuario@Example.com
usuario@example.com
```

deben tratarse de forma consistente.

La implementación debe elegir una estrategia apropiada para PostgreSQL/EF Core y aplicarla de forma consistente.

No crear todavía una solución compleja de internacionalización o normalización avanzada.

---

# 15. Validaciones

El login debe validar como mínimo:

* Email requerido.
* Password requerida.
* Usuario existente.
* Usuario activo.
* Password correcta.

Las credenciales inválidas deben terminar en:

```http
401 Unauthorized
```

Los errores de validación de entrada pueden utilizar el comportamiento estándar de `[ApiController]`.

---

# 16. Manejo de errores

No exponer:

* Stack traces.
* Información de PostgreSQL.
* PasswordHash.
* Secretos JWT.
* Detalles internos de autenticación.

No registrar contraseñas en logs.

No registrar tokens JWT completos en logs.

---

# 17. Pruebas requeridas

Implementar pruebas para los casos principales.

### Caso 1 — Login correcto

Dado un usuario existente y activo con contraseña correcta:

```text
POST /api/auth/login
```

Debe devolver:

```text
200 OK
```

y un JWT válido.

---

### Caso 2 — Password incorrecta

Debe devolver:

```text
401 Unauthorized
```

No debe generar token.

---

### Caso 3 — Email inexistente

Debe devolver:

```text
401 Unauthorized
```

No debe revelar que el email no existe.

---

### Caso 4 — Usuario inactivo

Dado un usuario existente pero:

```text
IsActive = false
```

Debe devolver:

```text
401 Unauthorized
```

No debe generar token.

---

### Caso 5 — Endpoint protegido sin token

```http
GET /api/users
```

sin Authorization.

Debe devolver:

```text
401 Unauthorized
```

---

### Caso 6 — Endpoint protegido con token válido

Enviar:

```http
Authorization: Bearer <token>
```

Debe devolver:

```text
200 OK
```

---

### Caso 7 — Token inválido

Enviar un JWT inválido o manipulado.

Debe devolver:

```text
401 Unauthorized
```

---

# 18. Pruebas manuales

Además de los tests automatizados, verificar manualmente mediante HTTP/curl:

### Login

```bash
curl -X POST http://localhost:5131/api/auth/login \
  -H "Content-Type: application/json" \
  -d '{
    "email": "usuario.prueba@example.com",
    "password": "Travi1234!"
  }'
```

Guardar el token recibido.

### Endpoint protegido

```bash
curl http://localhost:5131/api/users \
  -H "Authorization: Bearer TU_TOKEN"
```

### Sin token

```bash
curl http://localhost:5131/api/users
```

Debe responder `401 Unauthorized`.

---

# 19. Base de datos

No crear una tabla separada para sesiones en este Issue.

No almacenar tokens JWT en PostgreSQL.

No modificar innecesariamente el modelo de `User`.

La propiedad existente:

```text
PasswordHash
```

debe mantenerse.

Si se requiere una migración adicional, debe realizarse mediante Entity Framework Core.

---

# 20. Arquitectura

Respetar la arquitectura existente:

```text
API
 ↓
Application
 ↓
Domain

Infrastructure
 └── implementación de persistencia,
     seguridad y servicios externos
```

Reglas:

* Controllers delgados.
* No colocar lógica de negocio en Controllers.
* No acceder directamente a `DbContext` desde Controllers.
* No colocar lógica de JWT dentro del Controller.
* No duplicar `PasswordService`.
* No introducir patrones o capas innecesarias.
* Reutilizar las abstracciones existentes cuando corresponda.

---

# 21. Compatibilidad

La implementación debe funcionar con:

* .NET 8
* PostgreSQL
* Entity Framework Core 8
* La estructura actual del proyecto.

No actualizar versiones principales de paquetes como parte de este Issue.

No cambiar la arquitectura general del proyecto.

---

# 22. Criterios de aceptación

El Issue se considera terminado cuando:

* [ ] Existe `POST /api/auth/login`.
* [ ] Un usuario válido puede iniciar sesión.
* [ ] Un usuario inexistente no puede iniciar sesión.
* [ ] Una contraseña incorrecta no permite iniciar sesión.
* [ ] Un usuario inactivo no puede iniciar sesión.
* [ ] Se genera un JWT válido para usuarios autenticados.
* [ ] El JWT contiene el identificador del usuario.
* [ ] Los endpoints protegidos requieren autenticación.
* [ ] `GET /api/users` está protegido.
* [ ] El endpoint protegido funciona con un JWT válido.
* [ ] Un JWT inválido es rechazado.
* [ ] Las contraseñas continúan almacenándose únicamente como hash.
* [ ] No existen contraseñas ni secretos en el repositorio.
* [ ] No se registran contraseñas ni tokens completos en logs.
* [ ] Existen pruebas automatizadas para los escenarios principales.
* [ ] `dotnet build Travi.sln` termina correctamente.
* [ ] `dotnet test` termina correctamente.
* [ ] Las pruebas manuales con curl funcionan correctamente.

---

# 23. Fuera de alcance y decisiones pendientes

No implementar por iniciativa propia:

* Roles y permisos.
* Refresh tokens.
* Recuperación de contraseña.
* MFA.
* Confirmación de email.
* Bloqueo por intentos fallidos.
* Gestión avanzada de sesiones.
* Login social.
* Jerarquía de franquicias.
* Autorización basada en roles.

Estas funcionalidades tendrán sus propios Issues o Specs.

Si durante la implementación aparece una decisión que afecte reglas de negocio o arquitectura y no esté definida en esta Spec, no asumir una solución compleja. Documentar la duda y solicitar revisión antes de implementar.

---

# 24. Definición de terminado

El Issue puede pasar a Pull Request únicamente cuando:

1. La implementación cumple esta Spec.
2. Los tests automatizados pasan.
3. El build pasa sin errores.
4. Las pruebas manuales principales funcionan.
5. No se introdujeron secretos.
6. No se implementaron funcionalidades fuera de alcance.
7. La migración de base de datos, si existe, está incluida.
8. El código respeta la arquitectura existente.
9. La rama contiene únicamente cambios relacionados con autenticación.
