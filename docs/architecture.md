# Travi CRM — Arquitectura

## 1. Arquitectura general

Travi utiliza una arquitectura separada por responsabilidades.

```text
Flutter Mobile
      |
      | HTTP/JSON
      v
Travi.API
      |
      v
Travi.Application
      |
      v
Travi.Domain

Travi.Infrastructure
      |
      +---- PostgreSQL
      +---- Entity Framework Core
      +---- servicios externos
      +---- seguridad
```

---

## 2. Proyectos

### Travi.Domain

Contiene:

* entidades
* reglas fundamentales del dominio
* objetos propios del dominio

No debe depender de Infrastructure ni API.

---

### Travi.Application

Contiene:

* DTOs
* interfaces
* casos de uso
* lógica de aplicación

Ejemplos:

```text
Interfaces/
DTOs/
Services/
```

Application define qué necesita hacer el sistema sin depender directamente de detalles concretos de infraestructura.

---

### Travi.Infrastructure

Contiene implementaciones concretas:

* DbContext
* Entity Framework Core
* PostgreSQL
* servicios de seguridad
* servicios externos
* implementaciones de interfaces de Application

Ejemplos actuales:

```text
Data/
Services/
Security/
```

---

### Travi.API

Contiene:

* Controllers
* configuración de ASP.NET Core
* dependency injection
* autenticación
* autorización
* middleware
* configuración HTTP

Los Controllers no deben contener lógica de negocio compleja.

---

## 3. Persistencia

La persistencia utiliza:

```text
Entity Framework Core
        +
Npgsql
        +
PostgreSQL
```

El `DbContext` actual es:

```text
Travi.Infrastructure.Data.TraviDbContext
```

Las modificaciones de esquema deben realizarse mediante migraciones de Entity Framework Core.

---

## 4. Dependency Injection

Las dependencias deben registrarse mediante el contenedor de Dependency Injection de ASP.NET Core.

Ejemplo:

```csharp
builder.Services.AddScoped<IUserService, UserService>();
```

Preferir interfaces cuando exista una necesidad real de abstraer una implementación.

No crear interfaces innecesarias únicamente por patrón.

---

## 5. API

Los endpoints se exponen mediante Controllers.

Convención actual:

```text
/api/[controller]
```

Ejemplo:

```text
/api/users
```

Los Controllers deben:

1. recibir la petición
2. validar mediante mecanismos apropiados
3. delegar el trabajo
4. devolver la respuesta HTTP

No deben contener acceso directo al `DbContext`.

---

## 6. Seguridad

Las contraseñas se almacenan mediante hash.

Actualmente existe:

```text
Travi.Infrastructure.Security.PasswordService
```

basado en:

```text
PasswordHasher<User>
```

La autenticación del backend utilizará JWT.

Los secretos deben mantenerse fuera del repositorio.

En desarrollo local se utilizan User Secrets cuando corresponda.

---

## 7. Configuración

La configuración no sensible puede mantenerse en:

```text
appsettings.json
```

Los secretos y credenciales locales no deben almacenarse allí.

Ejemplos:

* contraseña PostgreSQL
* claves JWT
* credenciales de servicios externos

---

## 8. Migraciones

Las migraciones deben generarse con Entity Framework Core.

Ejemplo:

```bash
dotnet ef migrations add NombreMigracion \
  --project src/Travi.Infrastructure \
  --startup-project src/Travi.API
```

Aplicación:

```bash
dotnet ef database update \
  --project src/Travi.Infrastructure \
  --startup-project src/Travi.API
```

Las migraciones forman parte del código del proyecto y deben versionarse.

---

## 9. Principios

Priorizar:

* simplicidad
* separación de responsabilidades
* seguridad
* mantenibilidad
* testabilidad
* evolución incremental

Evitar:

* sobreingeniería
* abstracciones innecesarias
* dependencias innecesarias
* lógica duplicada
* cambios arquitectónicos sin justificación

La arquitectura puede evolucionar cuando las necesidades reales del proyecto lo requieran.
