# Spec — Mobile Issue #1: Crear proyecto base Flutter

## 1. Información

**Proyecto:** Travi CRM Mobile
**Issue:** #1 — Crear proyecto base Flutter
**Tipo:** chore / setup
**Repositorio:** `travi-crm-mobile`

---

## 2. Objetivo

Preparar la aplicación Flutter base de Travi CRM siguiendo la arquitectura definida en:

`docs/architecture.md`

El resultado debe ser un proyecto Flutter funcional, limpio y preparado para comenzar el desarrollo por funcionalidades.

Este Issue establece únicamente la estructura técnica inicial de la aplicación.

---

## 3. Alcance

### Incluido

* Configuración base del proyecto Flutter.
* Estructura inicial `app/`, `core/` y `features/`.
* Configuración inicial de `MaterialApp` mediante la capa `app`.
* Configuración inicial del tema de la aplicación.
* Configuración inicial de navegación mediante GoRouter.
* Configuración inicial de Riverpod.
* Pantalla inicial de prueba.
* Configuración mínima necesaria para que la aplicación arranque correctamente.
* Creación de las carpetas y archivos base definidos por la arquitectura cuando sean necesarios.
* Mantener los directorios de plataformas generados por Flutter:

  * Android
  * iOS
  * Web
  * Linux
  * macOS
  * Windows
* Mantener funcionando los tests iniciales generados por Flutter o adaptarlos si la nueva estructura lo requiere.
* Actualizar documentación del repositorio si algún cambio de configuración lo requiere.

---

## 4. Fuera de alcance

No implementar en este Issue:

* Autenticación.
* Login.
* Registro de usuarios.
* JWT.
* Integración con la API.
* Clientes HTTP reales.
* Persistencia local.
* SQLite.
* Almacenamiento seguro de tokens.
* Roles o permisos.
* Usuarios.
* Propiedades.
* Clientes.
* Agenda.
* Notificaciones.
* Sincronización offline.
* Funcionalidades específicas de Wasi.
* Pantallas funcionales del CRM.
* Lógica de negocio.
* Diseño visual definitivo.
* Integración con backend.
* Configuración de producción.
* CI/CD móvil.

---

## 5. Arquitectura a respetar

La aplicación debe seguir la arquitectura **feature-first + core** definida en:

`docs/architecture.md`

