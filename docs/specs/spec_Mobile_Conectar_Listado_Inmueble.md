# SPEC — Mobile Inmuebles: listado conectado a la API

**Identificador:** SPEC-Mobile-Inmuebles-API-Listado  
**Módulo:** Inmuebles  
**Repositorio:** `travi_crm_mobile`  
**Estado:** Propuesta para revisión  
**Tipo:** Integración con API existente

## 1. Objetivo

Sustituir los datos simulados del listado de Inmuebles por datos reales obtenidos desde el backend de Travi CRM.

La implementación debe reutilizar la infraestructura HTTP, autenticación, manejo de errores y patrones de estado existentes en la aplicación Flutter.

Se debe conservar el diseño actual siempre que sea compatible con los datos reales. Los campos que el backend no proporciona se retirarán temporalmente de las tarjetas.

## 2. Contexto actual

La pantalla de Inmuebles utiliza datos de `MockProperties.all` y filtra los resultados localmente.

Las tarjetas muestran información que no está disponible en el contrato actual del backend, como precio, fotografías, asesor responsable y estado de difusión.

El backend dispone de los siguientes endpoints:

- `GET /api/properties`: listado paginado.
- `GET /api/properties/{id}`: detalle de un inmueble.

Ambos endpoints requieren autenticación.

Esta especificación cubre exclusivamente el listado. El detalle y la creación se implementarán en especificaciones independientes.

## 3. Contrato de integración

### 3.1. Solicitud

**Endpoint:** `GET /api/properties`

**Autenticación:** token de acceso mediante la infraestructura existente de `ApiClient`.

Parámetros de consulta:

| Parámetro | Tipo | Valor predeterminado | Restricción |
|---|---|---|---|
| `Page` | Entero | `1` | Mayor o igual a 1 |
| `PageSize` | Entero | `10` | Entre 1 y 100 |
| `Search` | Texto opcional | Sin valor | Su comportamiento actual está limitado al código numérico exacto |

La primera carga debe utilizar la paginación predeterminada o enviar explícitamente `Page=1` y `PageSize=10`.

La paginación y la búsqueda avanzada no deben ampliarse en esta especificación.

### 3.2. Respuesta paginada

La respuesta contiene la siguiente estructura:

- `Items`: lista de inmuebles.
- `Page`: número de página.
- `PageSize`: cantidad de registros solicitados.
- `TotalItems`: cantidad total de registros.
- `TotalPages`: cantidad total de páginas.

El modelo Flutter debe interpretar correctamente los nombres y tipos devueltos por la API.

### 3.3. Campos disponibles por inmueble

El modelo de respuesta debe contemplar los campos del DTO real:

- `Id`
- `Code`
- `Title`
- `PropertyType`
- `BusinessTypes`
- `Availability`
- `Label`
- `PhysicalStatus`
- `Country`
- `Province`
- `City`
- `Locality`
- `Zone`
- `PostalCode`
- `Address`
- `Latitude`
- `Longitude`
- `OfficialIdentifier`
- `YearBuilt`
- `Bedrooms`
- `Bathrooms`
- `HalfBathrooms`
- `Garages`
- `Floor`
- `PrivateArea`
- `BuiltArea`
- `TotalArea`
- `AreaUnit`
- `Features`
- `CreatedAt`

Los campos que pueden ser nulos en el contrato deben representarse como opcionales en Dart.

Las enumeraciones deben interpretarse de acuerdo con los valores de texto que devuelve el backend. No se deben convertir a números ni asumir nombres alternativos sin verificar el contrato.

Las características contienen `Id`, `Name` y `Category`.

### 3.4. Información que no está disponible

No se deben inventar ni conservar valores simulados para:

- Precio y periodicidad del precio.
- Fotografías.
- Asesor responsable y datos de contacto.
- Estado de difusión en portales.
- Descripción comercial que no provenga de la API.

Estos campos se retirarán de la tarjeta durante esta etapa.

## 4. Alcance funcional

### 4.1. Modelo de datos

Crear o adaptar los modelos necesarios para representar la respuesta paginada y los inmuebles.

El modelo debe coincidir con el contrato del backend. No debe incorporar campos comerciales inexistentes en el DTO.

Se deben manejar de forma segura los campos opcionales y las listas de características y tipos de negocio.

### 4.2. Repositorio

Crear el repositorio de Inmuebles o adaptar el existente para consultar `GET /api/properties`.

Debe:

- Utilizar el `ApiClient` existente.
- Aprovechar la autenticación y configuración centralizada de la URL base.
- Convertir la respuesta JSON a modelos tipados.
- Propagar o transformar los errores utilizando los mecanismos existentes de la aplicación.
- No crear un segundo cliente HTTP.
- No incluir datos simulados como alternativa silenciosa cuando falle la API.

### 4.3. Estado de la pantalla

Implementar el controlador necesario siguiendo el patrón utilizado por el módulo de Clientes.

La pantalla debe distinguir los siguientes estados:

1. **Carga:** mostrar una indicación visual mientras se obtiene la respuesta.
2. **Datos disponibles:** mostrar los inmuebles recibidos.
3. **Lista vacía:** mostrar un mensaje cuando la API no devuelva registros.
4. **Error:** mostrar un mensaje comprensible y permitir reintentar la solicitud.

Un error no debe interpretarse como una lista vacía.

No se debe mostrar información técnica interna al usuario final.

### 4.4. Tarjetas del listado

Adaptar `PropertyCard` para que represente los datos disponibles en el backend.

Mantener, cuando corresponda, los elementos visuales existentes:

- Título.
- Código del inmueble.
- Tipo de inmueble.
- Ubicación disponible.
- Características físicas.
- Características adicionales.
- Tipos de negocio.
- Estado y etiqueta del inmueble, cuando su representación sea clara y esté respaldada por los valores reales.

