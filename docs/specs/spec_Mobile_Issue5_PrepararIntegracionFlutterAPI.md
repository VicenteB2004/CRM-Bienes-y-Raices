# Spec — Mobile Issue #5: Preparar integración de Flutter con la API

## 1. Objetivo

Preparar la aplicación móvil de Travi CRM para comunicarse con el backend mediante HTTP.

El objetivo de este Issue es establecer una base de comunicación reutilizable que posteriormente permita implementar autenticación y las diferentes funcionalidades del CRM.

Este Issue no implementa funcionalidades de negocio ni autenticación.

---

## 2. Estado actual

La aplicación Flutter actualmente cuenta con:

* Flutter.
* Riverpod.
* GoRouter.
* Estructura `app/`.
* Estructura `features/`.
* Pantalla inicial.
* CI configurado con `flutter analyze` y `flutter test`.

Actualmente no existe una capa `core/network/` ni un cliente HTTP.

El backend de Travi ya dispone de una API ASP.NET Core funcional.

---

## 3. Alcance

### 3.1 Dependencia HTTP

Agregar una dependencia para realizar solicitudes HTTP desde Flutter.

La elección de la librería debe ser razonable para el proyecto y mantenerse simple.

No agregar múltiples clientes HTTP.

### 3.2 Estructura de red

Crear la estructura necesaria dentro de:

```text
lib/core/network/
```

La estructura debe permitir centralizar posteriormente:

* cliente HTTP;
* configuración de la API;
* manejo de errores de red;
* componentes relacionados con comunicación HTTP.

No crear capas o abstracciones que todavía no sean necesarias.

### 3.3 URL base

La URL de la API no debe estar dispersa por el código.

Debe existir una configuración centralizada para la URL base.

Debe ser posible cambiarla posteriormente según el entorno, por ejemplo:

```text
Desarrollo
Staging
Producción
```

En este Issue solamente es necesario dejar preparada la configuración.

No es necesario implementar todavía un sistema completo de múltiples entornos.

### 3.4 Cliente HTTP

Implementar un cliente HTTP reutilizable que permita realizar, como mínimo:

* `GET`
* `POST`

Debe existir una forma centralizada de realizar las solicitudes contra la API.

Las funcionalidades futuras no deberían necesitar configurar manualmente la URL base y los detalles básicos de cada solicitud.

### 3.5 Respuestas HTTP

La capa de red debe permitir distinguir correctamente entre:

* respuestas exitosas;
* errores HTTP;
* errores de conexión.

No es necesario crear todavía un sistema completo de manejo de errores de toda la aplicación.

La implementación debe dejar una base razonable para ampliarlo posteriormente.

### 3.6 Configuración para desarrollo

La implementación debe permitir realizar una petición real contra el backend de Travi en desarrollo.

La configuración debe contemplar que Flutter puede ejecutarse desde diferentes plataformas durante el desarrollo.

No se debe asumir que `localhost` representa automáticamente al mismo equipo desde Android.

---

## 4. Prueba de integración

Debe existir una prueba que demuestre que la aplicación puede comunicarse con el backend.

La prueba puede utilizar un endpoint existente y seguro para este propósito.

No se debe modificar el backend únicamente para crear un endpoint de prueba.

La prueba debe verificar como mínimo que:

1. Flutter realiza una solicitud HTTP.
2. La solicitud llega correctamente al backend.
3. Se recibe una respuesta HTTP válida.
4. La capa de red procesa la respuesta correctamente.

Si una prueba contra el backend real no puede ejecutarse de forma confiable dentro de `flutter test`, debe existir una estrategia de testing apropiada para separar las pruebas unitarias de la comunicación real.

La comunicación real deberá verificarse manualmente durante la revisión del Issue.

---

## 5. Tests

Agregar tests para la nueva capa de red.

Como mínimo deben cubrir:

* solicitud exitosa;
* manejo de respuesta HTTP con error;
* manejo de error de conexión, cuando sea razonablemente testeable.

Los tests no deben depender obligatoriamente de Internet ni de un servidor externo para ejecutarse.

---

## 6. Arquitectura

La implementación debe respetar:

* arquitectura feature-first;
* separación entre `app`, `core` y `features`;
* responsabilidad de `core/network` como infraestructura reutilizable;
* Riverpod cuando corresponda para integración con el ciclo de vida/configuración de la aplicación.

No introducir una arquitectura diferente.

No crear una capa `domain` solamente para este Issue si no existe una necesidad real.

---

## 7. Seguridad

* No almacenar secretos en el código.
* No incluir credenciales.
* No incluir tokens JWT.
* No implementar autenticación todavía.
* No almacenar información sensible.
* La URL de desarrollo no debe contener credenciales.

La comunicación debe quedar preparada para que HTTPS sea utilizado en ambientes donde corresponda.

---

## 8. Fuera de alcance

Este Issue NO incluye:

* login;
* registro;
* JWT;
* almacenamiento seguro de tokens;
* logout;
* refresh tokens;
* interceptores de autenticación;
* manejo de `401` específico de sesión;
* roles;
* permisos;
* `/api/auth/me`;
* SQLite;
* offline;
* sincronización;
* notificaciones;
* funcionalidades CRM;
* cambios en el backend;
* despliegue;
* configuración de producción;
* CI/CD adicional;
* diseño visual.

---

## 9. Estructura esperada

La estructura final debe evolucionar aproximadamente hacia:

```text
lib/
├── app/
│   ├── app.dart
│   ├── router/
│   │   └── app_router.dart
│   └── theme/
│       └── app_theme.dart
│
├── core/
│   └── network/
│       └── ...
│
├── features/
│   └── home/
│       └── presentation/
│
└── main.dart
```

No es obligatorio utilizar exactamente estos nombres internos si existe una razón técnica válida.

No crear archivos vacíos únicamente para completar la estructura.

---

## 10. Verificación

Antes de considerar terminado el Issue:

```bash
flutter pub get
flutter analyze
flutter test
```

Todos deben finalizar correctamente.

También debe verificarse manualmente que Flutter pueda realizar una solicitud real contra la API de Travi en desarrollo.

---

## 11. Revisión

Durante la revisión del PR se comprobará:

* que la dependencia elegida sea apropiada;
* que la URL base esté centralizada;
* que el cliente HTTP sea reutilizable;
* que la capa de red no esté acoplada a una funcionalidad específica;
* que no existan abstracciones innecesarias;
* que los errores estén manejados de forma razonable;
* que los tests sean independientes y útiles;
* que no haya cambios fuera del alcance.

---

## 12. Resultado esperado

Al finalizar este Issue, Flutter debe disponer de una base de comunicación HTTP reutilizable contra la API de Travi.

El siguiente Issue podrá utilizar esta infraestructura para implementar autenticación sin tener que volver a resolver la comunicación HTTP desde cero.

La implementación debe ser sencilla y preparada para crecer conforme aparezcan nuevas funcionalidades, sin anticipar necesidades que todavía no forman parte del proyecto.
