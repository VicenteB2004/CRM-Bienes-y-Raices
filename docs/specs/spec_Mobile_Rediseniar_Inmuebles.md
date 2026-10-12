SPEC técnica — Rediseñar la ficha del inmueble con secciones CRM
SPEC-007 propuesta
Flutter
Sin cambios en backend

Issue: [Flutter] Rediseñar la ficha del inmueble con secciones CRM

1. Objetivo
Rediseñar la ficha actual para organizar la información del inmueble en seis pestañas horizontales desplazables, conservando los datos reales de la API y la navegación existente.
La implementación se limitará al repositorio Flutter, respetará la arquitectura actual y no incorporará persistencia ficticia.
2. Alcance funcional
Las seis pestañas serán:

Detalles
Datos reales
Reorganizar la información actual del inmueble. Incluir una sección de multimedia dentro de esta pestaña, con estado vacío cuando no existan imágenes.




Clientes
Pendiente de integración
Estado vacío explícito. La estructura futura de clientes vinculados y posibles interesados queda sin definir.




Documentos
Pendiente de integración
Indicar que la gestión documental estará disponible cuando exista soporte en el backend. No mostrar carpetas ficticias.




Historial
Pendiente de integración
No inventar eventos, fechas ni cambios de estado.




Publicaciones
Pendiente de integración
Sin estadísticas ficticias, enlaces inventados ni integraciones externas.




Notas
Pendiente de integración
No habilitar el guardado de notas hasta disponer de un contrato de persistencia.



3. Archivos y responsabilidades
Los siguientes archivos se identificaron en la revisión. La modificación definitiva dependerá de verificar su contenido al comenzar la implementación.
Archivo	Responsabilidad prevista
lib/features/properties/presentation/screens/property_detail_screen.dart	Rediseñar la ficha, integrar el encabezado, las pestañas y el contenido de cada sección.
lib/features/properties/data/models/property.dart	Reutilizar el modelo actual; no añadir campos que el backend no proporciona.
lib/features/properties/presentation/providers/properties_controller.dart	Reutilizar propertyDetailProvider; no cambiar su comportamiento sin necesidad.
lib/features/properties/presentation/widgets/	Crear únicamente los widgets nuevos que ayuden a mantener legible la pantalla y sean necesarios para este diseño.
test/features/properties/property_detail_screen_test.dart	Actualizar y ampliar las pruebas del detalle.
No se prevén cambios en properties_screen.dart, el repositorio, los modelos, las rutas ni la infraestructura de red, salvo que la implementación revele una necesidad concreta y justificada.
4. Diseño y navegación
Encabezado
Mantener un encabezado consistente con el diseño de Travi CRM, usando la identidad visual existente y el color corporativo #001A4D cuando corresponda al sistema de diseño del proyecto.
Debe contemplar:
- Regreso a la pantalla anterior.
- Título y código del inmueble.
- Precio y tipo de negocio cuando estén disponibles.
- Acciones de favoritos, menú, PDF, correo y compartir según el diseño.
Restricción: ninguna acción debe aparentar funcionar si no tiene implementación real. Las funciones sin soporte deberán estar deshabilitadas o indicar claramente que todavía no están disponibles. No crear persistencia local para simular favoritos.
Pestañas
- Utilizar navegación horizontal desplazable dentro de la ficha.
- Mantener la ruta actual /app/properties/:id.
- Cambiar de pestaña sin volver a consultar innecesariamente el inmueble.
- Conservar la gestión de carga, errores y reintentos existente.
- Evitar que la navegación produzca desbordamientos en pantallas pequeñas.
- Mantener el contenido desplazable sin anidar estructuras de scroll innecesarias.
La selección de pestaña será estado de interfaz, no un nuevo recurso del backend.
5. Datos y estados vacíos
El detalle debe continuar utilizando el flujo existente:
PropertyDetailScreen → propertyDetailProvider → PropertiesRepository → ApiClient → API
Los campos reales se mostrarán según el modelo Property. Los valores opcionales ausentes deben seguir ocultándose o presentándose mediante el patrón existente.
Las secciones sin soporte deben compartir un patrón visual sencillo de estado vacío que indique:
- Nombre de la sección.
- Mensaje breve de que está pendiente de integración.
- Ausencia de registros disponibles, sin inventar información.
No es necesario crear un sistema general de componentes ni extraer widgets a core/widgets/ para este Issue.
Multimedia y descripción comercial
- Multimedia permanece dentro de Detalles.
- Si la API no devuelve imágenes, mostrar un estado vacío; no utilizar imágenes de muestra como si pertenecieran al inmueble.
- No mostrar coordenadas geográficas.
- La descripción comercial no está disponible en el modelo actual: no inventarla ni añadirla al modelo Flutter sin soporte de API.
- No añadir un formulario de edición ni afirmar que la información puede guardarse.
6. Etapas de implementación
1. Etapa 1 — Encabezado y estructura de pestañas
   Integrar la navegación horizontal en la ficha existente y mantener intactos los estados de carga, error y datos.