Retirar los elementos que requieren información no disponible en la API.

No se debe simular una fotografía, precio, asesor o estado de difusión.

Si un dato opcional no está disponible, la tarjeta debe omitirlo sin mostrar textos como `null`, valores ficticios ni espacios innecesarios.

La adaptación no debe introducir cambios globales en el sistema de diseño.

### 4.5. Búsqueda y paginación

La búsqueda por título, código y sector no forma parte de esta especificación.

El backend actual solo aplica `Search` cuando el valor es un código numérico. Los demás valores no generan un filtro textual.

Por tanto:

- No se debe filtrar localmente solo la página recibida y presentarla como si fuera una búsqueda global.
- No se debe implementar paginación infinita ni carga de páginas adicionales en esta etapa.
- La búsqueda avanzada y su comportamiento visual definitivo quedan pendientes de una especificación posterior.
- No se debe modificar el backend para ampliar la búsqueda dentro de este Issue.

El estado transitorio del control de búsqueda debe resolverse con el menor cambio visual posible, sin presentar como funcional una búsqueda que no está implementada.

### 4.6. Navegación

Mantener el comportamiento actual del shell y de la navegación de la aplicación.

No implementar la navegación al detalle desde las tarjetas en esta etapa. Esa funcionalidad pertenece a la especificación del detalle del inmueble.

## 5. Archivos y áreas que se deben revisar

OpenCode debe inspeccionar los archivos existentes antes de decidir qué crear o modificar.

### Inmuebles

- `lib/features/properties/data/mock/mock_properties.dart`
- `lib/features/properties/data/models/property.dart`
- `lib/features/properties/presentation/screens/properties_screen.dart`
- `lib/features/properties/presentation/widgets/property_card.dart`
- `lib/features/properties/presentation/widgets/property_photo_carousel.dart`
- `lib/features/properties/presentation/utils/property_formatters.dart`

### Infraestructura y patrón de referencia

- `lib/core/network/api_client.dart`
- `lib/core/network/api_config.dart`
- `lib/core/network/api_exception.dart`
- `lib/features/clients/data/clients_repository.dart`
- `lib/features/clients/data/models/client.dart`
- `lib/features/clients/presentation/providers/clients_controller.dart`

### Pruebas existentes

- `test/features/properties/properties_screen_test.dart`
- `test/features/properties/property_card_test.dart`
- `test/features/properties/property_formatters_test.dart`
- `test/features/properties/properties_layout_test.dart`

Los nombres anteriores son referencias de inspección, no una lista obligatoria de archivos que deban modificarse todos. Se deben conservar los componentes reutilizables y limitar los cambios a lo necesario.

## 6. Criterios de aceptación

- [ ] El listado obtiene los datos desde `GET /api/properties`.
- [ ] La solicitud utiliza el `ApiClient` y la autenticación existentes.
- [ ] La respuesta paginada se interpreta correctamente.
- [ ] Los inmuebles se representan mediante modelos tipados que coinciden con el contrato del backend.
- [ ] Los campos opcionales se procesan sin errores.
- [ ] La pantalla muestra estados de carga, datos, lista vacía y error.
- [ ] El usuario puede reintentar una solicitud fallida.
- [ ] Las tarjetas muestran exclusivamente información respaldada por los datos reales.
- [ ] Se retiran precio, fotografías, asesor y difusión simulados.
- [ ] No se muestran datos de `MockProperties` como respaldo silencioso.
- [ ] Se conserva el sistema de diseño y la navegación actual.
- [ ] No se implementan detalle, creación, edición, eliminación, mapa ni nuevas funciones comerciales.
- [ ] Se agregan únicamente las pruebas necesarias para este alcance.
- [ ] El análisis estático y las pruebas pertinentes terminan correctamente.

## 7. Pruebas necesarias

Crear o adaptar pruebas para comprobar:

1. Interpretación de una respuesta paginada válida.
2. Conversión correcta de los campos y enumeraciones del inmueble.
3. Comportamiento del repositorio ante una respuesta válida y ante errores.
4. Presentación del estado de carga.
5. Presentación de inmuebles recibidos desde el controlador.
6. Presentación de la lista vacía.
7. Presentación del error y disponibilidad de reintento.
8. Ausencia de los campos simulados que se han retirado.
9. Ausencia de errores de desbordamiento en los tamaños de pantalla ya cubiertos por las pruebas existentes.

No se deben crear pruebas redundantes ni pruebas para funcionalidades fuera de alcance.

## 8. Restricciones para OpenCode

- Implementar exclusivamente lo definido en esta especificación.
- No modificar el backend.
- No modificar el contrato de la API.
- No crear un segundo cliente HTTP.
- No introducir nuevas dependencias salvo que sean imprescindibles y estén justificadas.
- No cambiar colores, tipografías ni reglas globales del sistema de diseño.
- No implementar el detalle ni el formulario de creación.
- No hacer commit, push, crear ramas, cambiar de rama, crear PR, hacer merge ni ejecutar otras operaciones de Git.
- No realizar cambios ajenos al Issue.
- No declarar una funcionalidad como terminada si solo tiene una representación visual.

## 9. Validación y cierre

Al terminar, OpenCode debe entregar un informe con:

- Resumen de lo implementado.
- Archivos creados y modificados.
- Pruebas ejecutadas y sus resultados.
- Resultado del análisis estático.
- Limitaciones pendientes.
- Cualquier discrepancia encontrada entre la respuesta real de la API y esta especificación.

La revisión del diff, la aprobación y las operaciones de Git quedan a cargo del responsable del proyecto.

**Fin de la especificación.**