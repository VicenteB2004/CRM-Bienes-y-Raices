# Travi CRM Mobile — Arquitectura

## 1. Propósito

`travi-crm-mobile` es la aplicación móvil del sistema CRM inmobiliario de Travi.

Está desarrollada con Flutter y tiene como objetivo proporcionar una interfaz móvil para las funcionalidades del CRM.

La aplicación consume la API de Travi mediante HTTP.

Flutter no tiene acceso directo a:

* PostgreSQL;
* Entity Framework;
* servicios internos del backend;
* infraestructura interna de la API.

La API es la frontera entre la aplicación móvil y los datos del sistema.

---

# 2. Tecnologías

## Flutter

Framework principal para el desarrollo móvil.

La versión utilizada será la versión estable definida por el proyecto.

Las actualizaciones mayores no deben realizarse sin una razón técnica o de mantenimiento justificada.

## Riverpod

Se utilizará para gestión de estado y dependencias.

Se utilizará para:

* estado de pantallas;
* sesión;
* dependencias;
* estados de carga;
* estados de error;
* datos obtenidos de la API.

El estado local simple puede permanecer dentro del widget cuando no sea necesario compartirlo.

## GoRouter

Se utilizará para navegación.

Permitirá posteriormente manejar:

* rutas públicas;
* rutas autenticadas;
* redirecciones;
* parámetros;
* deep links cuando sean necesarios.

La autorización real seguirá correspondiendo al backend.

---

# 3. Arquitectura general

La aplicación utiliza una arquitectura **feature-first** complementada por una capa `core`.

Estructura:

```text
lib/
├── app/
├── core/
├── features/
└── main.dart
```

La estructura debe crecer de acuerdo con las necesidades reales del producto.

No es obligatorio crear todas las capas posibles de una funcionalidad desde el inicio.

---

# 4. `main.dart`

Es el punto de entrada de la aplicación.

Debe tener responsabilidades mínimas:

* inicialización necesaria;
* configuración de Riverpod;
* ejecución de la aplicación.

No debe contener lógica de negocio.

Flujo conceptual:

```text
main()
 ↓
ProviderScope
 ↓
TraviApp
```

---

# 5. `app/`

Contiene configuración global.

```text
app/
├── app.dart
├── router/
└── theme/
```

## `app.dart`

Configura la aplicación Flutter.

Puede conectar:

* tema;
* router;
* configuración global;
* providers globales.

## `router/`

Contiene la configuración de GoRouter.

Aquí se definirán:

* rutas;
* navegación;
* redirecciones;
* protección de rutas autenticadas.

No debe contener reglas de negocio propias de una feature.

## `theme/`

Contiene la identidad visual de Travi:

* colores;
* tipografías;
* tamaños;
* estilos;
* componentes visuales compartidos;
* configuración Material.

Las pantallas deben utilizar el tema en lugar de distribuir valores visuales arbitrarios.

---

# 6. `core/`

Contiene elementos compartidos entre múltiples funcionalidades.

Estructura prevista:

```text
core/
├── config/
├── constants/
├── errors/
├── network/
├── storage/
├── utils/
└── widgets/
```

Una clase solamente debe colocarse en `core` cuando exista una necesidad real de compartirla.

`core` no debe convertirse en una carpeta genérica para código cuya responsabilidad no está clara.

---

# 7. Configuración

`core/config/` contiene configuración global y de entornos.

Se contemplan:

```text
development
staging
production
```

Debe ser posible cambiar la API utilizada según el entorno sin modificar la lógica de las funcionalidades.

Los secretos no deben almacenarse en el repositorio.

---

# 8. Network

`core/network/` centraliza la comunicación HTTP.

Responsabilidades:

* cliente HTTP;
* headers comunes;
* serialización;
* errores;
* timeouts;
* autenticación;
* manejo de respuestas HTTP.

Las features no deben implementar clientes HTTP directamente desde las pantallas.

Flujo:

```text
Feature
 ↓
Repository
 ↓
API Client
 ↓
HTTP
 ↓
Travi API
```

---

# 9. Storage

`core/storage/` contiene mecanismos de almacenamiento local.

Se utilizará para información que realmente necesite persistencia local.

Puede contener:

* token de autenticación;
* estado mínimo de sesión;
* preferencias;
* información requerida para funcionalidades offline.

La información sensible debe utilizar almacenamiento seguro del sistema operativo.

No se pretende replicar inicialmente toda la base de datos del servidor.

---

# 10. Errores

`core/errors/` contiene errores comunes.

Debe permitir diferenciar, cuando sea necesario:

* errores de red;
* timeout;
* errores del servidor;
* `401 Unauthorized`;
* `403 Forbidden`;
* datos inválidos;
* errores inesperados.

La interfaz debe convertir estos errores en mensajes comprensibles.

