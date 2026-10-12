# SPEC-009 — Adaptar la búsqueda de inmuebles en Flutter

## Objetivo

Actualizar la búsqueda de inmuebles en la aplicación móvil Travi CRM para aprovechar la búsqueda parcial implementada en el backend mediante `GET /api/properties`.

La búsqueda deberá permitir encontrar inmuebles por código, título, dirección y ciudad, mostrando resultados acordes con el texto ingresado.

## 1. Contexto técnico

Repositorio Flutter:

`~/Documentos/AndroidProjects/travi_crm_mobile`

El backend ya admite coincidencias parciales e insensibles a mayúsculas y minúsculas en los campos definidos.

La pantalla principal de inmuebles ya cuenta con búsqueda con debounce de 400 ms y envío del parámetro `Search` al backend. El controlador reinicia la página a la primera al cambiar la búsqueda.

Antes de modificar código, inspecciona la implementación actual para confirmar estos comportamientos y detectar cualquier limitación real.

## 2. Comportamiento esperado

- La búsqueda debe permitir introducir códigos completos o parciales, títulos y términos de dirección o ciudad.
- La consulta debe enviarse al backend utilizando el parámetro existente `Search`.
- Se debe mantener el debounce actual de 400 ms, salvo que exista un defecto demostrado.
- Al cambiar el texto, la búsqueda debe comenzar desde la primera página.
- Los resultados mostrados deben corresponder a la última búsqueda realizada.
- Si no hay coincidencias, se mostrará un estado vacío que explique que no se encontraron inmuebles y permita modificar la búsqueda.
- Mientras se procesa una búsqueda, se conservará el indicador de carga o el comportamiento de carga que ya utiliza la pantalla.
- Si ocurre un error de red o de API, se mantendrá el tratamiento de errores existente, sin mostrar el error como si fuera una búsqueda sin resultados.
- Limpiar el campo de búsqueda deberá recuperar el listado sin filtros.

## 3. Interfaz

Revisa la pantalla principal de inmuebles y actualiza los textos que todavía sugieran que solo se puede buscar por código.

El campo de búsqueda deberá tener un texto orientativo como:

`Buscar por código, título o ubicación`

El estado vacío deberá reflejar que la búsqueda puede abarcar distintos campos. Evita mensajes que indiquen que solo se busque otro código.

Conserva el diseño visual, los componentes, los colores, el espaciado y los patrones existentes en la aplicación. No rediseñes la pantalla.

## 4. Integración y arquitectura

Respeta la arquitectura actual del proyecto:

- Feature-first.
- Riverpod.
- Controller y repositorio existentes.
- `ApiClient` y modelos actuales.
- Contrato existente del endpoint `GET /api/properties`.

No agregues filtros locales sobre los resultados recibidos, porque el filtrado debe ejecutarse en el backend y la lista podría contener solamente una página.

No agregues parámetros nuevos ni cambies el contrato de la API.

## 5. Pruebas

Inspecciona las pruebas actuales de búsqueda de inmuebles y adapta o agrega únicamente las necesarias para verificar:

1. El texto introducido se envía al repositorio como parámetro de búsqueda.
2. Cambiar el texto reinicia la paginación a la primera página.
3. Limpiar la búsqueda solicita el listado sin filtro.
4. El estado vacío se presenta cuando la API devuelve cero resultados.
5. Los errores se siguen tratando como errores y no como resultados vacíos.
6. El debounce existente continúa funcionando correctamente, si está cubierto por las pruebas actuales.

Utiliza los patrones de pruebas y las herramientas existentes en el proyecto. No agregues dependencias ni suites innecesarias.

## 6. Fuera de alcance

- Cambios en el backend o la base de datos.
- Cambios en endpoints o contratos.
- Implementar paginación por desplazamiento (`loadMore`).
- Cambiar el tamaño de página.
- Agregar filtros nuevos.
- Modificar la pantalla de detalle de inmuebles.
- Refactorizar módulos no relacionados.
- Rediseñar la pantalla o agregar funcionalidades adicionales.

## 7. Restricciones para OpenCode

- Trabajar exclusivamente en el repositorio Flutter.
- Inspeccionar primero la implementación y las pruebas existentes.
- Modificar únicamente los archivos necesarios para esta tarea.
- No realizar operaciones de Git: no crear ni cambiar ramas, commits, push, PR o merge.
- No descartar, revertir ni sobrescribir cambios existentes.
- No modificar archivos del backend.
- No agregar dependencias nuevas.
- Si la implementación ya cumple un requisito, no la cambies sin una razón demostrable.
- Crear solo las pruebas necesarias para validar el alcance.

## 8. Validación

Al finalizar:

1. Ejecutar `flutter analyze`.
2. Ejecutar las pruebas pertinentes de la funcionalidad de inmuebles.
3. Informar si las pruebas generales disponibles se ejecutaron y sus resultados.
4. Revisar los cambios para confirmar que respetan el alcance.
5. Informar los archivos modificados, las pruebas ejecutadas y cualquier limitación.

No declares que una validación pasó si no se ejecutó realmente.

## 9. Resultado esperado

La pantalla principal de inmuebles de Flutter permite buscar por código, título y ubicación mediante el backend actualizado, mantiene los estados de carga, error y resultados vacíos, y conserva la arquitectura y el diseño actuales.