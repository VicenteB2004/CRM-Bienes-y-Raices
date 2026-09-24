# Spec — Mobile Issue 6: Shell principal y navegación inferior

## Objetivo

Implementar la estructura principal de navegación de la aplicación móvil Travi CRM.

La aplicación debe contar con un shell persistente que mantenga visible la barra de navegación inferior mientras el usuario navega entre las principales secciones del sistema.

Este Issue establece la estructura de navegación que utilizarán los módulos posteriores, pero no implementa la funcionalidad de negocio de cada módulo.

## Contexto

La navegación definida para Travi CRM está basada en el levantamiento funcional realizado sobre la aplicación de referencia y en el diseño visual definido para el proyecto.

La navegación principal está compuesta por seis secciones:

1. Home
2. Agenda
3. Inmuebles
4. Clientes
5. Notificaciones
6. Menú

La barra debe estar preparada para crecer posteriormente sin tener que modificar nuevamente la arquitectura principal de navegación.

## Estructura de navegación

### 1. Home

* Icono: `home`
* Etiqueta: `Home`
* Debe mostrar la pantalla Home actualmente existente.
* Es la sección inicial después del acceso a la aplicación.

### 2. Agenda

* Icono: `calendar_today` o `calendar_month`
* Etiqueta: `Agenda`
* En este Issue solamente debe existir la pantalla placeholder.
* No implementar eventos, citas, filtros, recordatorios ni lógica de agenda.

### 3. Inmuebles

* Icono: `domain` o `apartment`
* Etiqueta: `Inmuebles`
* En este Issue solamente debe existir la pantalla placeholder.
* No implementar propiedades, búsqueda, filtros, mapas, creación ni edición de inmuebles.

### 4. Clientes

* Icono: `group`
* Etiqueta: `Clientes`
* En este Issue solamente debe existir la estructura de navegación hacia la sección.
* No implementar todavía la lista de clientes ni el formulario de registro.
* La funcionalidad de clientes será implementada en Issues posteriores.

### 5. Notificaciones

* Icono: `notifications`
* Etiqueta: `Notificaciones`
* En este Issue solamente debe existir la pantalla placeholder.
* No implementar todavía notificaciones reales, push notifications, contadores ni preferencias.

### 6. Menú

* Icono: `menu`
* Etiqueta: `Menú`
* En este Issue solamente debe existir la pantalla placeholder.
* No implementar todavía configuración, perfil, preferencias, administración ni cierre de sesión desde esta sección.

## Diseño visual

La navegación debe respetar el sistema visual definido en:

`docs/specs/design-system.md`

### Colores

Estado activo:

```text
#001A4D
```

Estado inactivo:

Utilizar un gris neutro definido por el sistema visual existente, manteniendo contraste y legibilidad.

No crear nuevos colores fuera del sistema visual sin justificación.

### Distribución

La barra debe utilizar una distribución equilibrada de seis elementos.

La referencia de diseño contempla una pantalla móvil de aproximadamente 390 px de ancho y debe permitir interacción cómoda con una sola mano.

Cada elemento debe contener:

* Icono.
* Etiqueta.
* Estado visual activo/inactivo.

No deben aparecer elementos cortados, superpuestos o con etiquetas ilegibles.

## Shell persistente

La navegación inferior debe formar parte del shell principal de la aplicación.

Debe permanecer visible mientras el usuario cambia entre:

* Home
* Agenda
* Inmuebles
* Clientes
* Notificaciones
* Menú

No se debe duplicar la barra individualmente dentro de cada pantalla.

La arquitectura debe permitir posteriormente reemplazar cada placeholder por su implementación real sin tener que reconstruir el shell.

## Integración con el flujo actual

El flujo actual es:

```text
Splash
  ↓
Login
  ↓
Home
```

Después de este Issue debe convertirse en:

```text
Splash
  ↓
Login
  ↓
Shell principal
  ↓
Home
```

Desde Home el usuario debe poder cambiar entre las seis secciones.

El Splash y Login existentes no deben modificarse salvo que sea estrictamente necesario para integrar el nuevo shell.

## Router

Utilizar el sistema de navegación existente basado en GoRouter.

No introducir otro sistema de navegación.

La estructura debe permitir rutas claras para las seis secciones.

No implementar todavía guards adicionales, permisos por rol ni autorización específica por módulo.

La autenticación y autorización continúan siendo responsabilidad del backend y de los mecanismos ya implementados.

## Placeholders

Las cinco secciones todavía no implementadas deben tener una pantalla placeholder sencilla y coherente con Travi.

Ejemplo conceptual:

```text
Agenda

Esta sección estará disponible próximamente.
```

El texto exacto puede adaptarse al diseño visual.

Los placeholders deben servir para demostrar que la navegación funciona, pero no deben simular funcionalidades que todavía no existen.

## Arquitectura

Respetar la arquitectura actual del proyecto.

Mantener la organización feature-first existente.

No introducir una arquitectura diferente.

Si la solución requiere componentes compartidos para el shell o navegación, colocarlos en una ubicación coherente con la arquitectura existente.

No crear capas de dominio, repositorios o servicios que no sean necesarios para este Issue.

## Fuera de alcance

No implementar:

* Lista de clientes.
* Registro de clientes.
* Edición de clientes.
* Eliminación de clientes.
* API de clientes.
* Agenda funcional.
* Inmuebles funcionales.
* Notificaciones reales.
* Push notifications.
* Menú funcional.
* Perfil completo.
* Configuración.
* Logout nuevo.
* Roles.
* Permisos.
* MFA.
* Refresh tokens.
* Offline/sincronización.
* Cambios en backend.
* Cambios en autenticación.
* Cambios en JWT.
* Cambios en infraestructura.
* Refactors generales.

## Tests

Agregar o modificar tests para verificar como mínimo:

1. El shell se renderiza correctamente.
2. Home aparece como sección inicial.
3. Las seis opciones de navegación están presentes.
4. La sección activa tiene el estado visual correspondiente.
5. Es posible navegar a cada una de las seis secciones.
6. Cada sección muestra su pantalla correspondiente.
7. La barra permanece presente al cambiar de sección.
8. Los tests existentes continúan funcionando.

## Verificación

Ejecutar:

```bash
flutter analyze
flutter test
```

Ambos deben finalizar correctamente.

Realizar además una prueba manual en Android verificando:

* Splash → Login → Home.
* Barra inferior visible.
* Navegación entre las seis secciones.
* Estado activo/inactivo.
* Correcta visualización en una pantalla móvil.
* Ningún desbordamiento horizontal o vertical.

## Git

El agente no debe realizar operaciones Git.

No debe:

* hacer commit;
* hacer push;
* crear Pull Request;
* hacer merge;
* cambiar de rama;
* eliminar ramas;
* cerrar Issues.

La rama debe ser creada antes de iniciar la implementación.

El commit, push y Pull Request serán realizados después de revisar los cambios.
