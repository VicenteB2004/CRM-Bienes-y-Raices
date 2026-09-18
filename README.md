# Travi CRM Mobile

Aplicación móvil del sistema **CRM inmobiliario de Travi**, desarrollada con Flutter.

El proyecto forma parte del ecosistema de Travi CRM y se comunica con un backend desarrollado en ASP.NET Core.

## Objetivo

Travi CRM Mobile será la aplicación móvil utilizada para gestionar las principales operaciones del CRM inmobiliario desde dispositivos móviles.

La aplicación busca ofrecer una experiencia familiar para los usuarios de Travi, tomando como referencia funcional y de experiencia de usuario sistemas existentes como Wasi, pero utilizando una identidad, arquitectura y código propios.

Las funcionalidades se incorporan progresivamente mediante Issues. El alcance de cada funcionalidad debe estar definido antes de implementarse.

## Tecnologías

* **Flutter / Dart**
* **Riverpod** — gestión de estado e inyección de dependencias
* **GoRouter** — navegación
* **HTTP** — comunicación con el backend
* **SQLite** — previsto para funcionalidades offline específicas
* **ASP.NET Core** — backend
* **PostgreSQL** — base de datos del backend

Las dependencias deben agregarse únicamente cuando exista una necesidad real y justificada.

## Arquitectura

El proyecto utiliza una arquitectura **feature-first**, organizada principalmente en:

```text
lib/
├── app/
│   ├── app.dart
│   ├── router/
│   └── theme/
│
├── core/
│   ├── config/
│   ├── constants/
│   ├── errors/
│   ├── network/
│   ├── storage/
│   ├── utils/
│   └── widgets/
│
├── features/
│   ├── auth/
│   ├── home/
│   ├── users/
│   ├── properties/
│   ├── clients/
│   └── agenda/
│
└── main.dart
```

La estructura mostrada representa la arquitectura objetivo. No es necesario crear todas las carpetas o capas por adelantado. Las estructuras se incorporan cuando una funcionalidad las necesita.

### `app/`

Contiene la configuración global de la aplicación:

* aplicación principal
* navegación
* tema visual

### `core/`

Contiene infraestructura reutilizable entre diferentes funcionalidades.

Por ejemplo:

* configuración
* red
* almacenamiento local
* errores
* utilidades
* widgets compartidos

El código específico de una funcionalidad no debe colocarse en `core/` solamente para facilitar su acceso.

### `features/`

Cada funcionalidad del CRM se organiza dentro de su propio módulo.

Ejemplos:

* `auth` — autenticación
* `users` — usuarios
* `properties` — inmuebles
* `clients` — clientes
* `agenda` — agenda

Cada feature puede incorporar las capas que realmente necesite. No se deben crear capas o abstracciones innecesarias únicamente para cumplir una estructura teórica.

## Comunicación con el backend

La comunicación HTTP se centraliza en:

```text
lib/core/network/
```

Actualmente incluye:

* configuración de la API
* cliente HTTP reutilizable
* manejo básico de errores de red
* integración con Riverpod

La URL base puede configurarse mediante:

```bash
flutter run --dart-define=API_BASE_URL=http://localhost:5131
```

En desarrollo, el emulador Android utiliza `10.0.2.2` para acceder al equipo host.

La configuración actual está pensada para desarrollo. Los ambientes de staging y producción se definirán posteriormente.

## Autenticación y seguridad

La autenticación y autorización son responsabilidad del backend.

Flutter puede adaptar la interfaz según el usuario autenticado, pero **la aplicación móvil nunca debe considerarse la autoridad para validar permisos o proteger información**.

No se deben almacenar:

* contraseñas
* secretos
* claves privadas
* credenciales
* tokens de forma insegura

Las funcionalidades de autenticación, almacenamiento seguro de tokens, manejo de sesiones y autorización se implementarán mediante Issues específicos.

## Desarrollo offline

El proyecto contempla soporte offline de manera incremental.

No se debe implementar un sistema general de sincronización, caché o resolución de conflictos sin un Issue que defina explícitamente su alcance.

Cada funcionalidad que necesite comportamiento offline deberá especificar:

* qué información estará disponible offline
* qué operaciones podrán realizarse
* cómo se almacenarán los datos
* cómo se sincronizarán posteriormente

## Diseño y experiencia de usuario

La aplicación utiliza sistemas inmobiliarios existentes como referencia funcional y de experiencia de usuario.

La referencia no implica copiar código, identidad visual, contenido propietario ni implementar funcionalidades que no hayan sido definidas para Travi.

