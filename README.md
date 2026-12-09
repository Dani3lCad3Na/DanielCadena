# GLP Ops Lab · Roblox

Proyecto Roblox organizado con Rojo. Esta primera entrega corresponde a la etapa 1 del plan: entorno y arquitectura base, con una estación GLP construida dentro de Roblox a partir de las referencias fotográficas.

## Estructura

- default.project.json: enlaza los módulos compartidos y los scripts del servidor con el DataModel de Roblox.
- src/shared/Config.lua: dimensiones, colores y nombres de la instalación.
- src/server/FacilityBuilder.lua: genera el recinto, la estación, los tanques y los instrumentos.
- src/server/Bootstrap.server.lua: construye la instalación al iniciar y ubica al operador.

## Sincronización

La carpeta requiere Rojo CLI y el plugin de Rojo para Roblox Studio. Desde esta carpeta, el flujo esperado es:

1. Iniciar el servidor de Rojo con rojo serve default.project.json.
2. Abrir el plugin Rojo en Studio y conectarlo a la sesión local.
3. Ejecutar la experiencia con Play para construir la escena.

No publiques el lugar desde Studio hasta revisar la escena y guardar el proyecto en el repositorio correcto.

## Alcance de esta etapa

La instalación incluye dos tanques horizontales rotulados como 2.000 galones, tubería amarilla, separador, dos reguladores, manómetros, válvulas representativas, línea de bypass, bastidor, caseta, cerramiento y punto de aparición del operador. Los indicadores son visuales; la interacción y la simulación de proceso se incorporarán en las etapas 3 a 5. La interfaz final y las texturas se añadirán cuando estén disponibles.

La geometría es procedural y sirve como base editable. Las dimensiones son proporciones visuales derivadas de las fotos, no planos certificados ni especificaciones de ingeniería.
