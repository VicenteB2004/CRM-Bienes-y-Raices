# Ejecutar Travi CRM Mobile

Guía para preparar Flutter, ejecutar la aplicación y explorar las pantallas durante el desarrollo.

## Requisitos

- Flutter en el canal estable.
- Dart SDK `^3.10.7`, incluido con Flutter y requerido en `pubspec.yaml`.
- Android Studio y Android SDK para ejecutar en Android.
- Un emulador iniciado o un dispositivo conectado.

En Windows, instala Flutter siguiendo la guía oficial y agrega la carpeta `flutter\bin` al `PATH` del usuario. Abre una terminal nueva después de actualizar el `PATH`. No es necesario instalar Dart por separado.

Verifica la instalación:

```powershell
flutter --version
dart --version
flutter doctor -v
```

Si Flutter indica que faltan licencias de Android:

```powershell
flutter doctor --android-licenses
```

Verifica que se detecte el emulador o dispositivo:

```powershell
flutter devices
```

## Descargar dependencias

Desde la carpeta raíz del repositorio:

```powershell
flutter pub get
```

## Ejecutar la aplicación

Inicia un emulador o conecta un dispositivo y ejecuta:

```powershell
flutter run
```

Para seleccionar un dispositivo específico, reemplaza `emulator-5554` por el identificador que muestra `flutter devices`:

```powershell
flutter run -d emulator-5554
```

### URL del backend

Si el backend local escucha en el puerto `5131`, configura la URL al ejecutar.

Para Android Emulator, usa `10.0.2.2` para acceder al equipo anfitrión:

```powershell
flutter run --dart-define=API_BASE_URL=http://10.0.2.2:5131
```

Para ejecución en el equipo anfitrión, por ejemplo Windows Desktop o Chrome:

```powershell
flutter run --dart-define=API_BASE_URL=http://localhost:5131
```

La URL debe corresponder al entorno disponible. La aplicación puede abrirse sin el backend, pero las pantallas que solicitan datos no podrán cargarlos correctamente.

## Revisar errores y ejecutar pruebas

Ejecuta estos comandos desde la raíz del proyecto:

```powershell
flutter analyze
flutter test
```

Para comprobar la configuración del SDK y herramientas instaladas:

```powershell
flutter doctor -v
```

## Explorar las pantallas sin pasar por Splash y Login

La ruta inicial se define en `lib/app/router/app_router.dart`. Actualmente está configurada como:

```dart
initialLocation: splash,
```

Para abrir Home directamente durante el desarrollo, cámbiala temporalmente a:

```dart
initialLocation: AppShellDestination.home.path,
```

Guarda el archivo y reinicia la aplicación. En la terminal donde corre `flutter run`, pulsa `R` (mayúscula) para hacer hot restart, o detén y vuelve a ejecutar `flutter run`.

Desde la barra inferior puedes recorrer estas secciones:

| Sección | Ruta |
| --- | --- |
| Home | `/app/home` |
| Agenda | `/app/agenda` |
| Inmuebles | `/app/properties` |
| Clientes | `/app/clients` |
| Notificaciones | `/app/notifications` |
| Menú | `/app/menu` |

También están disponibles las rutas `/app/properties/new` y `/app/clients/new` para los formularios de creación. Los detalles usan las rutas `/app/properties/:id` y `/app/clients/:id`, reemplazando `:id` por un identificador existente.

Cuando termines de explorar, restaura:

```dart
initialLocation: splash,
```

La pantalla Splash redirige al Login. Cambiar la ruta inicial solo permite explorar la interfaz localmente: no crea una sesión, no evita la autorización de la API y no habilita datos protegidos. No mantengas este cambio en una versión distribuida.
