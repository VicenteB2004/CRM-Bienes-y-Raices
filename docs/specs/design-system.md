# Spec — Sistema visual de Travi CRM Mobile

## 1. Objetivo

Definir las reglas visuales base de Travi CRM Mobile para mantener una identidad consistente entre todas las pantallas de la aplicación.

Esta especificación sirve como referencia para el desarrollo de las interfaces en Flutter y debe utilizarse junto con los diseños aprobados en Figma.

Los tamaños y detalles específicos de cada componente pueden definirse durante la implementación de cada pantalla, tomando como referencia Figma.

---

## 2. Identidad visual

Travi debe utilizar una apariencia profesional, moderna, limpia y orientada a la gestión inmobiliaria.

La interfaz debe priorizar:

* claridad;
* facilidad de uso;
* jerarquía visual;
* consistencia;
* lectura rápida de información;
* uso coherente de la identidad de Travi.

Wasi se utiliza únicamente como referencia funcional y de experiencia de usuario. La identidad visual de Travi es independiente.

---

## 3. Paleta de colores

### Primary

`#001A4D`

Color principal de identidad de Travi.

Uso previsto:

* elementos principales de identidad;
* encabezados;
* navegación;
* textos o componentes destacados;
* elementos estructurales de la interfaz.

### Secondary

`#2563EB`

Color secundario e interactivo.

Uso previsto:

* botones principales;
* acciones;
* enlaces;
* controles interactivos;
* elementos seleccionados;
* indicadores interactivos.

### Tertiary

`#FF8A00`

Color de acento.

Uso previsto:

* elementos destacados;
* acciones que requieran énfasis visual;
* indicadores;
* detalles visuales definidos por Figma.

Debe utilizarse de forma controlada para no competir visualmente con los colores principales.

### Neutral

`#F8FAFC`

Color neutral base.

Uso previsto:

* fondos;
* superficies claras;
* áreas de contenido;
* elementos visuales que requieran una base neutra.

---

## 4. Colores semánticos

Además de los colores de marca, la aplicación necesitará colores para representar estados funcionales.

Se contemplan:

* éxito;
* error;
* advertencia;
* información.

Los valores exactos se definirán conforme se implementen las pantallas y se validen contra Figma.

No deben inventarse colores arbitrarios en cada pantalla.

Cuando estos colores sean definidos, deberán centralizarse en el sistema de tema de Flutter.

---

## 5. Tipografía

La familia tipográfica oficial de Travi es:

**Plus Jakarta Sans**

Se utilizará para:

* Headlines;
* títulos;
* subtítulos;
* texto principal;
* texto secundario;
* labels;
* botones;
* campos;
* mensajes;
* navegación.

### Jerarquía

La aplicación utilizará diferentes tamaños y pesos para establecer jerarquía visual.

Los tamaños y pesos concretos se definirán durante la implementación de cada pantalla tomando Figma como referencia.

No se deben introducir familias tipográficas diferentes sin una razón justificada y validada.

---

## 6. Componentes

Los componentes visuales reutilizables deben centralizarse progresivamente en el sistema de diseño de Flutter.

Entre ellos:

* botones;
* campos de texto;
* dropdowns;
* cards;
* AppBar;
* navegación;
* etiquetas;
* indicadores;
* mensajes;
* diálogos;
* estados de carga;
* estados vacíos;
* estados de error.

No es necesario crear todos los componentes por adelantado.

Cada componente se incorporará cuando una pantalla lo necesite y pueda ser reutilizado posteriormente.

---

## 7. Consistencia

Una vez definido un componente visual, las siguientes pantallas deben reutilizarlo en lugar de crear variantes innecesarias.

Por ejemplo:

* el mismo estilo de botón principal debe utilizarse en Login, Clientes y demás formularios;
* los campos de formulario deben mantener una apariencia consistente;
* la navegación debe mantener el mismo comportamiento visual;
* los colores deben provenir del tema centralizado.

---

## 8. Implementación en Flutter

Los colores, tipografías y demás elementos globales deben estar centralizados en el sistema de tema de Flutter.

No se deben distribuir valores hexadecimales directamente por las pantallas cuando representen elementos del sistema visual.

La aplicación debe evolucionar hacia una estructura similar a:

```text
lib/
├── app/
│   └── theme/
│       ├── app_theme.dart
│       ├── app_colors.dart
│       └── ...
├── core/
│   └── widgets/
└── features/
```

La estructura puede evolucionar conforme aumente la complejidad del proyecto.

---

## 9. Figma como referencia visual

Figma constituye la referencia principal para:

* composición;
* tamaños;
* espaciados;
* posiciones;
* componentes;
* jerarquía;
* comportamiento visual;
* apariencia final de cada pantalla.

Esta especificación establece las reglas globales, mientras que Figma define los detalles específicos de cada pantalla.

Cuando exista una diferencia entre una decisión global y un detalle específico definido en Figma, debe revisarse antes de introducir una excepción permanente al sistema visual.

---

## 10. Accesibilidad y usabilidad

Las decisiones visuales deben mantener:

* contraste suficiente;
* textos legibles;
* áreas táctiles adecuadas;
* estados visuales claros;
* mensajes comprensibles;
* navegación predecible.

La accesibilidad debe considerarse durante la implementación de cada pantalla.

---

## 11. Evolución

Esta especificación no pretende congelar el diseño.

Puede evolucionar conforme:

* avance la implementación;
* se validen las pantallas con Travi;
* se detecten patrones reutilizables;
* se agreguen nuevos módulos;
* se definan nuevos estados o componentes.

Los cambios globales deben realizarse de manera centralizada para evitar inconsistencias entre pantallas.