2. Etapa 2 — Reorganizar Detalles
   Colocar las secciones actuales dentro de Detalles, conservar sus datos y añadir el estado vacío de multimedia.
3. Etapa 3 — Estados vacíos de las secciones pendientes
   Implementar Clientes, Documentos, Historial, Publicaciones y Notas como pestañas con mensajes claros, sin datos ficticios ni operaciones simuladas.
4. Etapa 4 — Verificación
   Ajustar las pruebas pertinentes, ejecutar análisis estático y pruebas, revisar regresiones y documentar los resultados.
Cada etapa debe mantenerse dentro del mismo Issue, sin avanzar a funcionalidades que requieren cambios de backend.
7. Pruebas necesarias
Actualizar test/features/properties/property_detail_screen_test.dart para verificar:
- Carga correcta de los datos reales.
- Presencia de las seis pestañas.
- Cambio entre pestañas.
- Visibilidad de la información actual dentro de Detalles.
- Multimedia dentro de Detalles y estado vacío cuando no hay imágenes.
- Estados vacíos explícitos de las cinco secciones pendientes.
- Ausencia de coordenadas.
- Manejo de error y reintento.
- Ausencia de desbordamientos en el diseño móvil.
Ejecutar también:
flutter analyze
flutter test test/features/properties/
flutter test


No modificar pruebas del listado o la creación salvo que se detecte una regresión relacionada directamente con este cambio.
8. Criterios de aceptación
- [ ] La ficha presenta seis pestañas horizontales desplazables.
- [ ] La ruta actual del inmueble se conserva.
- [ ] Detalles utiliza los datos de la API y contiene la sección de multimedia.
- [ ] Las otras cinco secciones indican que están pendientes de integración.
- [ ] No se muestran datos ficticios como si fueran reales.
- [ ] No se añaden cambios de backend, base de datos ni dependencias externas.
- [ ] Se conservan los estados de carga, error y reintento.
- [ ] No aparecen coordenadas ni errores de desbordamiento.
- [ ] El análisis estático y las pruebas pertinentes terminan correctamente.
9. Restricciones para OpenCode
- Trabajar únicamente en el repositorio Flutter.
- No ejecutar operaciones de Git, cambiar ramas ni descartar cambios existentes.
- No modificar el backend ni la base de datos.
- No realizar refactorizaciones ajenas al Issue.
- No instalar dependencias.
- Crear únicamente las pruebas necesarias para el alcance.
- Informar qué archivos cambió, qué pruebas ejecutó y los resultados reales obtenidos.
10. Dependencias futuras
Quedan fuera de esta SPEC y deberán evaluarse en Issues posteriores:
- Endpoint y modelo para actualizar inmuebles y guardar la descripción comercial.
- Gestión de imágenes y multimedia.
- Relación entre inmuebles y clientes.
- Documentos, historial, publicaciones y notas persistentes.
- Permisos y almacenamiento de información confidencial.
- Integraciones de PDF, correo, redes sociales y portales inmobiliarios.

Estado de la SPEC: propuesta lista para revisión. Todavía no se ha autorizado la implementación.