La identidad visual definitiva de Travi se desarrollará progresivamente.

## Estructura de trabajo

El desarrollo se realiza mediante Issues.

El flujo general es:

```text
Requisito
   ↓
Issue
   ↓
Implementación
   ↓
Tests
   ↓
Revisión
   ↓
Commit
   ↓
Push
   ↓
Pull Request
   ↓
Merge
```

Cada Issue debe tener un alcance claro.

No se deben implementar funcionalidades adicionales simplemente porque parezcan útiles o porque estén presentes en otro sistema de referencia.

Si una decisión de negocio o arquitectura no está definida y afecta al comportamiento de la aplicación, debe señalarse antes de inventar una regla.

## Git y Pull Requests

La rama `main` debe mantenerse estable.

Las funcionalidades se desarrollan en ramas independientes, por ejemplo:

```text
feature/nombre-de-la-funcionalidad
fix/nombre-del-problema
chore/nombre-del-cambio
```

Los commits utilizan Conventional Commits.

Ejemplos:

```text
feat: add authentication flow
fix: handle expired session
chore: update Flutter dependencies
```

### Regla para herramientas de IA

Las herramientas de IA utilizadas durante el desarrollo pueden analizar el repositorio, implementar código y ejecutar pruebas dentro del alcance del Issue.

Sin embargo, **Cualquier herramienta de IA no debe realizar operaciones de Git ni modificar el estado remoto del repositorio**.

IA no debe:

* hacer commits
* hacer push
* crear Pull Requests
* hacer merge
* cambiar de rama
* eliminar ramas
* cerrar Issues
* realizar otras operaciones de Git que modifiquen el historial o estado del repositorio

El flujo Git y la integración de los cambios son responsabilidad del equipo.

## Calidad y pruebas

Antes de considerar un cambio listo para revisión se debe ejecutar:

```bash
flutter pub get
flutter analyze
flutter test
```

Los cambios deben mantener el proyecto sin errores de análisis y con todos los tests pasando.

Las pruebas automatizadas no deben depender de Internet ni de servicios externos cuando puedan evitarlo.

Las comunicaciones reales con el backend se verifican mediante pruebas manuales o de integración cuando el Issue lo requiera.

## Estado actual

El proyecto se encuentra en desarrollo incremental.

Actualmente cuenta con:

* proyecto base Flutter
* estructura inicial `app/`, `core/` y `features/`
* Riverpod
* GoRouter
* tema inicial
* pantalla inicial
* CI para análisis y tests
* capa base de comunicación HTTP con el backend
* configuración de URL de API para desarrollo

Las funcionalidades del CRM se incorporarán progresivamente mediante Issues.

## Ejecución local

### Requisitos

Se requiere tener instalado:

* Flutter
* Dart incluido con Flutter
* Android SDK para desarrollo Android

Verificar la instalación con:

```bash
flutter doctor
```

### Instalar dependencias

```bash
flutter pub get
```

### Ejecutar análisis

```bash
flutter analyze
```

### Ejecutar tests

```bash
flutter test
```

### Ejecutar la aplicación

```bash
flutter run
```

Para utilizar una URL específica del backend:

```bash
flutter run --dart-define=API_BASE_URL=http://localhost:5131
```

En Android Emulator, la configuración por defecto utiliza:

```text
http://10.0.2.2:5131
```

## Documentación interna

La documentación técnica y las especificaciones detalladas del proyecto se mantienen separadas del repositorio público/compartido cuando contienen información interna de Travi.

Antes de implementar un Issue, los agentes de desarrollo deben revisar la documentación disponible que corresponda al trabajo asignado.

Las reglas específicas de trabajo se encuentran en:

```text
AGENTS.md
```

La arquitectura detallada se encuentra en:

```text
docs/architecture.md
```

Las especificaciones de funcionalidades se mantienen en la documentación correspondiente al Issue.

## Principios

Durante el desarrollo se prioriza:

1. **Simplicidad** — no crear complejidad antes de necesitarla.
2. **Alcance controlado** — implementar únicamente lo definido para el Issue.
3. **Código mantenible** — priorizar soluciones claras y fáciles de entender.
4. **Seguridad** — nunca confiar en el cliente para proteger información o permisos.
5. **Pruebas** — validar los comportamientos importantes mediante tests.
6. **Evolución incremental** — la arquitectura puede evolucionar cuando las necesidades reales lo justifiquen.
7. **Decisiones explícitas** — las ambigüedades importantes deben identificarse en lugar de inventar reglas de negocio.

---

**Travi CRM Mobile**
Flutter application for Travi's real-estate CRM.
