# Spec — Flutter Inmuebles: ventana de listado

## 1. Objetivo

Implementar únicamente la **ventana principal de Inmuebles** de la aplicación Flutter de Travi CRM.

Esta ventana será el punto desde el cual el usuario podrá visualizar la cartera de inmuebles existentes en forma de tarjetas/listado.

El objetivo de este Issue es construir la interfaz visual del **listado de inmuebles** utilizando datos de demostración mientras la integración completa con el backend se desarrolla posteriormente.

---

## 2. Alcance exacto

Este Issue comprende exclusivamente:

* pantalla principal de Inmuebles;
* encabezado de la sección;
* búsqueda;
* filtros visuales;
* contador de resultados;
* ordenamiento visual;
* listado de inmuebles;
* tarjetas de inmueble;
* fotografías dentro de las tarjetas;
* información resumida del inmueble;
* estado de difusión;
* información resumida del encargado;
* características principales;
* botón visual `Ver detalles →`;
* barra de navegación inferior;
* adaptación visual a diferentes tamaños de pantalla.

### Importante

**Este Issue NO implementa la ventana de detalle de un inmueble.**

El botón `Ver detalles →` únicamente forma parte de la interfaz visual de la tarjeta.

No debe implementarse en este Issue:

* pantalla de detalle;
* `PropertyDetailPage`;
* `PropertyDetailsPage`;
* formulario o ficha técnica completa;
* navegación hacia una pantalla de detalle;
* lógica asociada al detalle;
* edición desde el detalle;
* eliminación desde el detalle;
* información ampliada del inmueble.

La **ventana de detalle del inmueble será desarrollada posteriormente en un Issue independiente**.

---

## 3. Encabezado

La pantalla debe mostrar:

* título `Inmuebles`;
* subtítulo descriptivo de la gestión comercial;
* selector visual de vista Lista/Mapa;
* botón `+`.

El botón `+` debe ser únicamente visual en este Issue.

No implementar todavía el flujo de creación de inmuebles.

### Vista Lista / Mapa

La vista principal de este Issue es **Lista**.

El selector Lista/Mapa puede mostrarse visualmente en el encabezado, pero **no es necesario implementar todavía la vista de mapa**.

No implementar:

* mapas;
* Google Maps;
* Mapbox;
* mapas satelitales;
* geolocalización;
* clustering;
* marcadores;
* búsqueda geográfica.

La implementación de la vista Mapa podrá realizarse en un Issue posterior.

---

## 4. Búsqueda y filtros

La pantalla debe incluir:

### Búsqueda

Barra de búsqueda con icono.

Visualmente debe estar preparada para buscar por:

* título;
* código;
* sector.

En esta etapa puede utilizar datos mock.

### Filtros

Incluir botón `Filtrar` con icono de controles.

Debe existir únicamente la representación visual necesaria para esta pantalla.

No implementar todavía un sistema completo de filtros conectado al backend.

### Resultados

Mostrar un contador similar a:

`Mostrando 38 inmuebles`

También puede existir una opción visual para ordenar por relevancia.

---

## 5. Lista de inmuebles

La pantalla debe mostrar una lista vertical de tarjetas.

Cada tarjeta representa un inmueble.

Las tarjetas deben poder desplazarse mediante scroll.

La cantidad de inmuebles mostrados debe provenir de los datos disponibles para la pantalla.

---

## 6. Tarjeta de inmueble

Cada tarjeta debe contener únicamente información resumida.

### 6.1 Fotografías

Mostrar:

* fotografía principal;
* carrusel de fotografías;
* indicador `1/6`;
* indicadores de posición;
* botón `Etiquetar`;
* botón de opciones `⋮`.

Estos elementos forman parte exclusivamente de la tarjeta.

No implementar todavía la gestión real de fotografías.

### 6.2 Información comercial

Mostrar:

* título;
* precio;
* código;
* estado de difusión.

Ejemplo:

`ALQUILER DE SUITE EN URDESA CENTRAL`

`$650 / mes`

`Cód: TRV-8492`

`Inactivo para difusión`

Otro inmueble puede mostrar:

`Activo en portales`

### 6.3 Descripción

Mostrar un extracto breve de la descripción del inmueble.

No mostrar en esta pantalla la descripción completa.

### 6.4 Ubicación

Mostrar:

* icono de ubicación;
* sector;
* ciudad;
* país.

Ejemplo:

`Urdesa Central, Guayaquil, Ecuador`

### 6.5 Encargado

Mostrar:

* avatar;
* nombre del asesor;
* acción visual de llamada;
* acción visual de chat.

Ejemplo:

`Carlos Arcentales`

Las acciones pueden ser únicamente visuales mientras no exista la funcionalidad correspondiente.

### 6.6 Características

Mostrar badges para:

