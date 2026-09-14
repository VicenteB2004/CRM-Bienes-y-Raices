# Travi CRM

Sistema CRM inmobiliario para **Travi Bienes Raíces**.

El objetivo es desarrollar una solución propia para la gestión de usuarios, clientes, inmuebles y actividades comerciales de la empresa.

El sistema toma como referencia funcional y de experiencia de usuario a **Wasi**, pero el código, la base de datos, la arquitectura y la infraestructura son propios de Travi.

> **Importante:** Wasi es únicamente una referencia funcional/visual. No se debe copiar código, estructura interna ni datos.

---

## Estado del proyecto

El proyecto se encuentra en desarrollo incremental.

Actualmente está implementada la base del backend y el sistema de autenticación.

### Implementado

* API ASP.NET Core
* Arquitectura por capas
* PostgreSQL + Entity Framework Core
* Gestión básica de usuarios
* Hash seguro de contraseñas
* Autenticación mediante JWT
* Protección de endpoints mediante `[Authorize]`
* Tests automatizados de autenticación

### Próximos módulos

1. Usuarios, roles y permisos
2. Clientes
3. Inmuebles
4. Agenda
5. Notificaciones
6. Reportes
7. Integración con aplicación móvil

---

## Tecnologías

### Backend

* C#
* .NET 8
* ASP.NET Core Web API
* Entity Framework Core
* PostgreSQL
* Npgsql
* JWT

### Aplicación móvil

* Flutter
* Dart

La aplicación móvil es actualmente el alcance principal del proyecto.

---

## Arquitectura

El backend utiliza una arquitectura basada en separación de responsabilidades:

```text
Travi.API
    │
    ▼
Travi.Application
    │
    ▼
Travi.Domain

Travi.Infrastructure
    │
    ├── PostgreSQL
    ├── Entity Framework Core
    ├── Seguridad
    └── Servicios externos
```

### Proyectos

#### `Travi.Domain`

Contiene las entidades y reglas fundamentales del dominio.

No debe depender de infraestructura, API ni frameworks externos innecesarios.

#### `Travi.Application`

Contiene:

* Interfaces
* DTOs
* Casos de uso
* Contratos entre la aplicación y la infraestructura

#### `Travi.Infrastructure`

Contiene implementaciones técnicas:

* Entity Framework Core
* `DbContext`
* PostgreSQL
* Servicios de seguridad
* Servicios externos

#### `Travi.API`

Es la entrada HTTP del backend.

Contiene:

* Controllers
* Configuración de ASP.NET Core
* Autenticación
* Autorización
* Inyección de dependencias

---

## Base de datos

La base de datos principal es PostgreSQL.

Las modificaciones del modelo deben realizarse mediante migraciones de Entity Framework Core.

Crear una migración:

```bash
dotnet ef migrations add NombreDeLaMigracion \
  --project src/Travi.Infrastructure \
  --startup-project src/Travi.API
```

Aplicar migraciones:

```bash
dotnet ef database update \
  --project src/Travi.Infrastructure \
  --startup-project src/Travi.API
```

No modificar manualmente la estructura de la base de datos como sustituto de una migración.

---

## Seguridad

Las contraseñas **nunca deben almacenarse en texto plano**.

Actualmente se utiliza `PasswordHasher<User>` para generar los hashes.

Los secretos y credenciales locales no deben almacenarse en Git.

Para desarrollo se utilizan mecanismos de configuración local como User Secrets.

Nunca subir:

* Contraseñas
* Claves JWT
* Tokens
* Credenciales de PostgreSQL
* API keys
* Archivos `.env` con secretos

---

## Ejecutar el backend

Desde la raíz del proyecto:

```bash
dotnet restore
```

Después:

```bash
dotnet build Travi.sln
```

Para ejecutar la API:

```bash
dotnet run --project src/Travi.API
```

La URL utilizada durante el desarrollo puede variar según la configuración local.

---

## Ejecutar los tests

Desde la raíz:

```bash
dotnet test
```

Antes de enviar cambios importantes se espera que:

```text
dotnet build Travi.sln
dotnet test
```

terminen correctamente.

---

## Flujo de trabajo con Git

La rama `main` debe mantenerse estable.

No se debe trabajar directamente sobre `main`.

Para cada cambio se crea una rama:

```text
feature/nombre-del-cambio
fix/nombre-del-error
refactor/nombre-del-refactor
chore/nombre-del-mantenimiento
```

Ejemplo:

```bash
git checkout -b feature/clientes
```

Flujo:

```text
Issue
  ↓
Crear branch
  ↓
Desarrollar
  ↓
Probar
  ↓
Pull Request
  ↓
Revisión
  ↓
Merge a main
```

No realizar `push` directamente a `main`.

---

## Issues

El trabajo se organiza mediante **GitHub Issues**.

Cada Issue debe representar una unidad de trabajo significativa.

Ejemplos:

```text
Implementar creación de clientes
Agregar consulta de clientes
Implementar creación de inmuebles
Agregar filtros de inmuebles
Implementar actividades de agenda
```

No es necesario crear una Issue para cada pequeña modificación interna.

Si durante el desarrollo aparece una funcionalidad nueva que no pertenece al alcance de la Issue actual, debe registrarse como una nueva Issue en lugar de ampliar arbitrariamente la tarea actual.

---

## Reglas de desarrollo

### Mantener el alcance

Antes de implementar algo, verificar que pertenezca al objetivo de la Issue actual.

No agregar funcionalidades simplemente porque parezcan útiles.

### Evitar sobreingeniería

Preferimos soluciones:

* Simples
* Claras
* Mantenibles
* Fáciles de probar

No introducir patrones, librerías o infraestructura innecesaria sin una razón concreta.

### No modificar arquitectura sin necesidad

Los cambios que afecten significativamente:

* Arquitectura
* Base de datos
* Seguridad
* Autenticación
* Dependencias principales

deben revisarse antes de incorporarse.

### No asumir reglas de negocio

Si una regla de negocio no está definida, debe consultarse antes de implementarla cuando pueda afectar el comportamiento del sistema.

Ejemplo:

> "¿Un asesor puede reasignar un cliente a otro asesor?"

No debemos asumir la respuesta y convertirla en una regla permanente sin validación.

---

## Estado actual del backend

La autenticación utiliza:

```text
POST /api/auth/login
```

El login recibe:

```json
{
  "email": "usuario@example.com",
  "password": "********"
}
```

y devuelve un JWT cuando las credenciales son correctas.

Los endpoints protegidos requieren:

```text
Authorization: Bearer <token>
```

Las credenciales inválidas y los usuarios inactivos reciben:

```text
401 Unauthorized
```

---

## Escala prevista

El sistema está siendo diseñado inicialmente para aproximadamente:

* 500 usuarios
* 200 asesores
* 400 inmuebles
* 2.000 clientes

Estas cifras sirven como referencia para las decisiones técnicas iniciales.

---

## Importante para colaboradores

Este proyecto está siendo desarrollado de forma incremental.

No es necesario implementar todo el CRM de una vez.

Cuando una funcionalidad no esté completamente definida:

1. Revisar la Issue.
2. Revisar el contexto disponible.
3. Preguntar antes de introducir una regla de negocio importante.
4. Mantener el cambio limitado al objetivo de la Issue.

La prioridad es construir una base sólida y evolucionar el sistema mediante cambios pequeños y revisables.