No se deben mostrar excepciones técnicas directamente al usuario.

---

# 11. Features

Las funcionalidades se organizan por dominio.

Ejemplo:

```text
features/
├── auth/
├── home/
├── users/
├── properties/
├── clients/
└── agenda/
```

Cada feature debe ser relativamente independiente.

---

# 12. Estructura de una feature

Una feature puede comenzar de forma sencilla:

```text
feature/
├── data/
└── presentation/
```

Cuando la complejidad lo justifique, puede evolucionar hacia:

```text
feature/
├── data/
│   ├── datasources/
│   ├── models/
│   └── repositories/
│
├── domain/
│   ├── entities/
│   └── repositories/
│
└── presentation/
    ├── providers/
    ├── screens/
    └── widgets/
```

No es obligatorio utilizar `domain` para funcionalidades sencillas.

---

# 13. Data

La capa `data` gestiona información externa.

## Datasources

Obtienen datos desde una fuente concreta:

* API;
* almacenamiento local.

## Models

Representan estructuras de datos utilizadas por la aplicación.

Ejemplos:

```text
UserModel
PropertyModel
ClientModel
```

Pueden encargarse de serialización JSON.

## Repositories

Proporcionan una interfaz para que la presentación acceda a los datos sin conocer detalles de HTTP o almacenamiento.

---

# 14. Domain

`domain` se utilizará cuando exista lógica suficientemente compleja para justificarla.

Puede contener:

* entidades;
* contratos;
* casos de uso;
* reglas propias del cliente.

No se crearán casos de uso triviales únicamente para seguir un patrón.

Las reglas de negocio que pertenecen al servidor deben permanecer en el backend.

---

# 15. Presentation

Contiene la interfaz y el estado de la feature.

```text
presentation/
├── providers/
├── screens/
└── widgets/
```

## Screens

Pantallas completas.

## Widgets

Componentes específicos de la feature.

## Providers

Estado y dependencias administradas mediante Riverpod.

Las pantallas no deben realizar llamadas HTTP directamente.

---

# 16. Flujo de datos

El flujo estándar es:

```text
UI
 ↓
Provider / Controller
 ↓
Repository
 ↓
Data Source
 ↓
Network / Storage
 ↓
API / Local Storage
```

La respuesta regresa en sentido contrario.

Este flujo mantiene separados:

* presentación;
* estado;
* acceso a datos;
* comunicación externa.

---

# 17. Autenticación

La autenticación se realiza en la API.

Flujo:

```text
Usuario
 ↓
Flutter
 ↓
POST /api/auth/login
 ↓
Travi API
 ↓
JWT
 ↓
Flutter
```

Flutter es responsable de:

* enviar credenciales;
* recibir el token;
* almacenarlo de forma segura;
* mantener el estado de sesión;
* incluir el token en solicitudes protegidas;
* detectar sesiones inválidas.

El backend es responsable de:

* verificar credenciales;
* verificar usuario activo;
* generar JWT;
* validar JWT;
* validar roles;
* aplicar autorización.

Flutter nunca debe verificar directamente contraseñas contra la base de datos.

---

# 18. Autorización

El backend es la autoridad de autorización.

Flutter puede utilizar el rol recibido para adaptar la interfaz.

Por ejemplo:

```text
Admin
Advisor
Subadmin
FranchiseLeader
```

Puede mostrar diferentes opciones dependiendo del rol.

Sin embargo:

> Ocultar una opción en Flutter no constituye seguridad.

Toda operación protegida debe ser validada nuevamente por la API.

---

# 19. Respuestas HTTP de seguridad

## `401 Unauthorized`

Indica que la solicitud no está autenticada correctamente.

La aplicación debe manejar esta situación como una sesión inválida o expirada según el contexto.

## `403 Forbidden`

Indica que el usuario está autenticado pero no autorizado para realizar la operación.

La aplicación debe mostrar un comportamiento apropiado para el usuario.

---

# 20. Seguridad

La aplicación debe:

* nunca almacenar contraseñas;
* nunca almacenar secretos en el código;
* nunca registrar contraseñas;
* nunca registrar tokens;
* utilizar almacenamiento seguro para tokens;
* utilizar HTTPS en entornos reales;
* no confiar en restricciones visuales como mecanismo de seguridad;
* evitar información sensible en mensajes de error.

---

# 21. Offline

El soporte offline será incremental.

No se implementará inicialmente un sistema completo de sincronización.

Cuando una funcionalidad requiera soporte offline, deberá definirse explícitamente:

* datos disponibles;
* operaciones permitidas;
* persistencia;
* sincronización;
* conflictos;
* comportamiento sin conexión.

No se copiará automáticamente todo el CRM al dispositivo.

---

# 22. Diseño visual

La aplicación toma como referencia funcional y visual el sistema Wasi cuando corresponda al alcance aprobado por Travi.

