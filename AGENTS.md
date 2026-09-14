# Travi CRM — Instrucciones para desarrollo

## 1. Proyecto

Travi CRM es un sistema inmobiliario propio para Travi Bienes Raíces.

El sistema busca cubrir la gestión de usuarios, asesores, clientes, inmuebles, agenda, notificaciones y reportes.

Wasi se utiliza como referencia funcional y de experiencia de usuario cuando corresponde, pero Travi debe mantener su propio código, arquitectura, base de datos e infraestructura.

---

## 2. Stack tecnológico

### Backend

* C#
* .NET 8
* ASP.NET Core Web API
* Entity Framework Core
* PostgreSQL
* Npgsql

### Mobile

* Flutter
* Dart

La aplicación móvil es Android-first.

---

## 3. Arquitectura backend

El backend utiliza Clean Architecture:

```text
src/
├── Travi.Domain/
├── Travi.Application/
├── Travi.Infrastructure/
└── Travi.API/
```

Responsabilidades:

### Domain

Entidades y reglas fundamentales del dominio.

No debe depender de Infrastructure ni de API.

### Application

Casos de uso, interfaces, DTOs y lógica de aplicación.

No debe depender directamente de detalles de infraestructura.

### Infrastructure

Implementaciones concretas:

* PostgreSQL
* Entity Framework Core
* servicios externos
* seguridad
* persistencia

### API

Controllers, configuración de ASP.NET Core y exposición HTTP.

Los Controllers deben mantenerse delgados y delegar la lógica a Application.

---

## 4. Base de datos

La base de datos principal es PostgreSQL.

Entity Framework Core se utiliza para:

* acceso a datos
* configuración del modelo
* migraciones

Las migraciones deben crearse mediante EF Core.

No modificar manualmente la estructura de la base de datos para cambios que deban formar parte del código del proyecto.

Cada desarrollador utiliza su propia base de datos local.

Las credenciales de PostgreSQL son locales y nunca deben almacenarse en Git.

---

## 5. Seguridad

Reglas obligatorias:

* Nunca almacenar contraseñas en texto plano.
* Utilizar hashing seguro para contraseñas.
* No guardar secretos en Git.
* No incluir contraseñas reales en código.
* No incluir claves JWT reales en archivos versionados.
* No registrar contraseñas en logs.
* No registrar tokens JWT completos en logs.
* No exponer información sensible mediante errores de API.

Los secretos locales deben utilizar mecanismos apropiados de configuración, como User Secrets.

---

## 6. Alcance

Implementar únicamente lo solicitado por el Issue y su Spec correspondiente.

No agregar funcionalidades "por si acaso".

No realizar refactors generales sin necesidad.

No introducir dependencias innecesarias.

Si una funcionalidad no está definida, no inventar reglas de negocio complejas.

Si una decisión afecta arquitectura, seguridad o reglas de negocio y no está definida, detenerse y solicitar revisión.

---

## 7. Código

Preferir código:

* simple
* legible
* mantenible
* coherente con el código existente

Antes de crear una nueva abstracción, revisar si ya existe una solución adecuada en el proyecto.

No duplicar servicios o lógica existente.

Respetar las convenciones ya utilizadas en el repositorio.

---

## 8. Tests

Cuando un Issue incluya comportamiento nuevo:

* agregar tests apropiados
* ejecutar `dotnet build Travi.sln`
* ejecutar `dotnet test`

No considerar una funcionalidad terminada si los tests relevantes fallan.

---

## 9. Git

No hacer commits automáticamente.

No hacer push automáticamente.

No modificar `main` directamente.

El trabajo debe realizarse sobre la rama correspondiente al Issue.

El commit y Pull Request serán realizados después de la revisión del código.

---

## 10. Regla principal

La Spec del Issue es la fuente principal de requisitos para la funcionalidad que se está implementando.

Si existe conflicto entre una suposición y una especificación explícita, seguir la especificación.

No implementar funcionalidades fuera del alcance definido.
