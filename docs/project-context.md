# Travi CRM — Contexto del proyecto

## 1. Objetivo

Travi CRM es un sistema inmobiliario desarrollado para Travi Bienes Raíces.

El objetivo es disponer de una plataforma propia para gestionar usuarios, asesores, clientes, inmuebles, actividades y reportes.

La aplicación móvil es el alcance actual del proyecto.

---

## 2. Referencia funcional

Wasi se utiliza como referencia para comprender funcionalidades y flujos que ya son conocidos por los usuarios.

Esto no significa copiar su implementación técnica.

Travi tendrá:

* código propio
* base de datos propia
* arquitectura propia
* infraestructura propia
* identidad visual propia

Cuando una funcionalidad de Wasi sea utilizada como referencia, debe adaptarse a las necesidades reales de Travi.

---

## 3. Usuarios estimados

Escala inicial aproximada:

* 500 usuarios
* 200 asesores
* 400 propiedades
* 2.000 clientes

Roles identificados inicialmente:

* Administrador
* Subadministrador
* Líder de franquicia
* Asesor

Las reglas exactas de permisos y jerarquía todavía deben validarse.

No asumir reglas avanzadas de permisos sin especificación.

---

## 4. Funcionalidades principales

El MVP contempla inicialmente:

### Usuarios

* autenticación
* creación y administración de usuarios
* activación/desactivación
* roles y permisos

### Clientes

* crear clientes
* consultar clientes
* buscar clientes
* modificar clientes
* asignar clientes a asesores
* consultar clientes de un asesor

### Inmuebles

* crear inmuebles
* consultar inmuebles
* modificar inmuebles
* fotografías
* ubicación
* características
* información comercial
* propietarios

### Agenda

* llamadas
* visitas
* eventos
* relación con clientes
* relación con inmuebles
* estados

### Notificaciones

* notificaciones básicas relacionadas con actividades y sistema

### Reportes

* reportes de asesores
* reportes de clientes

---

## 5. Funcionalidades fuera del MVP inicial

Inicialmente quedan fuera o pendientes de validación:

* foro
* importación de contactos
* publicaciones externas
* portales inmobiliarios
* aliados
* funciones avanzadas de comisiones
* funcionalidades avanzadas offline/sincronización
* reportes avanzados
* recuperación de contraseña
* MFA
* login social
* Wasi Chat

Estas funcionalidades pueden convertirse posteriormente en nuevos Issues.

---

## 6. Reglas de negocio pendientes

Todavía existen decisiones que deben validarse con Travi, entre ellas:

* matriz exacta de permisos
* jerarquía de franquicias
* reglas de desactivación de usuarios
* reasignación de clientes
* historial de asignaciones
* reglas comerciales de inmuebles
* comisiones
* publicaciones externas
* reglas avanzadas de agenda
* reportes administrativos
* comportamiento offline y sincronización

No asumir estas reglas como definitivas hasta contar con una especificación.