El objetivo es reducir el cambio de hábitos de usuarios familiarizados con dicho sistema.

La aplicación utilizará la identidad visual propia de Travi.

No se copiará código ni implementaciones internas de sistemas externos.

---

# 23. Testing

Se utilizarán distintos niveles de pruebas.

## Unit tests

Para lógica y comportamiento aislable.

## Widget tests

Para componentes y pantallas importantes.

## Integration tests

Para flujos completos cuando exista una necesidad real.

Las pruebas deben concentrarse en comportamiento importante.

No se crearán pruebas artificiales solamente para aumentar el porcentaje de cobertura.

---

# 24. Verificación

Según el Issue, se ejecutará:

```bash
flutter analyze
flutter test
```

Cuando corresponda:

```bash
flutter build apk
```

Un Issue no se considera terminado únicamente porque la aplicación compile.

La funcionalidad debe cumplir los criterios de aceptación definidos.

---

# 25. Git

Rama estable:

```text
main
```

Ramas de trabajo:

```text
feature/...
fix/...
chore/...
refactor/...
```

Flujo:

```text
Issue
 ↓
Branch
 ↓
Development
 ↓
Tests
 ↓
Commit
 ↓
Push
 ↓
Pull Request
 ↓
Review
 ↓
Merge
 ↓
Issue cerrado
```

---

# 26. Conventional Commits

Ejemplos:

```text
feat: add login screen
fix: handle expired authentication token
chore: configure Flutter analysis
refactor: simplify auth provider
test: add login widget tests
docs: document mobile architecture
```

---

# 27. Issues y Specs

El desarrollo se organiza mediante Issues.

Cuando una funcionalidad necesita especificación detallada:

```text
Requisito
 ↓
Issue
 ↓
Spec
 ↓
Implementación
 ↓
Review
 ↓
Tests
 ↓
Commit
 ↓
PR
 ↓
Merge
```

La Spec define el alcance técnico y funcional del Issue.

No se deben implementar funcionalidades fuera de dicho alcance.

---

# 28. Herramientas de IA

Las herramientas de IA pueden utilizarse para:

* analizar código;
* implementar funcionalidades;
* crear tests;
* detectar problemas;
* documentar cambios.

No son responsables de definir la arquitectura ni las reglas de negocio.

No deben:

* inventar requisitos;
* realizar refactors no relacionados;
* actualizar dependencias mayores sin justificación;
* crear commits automáticamente;
* hacer push;
* hacer merge;
* cerrar Issues.

La decisión final corresponde al responsable del proyecto.

---

# 29. Evolución de la arquitectura

La arquitectura no debe considerarse rígida.

Puede evolucionar cuando el crecimiento del proyecto lo requiera.

Sin embargo, no se debe introducir complejidad anticipada.

Principio:

> La arquitectura debe resolver problemas reales del proyecto, no problemas hipotéticos.

Cuando un cambio arquitectónico importante sea necesario, debe ser documentado y revisado antes de adoptarse como nueva convención.

---

# 30. Principios

### Simplicidad

Implementar la solución más sencilla que cumpla correctamente el requisito.

### Separación de responsabilidades

Cada componente debe tener una responsabilidad clara.

### Feature-first

Organizar el código principalmente alrededor de funcionalidades.

### Backend como autoridad

Las reglas de negocio y seguridad importantes pertenecen al backend.

### Reutilización consciente

Extraer componentes compartidos cuando exista una necesidad real.

### Evolución incremental

Agregar complejidad solamente cuando el producto la necesite.

### Seguridad desde el inicio

Evitar secretos, credenciales y mecanismos de seguridad inseguros.

### Mantenibilidad

Priorizar código comprensible y fácil de modificar.

---

# 31. Estructura objetivo

La estructura podrá evolucionar hacia:

```text
lib/
├── app/
│   ├── app.dart
│   ├── router/
│   │   └── app_router.dart
│   └── theme/
│       ├── app_theme.dart
│       └── ...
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
│   │   ├── data/
│   │   └── presentation/
│   │
│   ├── home/
│   │   └── presentation/
│   │
│   ├── users/
│   ├── properties/
│   ├── clients/
│   └── agenda/
│
└── main.dart
```

Esta estructura representa la dirección arquitectónica del proyecto.

No significa que todas las carpetas deban existir desde el primer Issue.

---

# 32. Regla final

La arquitectura existe para mantener Travi CRM Mobile organizado y mantenible.

No es un objetivo crear la mayor cantidad posible de capas, clases o patrones.

Cada decisión debe evaluarse según:

1. el requisito;
2. la complejidad real;
3. la mantenibilidad;
4. la seguridad;
5. la coherencia con la arquitectura existente.

El objetivo es permitir que Travi CRM Mobile crezca de forma ordenada sin caer en una arquitectura innecesariamente compleja.
