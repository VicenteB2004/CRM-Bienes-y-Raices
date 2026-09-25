# Spec — Mobile: Clientes — Lista funcional

## Objetivo

Implementar la pantalla de **Clientes** en la aplicación móvil de Travi CRM, utilizando datos reales del backend mediante `GET /api/clients`.

La pantalla debe seguir la referencia visual definida para Travi CRM, pero únicamente debe mostrar información que actualmente exista y esté disponible en el backend.

El objetivo de este Issue es dejar funcional el flujo principal de consulta de clientes para la presentación del proyecto.

## Referencias

Antes de implementar, revisar:

1. `AGENTS.md`, si existe.
2. `docs/project-context.md`, si existe.
3. `docs/architecture.md`, si existe.
4. La estructura actual del proyecto Flutter.
5. El sistema de navegación existente.
6. El sistema de tema y colores existente.
7. La integración actual con el backend.
8. Los modelos/repositorios existentes relacionados con autenticación y API.

No asumir que la documentación coincide exactamente con el código actual. Verificar primero la implementación existente.

---

# Alcance

## 1. Pantalla Clientes

La pantalla debe estar integrada en la navegación existente de la aplicación.

Debe conservar el sistema de navegación inferior actual.

La sección debe identificarse como:

**Clientes**

La pantalla tendrá inicialmente dos vistas:

* Lista
* Conjunto

La vista **Lista** será la funcional y prioritaria para este Issue.

La vista **Conjunto** puede quedar preparada visualmente para navegación futura, pero no se debe implementar el pipeline completo en este Issue.

---

# 2. Vista Lista

La referencia visual contempla:

* Título `Clientes`.
* Selector entre `Lista` y `Conjunto`.
* Botón `+`.
* Barra de búsqueda.
* Botón `Filtrar`.
* Indicador del total de clientes.
* Lista agrupada alfabéticamente.

La implementación debe mantener esta estructura visual utilizando el sistema de diseño existente de Travi.

## 2.1 Selector Lista / Conjunto

Debe existir un selector visual:

```text
Lista | Conjunto
```

`Lista` debe aparecer como la vista activa.

Al seleccionar `Conjunto`, no es necesario implementar todavía el pipeline completo.

No crear un segundo recurso de backend para `Conjunto`.

Ambas vistas representan el mismo recurso `Client`.

---

# 3. Botón de creación

Debe existir el botón `+` junto al encabezado.

Para este Issue no es obligatorio implementar el formulario completo de creación si todavía no existe la pantalla correspondiente.

Si el flujo de creación no está implementado, el botón debe quedar preparado para navegación futura sin inventar una funcionalidad adicional.

No crear un nuevo endpoint de backend.

---

# 4. Consulta de clientes

La pantalla debe consumir:

```http
GET /api/clients
```

La llamada debe realizarse utilizando la arquitectura existente:

```text
ClientsScreen
    ↓
Riverpod Provider
    ↓
ClientsRepository
    ↓
ApiClient
    ↓
GET /api/clients
```

No realizar llamadas HTTP directamente desde la pantalla.

No crear una segunda implementación de `ApiClient`.

Debe utilizarse el token de autenticación existente.

---

# 5. Modelo de datos

El modelo móvil debe representar la respuesta real de:

```http
GET /api/clients
```

Actualmente el backend proporciona información como:

* `id`
* `firstName`
* `lastName`
* `clientType`
* `status`
* `funnel`
* `phone`
* `landlinePhone`
* `email`
* `allowEmail`
* `address`
* `managerUserId`
* `createdAt`

No agregar campos que no estén presentes en la respuesta actual.

---

# 6. Tarjeta de cliente

Cada cliente debe mostrarse mediante una tarjeta.

La tarjeta debe mostrar únicamente información disponible.

### Información principal

* Nombre completo.
* Ubicación utilizando los datos disponibles (`address`).
* Tipo de cliente.
* Fecha de regist
