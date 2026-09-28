# Spec — Mobile: Clientes — Crear cliente

## 1. Objetivo

Implementar en la aplicación móvil de Travi CRM el formulario para crear un nuevo cliente.

La funcionalidad debe integrarse con el backend existente mediante:

`POST /api/clients`

La implementación debe reutilizar la arquitectura móvil existente, los modelos y servicios ya creados para el módulo de clientes y los componentes visuales existentes del proyecto.

No se debe modificar la arquitectura general del proyecto.

---

# 2. Alcance

Implementar:

* pantalla `Nuevo Cliente`;
* formulario de creación;
* validación de campos requeridos;
* selección de valores disponibles;
* envío al backend;
* manejo de estados de carga;
* manejo de errores;
* confirmación de creación;
* retorno a la lista de clientes;
* actualización de la lista después de crear;
* tests unitarios y de widgets necesarios.

No implementar funcionalidades adicionales no indicadas en esta especificación.

---

# 3. Navegación

Desde:

`/app/clients`

el botón `+` debe abrir la pantalla de creación.

Actualmente el botón `+` muestra un placeholder indicando que la creación todavía no está disponible.

Ese comportamiento debe sustituirse por navegación hacia:

`Nuevo Cliente`

La ruta debe seguir las convenciones existentes de `GoRouter`.

No cambiar las rutas existentes de otras funcionalidades.

---

# 4. Estructura visual

La pantalla debe seguir la siguiente estructura.

## 4.1 Encabezado

Mostrar:

* botón de retroceso;
* título: `Nuevo Cliente`;
* subtítulo: `Registro ágil de contacto`.

Debe respetar el sistema visual existente de Travi.

---

# 5. Información personal

Mostrar una cuadrícula de dos columnas cuando el espacio disponible lo permita.

## Campos

### Nombres

Backend:

`FirstName`

Obligatorio.

### Apellidos

Backend:

`LastName`

Obligatorio.

### C.I. / RUC

Backend:

`IdentityDocument`

Opcional.

### Fecha de nacimiento

Backend:

`BirthDate`

Opcional.

Debe utilizar el selector de fecha apropiado para Flutter.

No almacenar la fecha en un formato diferente al esperado por el backend.

---

# 6. Contacto

## Móvil (WhatsApp)

Backend:

`Phone`

Opcional.

Debe permitir introducir el número utilizado actualmente por el cliente.

No implementar normalización internacional del teléfono que no esté definida por el backend.

## Teléfono convencional

Backend:

`LandlinePhone`

Opcional.

## Correo electrónico

Backend:

`Email`

Opcional.

Cuando se proporcione un correo, debe utilizarse una validación básica de formato apropiada para un campo de correo electrónico.

## Permitir envíos por correo

Backend:

`AllowEmail`

Debe mostrarse como control booleano.

Valor inicial:

`true`

El usuario podrá modificarlo.

---

# 7. Gestión Comercial & CRM

## Tipo de cliente

Backend:

`ClientType`

Opcional.

Utilizar los valores actualmente soportados por el backend.

Valores observados actualmente:

* Comprador
* Vendedor
* Arrendador
* Arrendatario
* Propietario
* Comisionista
* Buscando
* ContactoWeb
* Codeudor
* Administrador
* Inquilino
* ContactoImportado
* ColegaBR
* ColegaAsociado
* Regularizacion
* Planos
* Practicante
* Otro
* AspAsesoresTravi
* Franquiciado
* AsesorTravi

No crear nuevos valores.

El campo puede permanecer sin seleccionar.

---

## Embudo

Backend:

`Funnel`

Para una creación normal de cliente debe utilizar:

`Clientes`

Este es el valor correspondiente al embudo principal de clientes actualmente soportado por el backend.

No implementar en este Issue la selección de:

* `EmbudoCaptacion`;
* `EmbudoVentas`.

---

## Estado comercial

Backend:

`Status`

Mostrar los valores actualmente soportados:

* Nuevo
* EnProceso
* Convertido
* Recuperado
* Perdido

El valor inicial debe ser:

`Nuevo`

El usuario podrá seleccionar otro estado si la implementación actual del backend lo permite.

No inventar reglas de transición entre estados.

---

## Asesor encargado

Backend:

`ManagerUserId`

Para la creación inicial:

`ManagerUserId` debe corresponder al usuario autenticado.

La interfaz puede mostrar el usuario autenticado como asesor encargado.

No implementar en este Issue la selección de otro asesor si eso requiere introducir nuevas reglas de autorización.

No colocar nombres, GUIDs o usuarios específicos de forma fija en el código.

---

## Medio de captación

Backend:

`SourcingChannel`

Valor inicial:

`NingunMedio`

Utilizar únicamente los valores actualmente soportados por el backend.

No crear nuevas categorías.

---

## Referido por

Backend:

`ReferredBy`

Opcional.

Placeholder:

`sin datos`

---

# 8. Ubicación

## Ciudad

Backend:

`City`

Opcional.

## Sector

No existe actualmente un campo independiente `Sector` en la entidad `Client`.

Por esta razón no se debe agregar un nuevo campo de base de datos ni modificar la entidad únicamente para este Issue.

La interfaz puede presentar visualmente la sección como información de ubicación, pero únicamente debe persistirse `City` y `Address`.

## Dirección completa

Backend:

`Address`

Opcional.

---

# 9. Detalles adicionales

## Observaciones internas

Backend:

`Observations`

Opcional.

Debe permitir texto libre.

## Datos adicionales

