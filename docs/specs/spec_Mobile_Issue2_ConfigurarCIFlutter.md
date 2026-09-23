## Objetivo

Configurar integración continua (CI) para el proyecto Travi CRM Mobile mediante GitHub Actions.

El CI debe validar automáticamente que el proyecto Flutter pueda instalar sus dependencias, pasar el análisis estático y ejecutar correctamente los tests.

## Alcance

### Incluido

* Crear `.github/workflows/flutter.yml`.
* Configurar un entorno Ubuntu para GitHub Actions.
* Configurar Flutter estable.
* Ejecutar `flutter pub get`.
* Ejecutar `flutter analyze`.
* Ejecutar `flutter test`.
* Ejecutar el workflow en:

  * `main`
  * ramas `feature/**`
  * Pull Requests dirigidos a `main`.

### Fuera de alcance

* Build de APK.
* Build de iOS.
* Publicación en Play Store.
* Publicación en App Store.
* Firma de aplicaciones.
* Firebase.
* Deploy.
* CD.
* Tests instrumentados.
* Tests en dispositivos físicos.
* Secrets.
* Nuevas dependencias de la aplicación.
* Cambios en la arquitectura Flutter.
* Cambios en funcionalidades existentes.

## Requisitos técnicos

El workflow debe:

1. Ejecutarse sobre Ubuntu.
2. Obtener el código del repositorio.
3. Configurar Flutter estable.
4. Obtener las dependencias con `flutter pub get`.
5. Ejecutar `flutter analyze`.
6. Ejecutar `flutter test`.
7. Detener el workflow si alguna validación falla.
8. Mantener una configuración sencilla y fácil de mantener.

No es necesario instalar Android SDK manualmente salvo que la acción seleccionada lo requiera para las validaciones definidas.

## Criterios de aceptación

* Existe `.github/workflows/flutter.yml`.
* GitHub Actions puede obtener correctamente el repositorio.
* Flutter se configura correctamente.
* `flutter pub get` termina correctamente.
* `flutter analyze` termina correctamente.
* `flutter test` termina correctamente.
* El workflow funciona realmente en GitHub Actions.
* El workflow no modifica el código de la aplicación.
* No se agregan dependencias innecesarias al proyecto.
* No se agregan secretos ni credenciales.
* No se implementa CD.
* El diff contiene únicamente los cambios necesarios para CI.

## Git

Rama:

`chore/flutter-ci`

Commit sugerido:

`ci: add Flutter GitHub Actions workflow`

No realizar commit, push, merge ni creación de Pull Request automáticamente.

## Verificación

Antes de finalizar:

```bash
flutter analyze
flutter test
```

Además, revisar:

```bash
git status
git diff
```

para comprobar que solamente existen cambios relacionados con el CI.

## Resultado esperado

El repositorio debe contar con una validación automática que permita detectar errores de análisis o tests antes de integrar cambios a `main`.