La estructura inicial esperada es:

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
│   ├── config/
│   ├── constants/
│   ├── errors/
│   ├── network/
│   ├── storage/
│   ├── utils/
│   └── widgets/
│
├── features/
│   └── home/
│       └── presentation/
│
└── main.dart
```

No es obligatorio crear archivos vacíos únicamente para completar esta estructura.

Las carpetas deben crearse cuando exista una razón técnica para utilizarlas.

---

## 6. Dependencias

Agregar únicamente las dependencias necesarias para esta etapa.

### Riverpod

Utilizar Riverpod como sistema de gestión de estado y dependencias.

### GoRouter

Utilizar GoRouter para la navegación de la aplicación.

No agregar paquetes adicionales salvo que sean estrictamente necesarios para cumplir este Issue.

No actualizar dependencias existentes sin una razón relacionada con este Issue.

---

## 7. Entrada de la aplicación

`main.dart` debe mantenerse como punto de entrada de la aplicación.

Debe realizar únicamente la inicialización necesaria y delegar la construcción de la aplicación a `app/app.dart`.

La construcción de la aplicación no debe concentrarse en `main.dart`.

---

## 8. Aplicación

Crear `app/app.dart`.

Este archivo debe contener la configuración principal de la aplicación Flutter, incluyendo:

* `MaterialApp` / `MaterialApp.router`.
* Router.
* Theme.

La implementación debe ser sencilla y no introducir abstracciones innecesarias.

---

## 9. Navegación

Crear:

`lib/app/router/app_router.dart`

Debe existir una configuración inicial de GoRouter.

Debe existir al menos una ruta inicial funcional.

Por ejemplo:

```text
/
```

La pantalla inicial puede ser una pantalla simple que indique que Travi CRM Mobile está funcionando.

No implementar todavía:

* guards de autenticación;
* redirecciones por roles;
* rutas protegidas;
* deep links;
* navegación relacionada con funcionalidades del CRM.

Estas decisiones pertenecen a Issues posteriores.

---

## 10. Tema

Crear:

`lib/app/theme/app_theme.dart`

Definir únicamente una configuración inicial del tema de la aplicación.

Debe permitir centralizar posteriormente:

* colores;
* tipografía;
* estilos de botones;
* componentes;
* otros elementos visuales.

No intentar reproducir todavía el diseño completo de Wasi.

La referencia visual de Wasi será utilizada cuando se implementen las funcionalidades correspondientes.

---

## 11. Riverpod

Configurar Riverpod de manera que la aplicación pueda utilizar providers desde el inicio.

La raíz de la aplicación debe utilizar el mecanismo recomendado por Riverpod para proporcionar el estado/dependencias.

No crear providers de funcionalidades que todavía no existen.

No implementar estado global innecesario.

---

## 12. Pantalla inicial

Crear una pantalla inicial mínima.

Su objetivo es únicamente demostrar que:

1. Flutter inicia correctamente.
2. La estructura `app` funciona.
3. GoRouter funciona.
4. Riverpod está correctamente integrado.
5. El proyecto puede ejecutar una aplicación real.

La pantalla no representa todavía la pantalla final del CRM.

---

## 13. Tests

Mantener al menos una prueba automatizada que confirme que la aplicación base puede construirse y ejecutarse correctamente.

El test no debe depender de:

* backend;
* internet;
* base de datos;
* autenticación.

Los tests deben poder ejecutarse localmente mediante:

```bash
flutter test
```

---

## 14. Verificación

Antes de considerar terminado el Issue, ejecutar:

```bash
flutter analyze
```

y:

```bash
flutter test
```

También verificar que la aplicación arranca correctamente en Android.

Si el entorno disponible permite ejecutar la aplicación en otra plataforma, puede realizarse como verificación adicional, pero Android es la plataforma principal para este proyecto.

---

## 15. Git

No realizar:

* commits automáticos;
* push automático;
* creación de ramas automática;
* merge automático.

El desarrollo debe realizarse sobre la rama correspondiente al Issue:

```text
feature/flutter-base-project
```

El commit final deberá utilizar Conventional Commits.

Ejemplo:

```text
chore: setup Flutter project architecture
```

---

## 16. Criterios de aceptación

El Issue se considera terminado cuando:

* [ ] El proyecto Flutter continúa compilando correctamente.
* [ ] `lib/app/` existe y contiene la configuración principal.
* [ ] `lib/app/router/app_router.dart` contiene la configuración de GoRouter.
* [ ] `lib/app/theme/app_theme.dart` contiene el tema inicial.
* [ ] `lib/app/app.dart` contiene la configuración principal de la aplicación.
* [ ] `main.dart` delega la construcción de la aplicación.
* [ ] Riverpod está correctamente integrado.
* [ ] Existe una ruta inicial funcional.
* [ ] Existe una pantalla inicial funcional.
* [ ] `flutter analyze` termina sin errores.
* [ ] `flutter test` termina correctamente.
* [ ] La aplicación arranca correctamente en Android.
* [ ] No se implementaron funcionalidades fuera del alcance.
* [ ] No se agregaron dependencias innecesarias.
* [ ] No se modificaron versiones principales de paquetes sin justificación.
* [ ] No existen secretos o credenciales en el repositorio.
* [ ] El diff final contiene únicamente cambios relacionados con este Issue.

---

## 17. Notas para implementación

La implementación debe priorizar simplicidad.

No crear una arquitectura excesivamente compleja para una aplicación que todavía no tiene funcionalidades.

No crear repositorios, servicios, casos de uso, modelos de dominio o providers únicamente para demostrar que existen.

La arquitectura definida en `docs/architecture.md` es una guía para organizar el crecimiento de la aplicación, no una obligación de crear toda la infraestructura desde el primer Issue.

Las decisiones necesarias para autenticación, API, almacenamiento local y funcionalidades del CRM se definirán en sus respectivos Issues y Specs.