No implementar este campo como propiedad persistente.

Actualmente no existe un campo equivalente en el modelo `Client` y no se debe inventar una estructura para almacenarlo.

---

# 10. Campos administrados por el backend

La aplicación móvil no debe enviar valores arbitrarios para:

* `Id`;
* `CreatedAt`;
* `CreatedByUserId`;
* `ManagerUserId`, salvo que el contrato actual explícitamente lo requiera;
* valores internos generados por el backend.

El backend debe determinar:

* `CreatedByUserId` = usuario autenticado;
* `CreatedAt` = fecha/hora UTC;
* `ManagerUserId` = usuario autenticado para la creación inicial;
* `Status` = `Nuevo` si no se especifica;
* `Funnel` = `Clientes` si no se especifica;
* `SourcingChannel` = `NingunMedio` si no se especifica.

La aplicación no debe duplicar estas reglas innecesariamente si el backend ya las aplica.

---

# 11. Validaciones

Antes de enviar:

### Obligatorios

* Nombres
* Apellidos

### Opcionales

Todos los demás campos definidos en esta especificación.

No agregar validaciones de negocio que no estén definidas.

El formulario debe impedir el envío mientras falten nombres o apellidos.

Los errores de validación deben mostrarse de forma clara junto al campo correspondiente o mediante el mecanismo de validación existente en la aplicación.

---

# 12. Envío al backend

Utilizar:

`POST /api/clients`

El repositorio de clientes debe encapsular la llamada al `ApiClient`.

No realizar llamadas HTTP directamente desde la pantalla.

La arquitectura debe continuar utilizando:

```text
Screen
  ↓
Riverpod Controller
  ↓
ClientsRepository
  ↓
ApiClient
  ↓
POST /api/clients
```

Reutilizar el `ApiClient`, `ClientsRepository` y providers existentes.

No crear una segunda implementación de cliente HTTP.

---

# 13. Estados de la operación

## Antes de guardar

El botón debe estar disponible cuando el formulario sea válido.

## Guardando

Mostrar un estado visual que indique que la operación está en progreso.

Evitar múltiples envíos simultáneos.

## Creación exitosa

Cuando el backend responda correctamente:

1. considerar el cliente creado;
2. regresar a la lista de clientes;
3. recargar la lista para mostrar el nuevo registro.

## Error 400

Mostrar el mensaje correspondiente sin abandonar el formulario.

Los datos introducidos por el usuario deben conservarse.

## Error 401

Utilizar el comportamiento de sesión existente de la aplicación.

## Error de conexión

Mostrar un mensaje apropiado y permitir volver a intentar.

## Error inesperado

Mostrar un mensaje comprensible sin exponer información técnica innecesaria.

---

# 14. Botón de guardado

Texto:

`Guardar Cliente`

Debe utilizar el color corporativo existente:

`#001A4D`

Preferir los componentes y estilos existentes del proyecto antes de crear nuevos estilos.

---

# 15. Tests

Agregar o modificar tests para cubrir como mínimo:

### Validación

* nombres obligatorios;
* apellidos obligatorios;
* formulario válido.

### Creación

* envío correcto de los datos;
* llamada a `POST /api/clients`;
* datos opcionales;
* valores por defecto enviados cuando correspondan al contrato del cliente móvil.

### Estados

* loading durante la creación;
* evitar doble envío;
* éxito;
* error 400;
* error 401;
* error de conexión.

### Navegación

* botón `+` abre `Nuevo Cliente`;
* botón de retroceso vuelve a Clientes;
* creación exitosa retorna a la lista;
* la lista se actualiza después de crear.

No utilizar datos ficticios en código de producción.

Los datos ficticios utilizados dentro de tests deben limitarse exclusivamente a los fixtures necesarios para las pruebas.

---

# 16. Restricciones

No implementar:

* edición de clientes;
* selección de otro asesor con nuevas reglas de permisos;
* etiquetas;
* embudo de captación;
* embudo de ventas;
* historial de asignaciones;
* reasignación avanzada;
* búsqueda;
* filtros;
* pipeline/kanban;
* offline;
* sincronización offline;
* nuevas reglas de autorización;
* cambios de JWT;
* cambios de autenticación;
* cambios de base de datos;
* nuevas entidades;
* cambios de arquitectura;
* funcionalidades de Flutter fuera de este Issue.

No agregar campos al backend para resolver diferencias visuales si no están definidos en el modelo actual.

---

# 17. Compatibilidad con el backend existente

Antes de modificar código, verificar el contrato real de:

`POST /api/clients`

y adaptar la implementación móvil al backend existente.

No asumir que la documentación y el código son idénticos.

Si existe una diferencia importante entre la especificación y el backend actual que impida implementar correctamente la funcionalidad, documentarla antes de inventar una solución.

---

# 18. Verificación

Ejecutar:

```bash
flutter analyze
flutter test
```

Ambos deben finalizar correctamente.

No realizar pruebas manuales en teléfono físico.

No ejecutar:

* `adb`;
* `adb reverse`;
* instalación de APK;
* pruebas HTTP desde el teléfono;
* pruebas manuales de UI en dispositivo físico.

Las pruebas manuales en móvil serán realizadas posteriormente por el responsable del proyecto.

---

# 19. Git

No realizar ninguna operación Git.

No:

* commit;
* push;
* pull;
* crear Pull Request;
* merge;
* cambiar de rama;
* eliminar ramas;
* cerrar Issues.

El trabajo debe quedar preparado para revisión.