* habitaciones;
* baños;
* garaje;
* superficie.

Ejemplo:

`1 Hab` · `1 Baño` · `1 Garaje` · `58 m²`

### 6.7 Acción

Mostrar:

`Ver detalles →`

Este botón **no debe abrir ni implementar una pantalla de detalle en este Issue**.

Puede quedar sin acción o preparado para futura integración.

---

## 7. Datos mock

La pantalla utilizará datos mock mientras no exista una fuente completa de datos desde backend.

Los datos pueden contener:

* título;
* imágenes;
* precio;
* código;
* estado;
* descripción corta;
* ubicación;
* asesor;
* avatar;
* habitaciones;
* baños;
* garaje;
* superficie.

Los datos mock deben estar separados de la UI y no deben convertirse en reglas de negocio.

No modificar el modelo de backend únicamente para satisfacer esta pantalla.

---

## 8. Navegación inferior

Mantener la navegación inferior existente.

Cuando el usuario se encuentre en Inmuebles, la sección correspondiente debe aparecer activa.

Los iconos de la navegación inferior deben diferenciarse visualmente de Wasi.

No modificar:

* colores globales;
* tipografías;
* estructura general de navegación;

salvo los cambios estrictamente necesarios para sustituir los iconos solicitados.

---

## 9. Diseño visual

Mantener la identidad visual actualmente definida para Travi:

* colores existentes;
* tipografías existentes;
* espaciados y estilos existentes cuando sean reutilizables;
* componentes existentes.

No realizar un rediseño general de la aplicación.

Wasi se utiliza únicamente como referencia funcional.

No copiar:

* iconografía;
* diseño de tarjetas;
* navegación;
* componentes visuales;
* composición exacta.

La pantalla debe mantener una identidad propia de Travi.

---

## 10. Arquitectura

Respetar la arquitectura actual del proyecto Flutter.

Reutilizar los componentes, temas y patrones existentes.

No introducir:

* Clean Architecture nueva;
* Repository Pattern innecesario;
* nuevos frameworks;
* nuevas dependencias sin necesidad;
* refactors generales.

La implementación debe integrarse con la estructura existente.

---

## 11. Fuera de alcance

Queda explícitamente fuera de este Issue:

* pantalla de detalle del inmueble;
* ficha técnica completa;
* creación de inmueble;
* edición de inmueble;
* eliminación de inmueble;
* mapa funcional;
* geolocalización;
* filtros conectados al backend;
* búsqueda conectada al backend;
* integración real con API;
* carga de fotografías;
* almacenamiento de fotografías;
* publicación en portales;
* sincronización con Wasi;
* chat;
* llamadas;
* notificaciones;
* permisos;
* roles;
* clientes relacionados;
* propietarios;
* comisiones;
* historial;
* cualquier otra lógica de negocio no necesaria para representar el listado.

---

## 12. Criterios de aceptación

* Existe una pantalla principal de Inmuebles.
* La pantalla muestra una lista de inmuebles.
* Cada inmueble se representa mediante una tarjeta.
* Las tarjetas muestran la información resumida definida en esta Spec.
* Existe búsqueda visual.
* Existe filtro visual.
* Existe contador de resultados.
* Existe ordenamiento visual.
* Existe carrusel visual de fotografías.
* Existe estado de difusión.
* Existe información resumida del encargado.
* Existe información resumida de características.
* Existe el botón `Ver detalles →` únicamente como elemento visual.
* No existe una pantalla de detalle implementada como parte de este Issue.
* No existe navegación hacia una pantalla de detalle implementada como parte de este Issue.
* El selector Lista/Mapa puede estar presente visualmente, pero la vista Mapa no se implementa.
* La navegación inferior mantiene Inmuebles/Propiedades como sección activa.
* Los iconos de navegación inferior son diferentes a los de Wasi.
* Se mantienen los colores y tipografías actuales.
* No se modifican funcionalidades ajenas a este Issue.
* La aplicación no presenta errores de overflow en los tamaños soportados.

---

## 13. Verificación

Ejecutar:

```bash
flutter analyze
flutter test
```

Además, verificar visualmente:

* apertura de la pantalla;
* scroll de la lista;
* carrusel de fotografías;
* búsqueda;
* botón de filtros;
* contador;
* tarjetas;
* estados de difusión;
* navegación inferior;
* adaptación a diferentes tamaños de pantalla;
* ausencia de overflow.

Verificar específicamente que:

**NO se haya implementado la pantalla de detalle del inmueble.**

---

## 14. Git

No realizar operaciones Git.

No:

* hacer commit;
* hacer push;
* crear Pull Request;
* hacer merge;
* cambiar de rama;
* eliminar ramas;
* cerrar Issues.

El trabajo debe quedar preparado para revisión.
