# GLP Ops Lab · Roblox

Proyecto Roblox organizado con Rojo para crear un simulador formativo de operación GLP a partir de las referencias fotográficas.

## Estructura

- default.project.json: enlaza los módulos compartidos y los scripts del servidor con el DataModel de Roblox.
- src/shared/Config.lua: dimensiones, colores y nombres de la instalación.
- src/server/FacilityBuilder.lua: genera el recinto, la estación, los tanques y los instrumentos.
- src/server/SimulationService.lua: administra válvulas, escenarios y telemetría didáctica.
- src/client/TelemetryMenu.client.lua: panel de datos/escenarios y control de teclado.
- src/server/Bootstrap.server.lua: construye la instalación al iniciar y ubica al operador.

## Sincronización

La carpeta requiere Rojo CLI y el plugin de Rojo para Roblox Studio. Desde esta carpeta, el flujo esperado es:

1. Iniciar el servidor de Rojo con rojo serve default.project.json.
2. Abrir el plugin Rojo en Studio y conectarlo a la sesión local.
3. Ejecutar la experiencia con Play para construir la escena.

No publiques el lugar desde Studio hasta revisar la escena y guardar el proyecto en el repositorio correcto.

## Interacción y simulación didáctica

- Pulsa **M** para abrir o cerrar el panel de telemetría; desde allí se escogen cuatro escenarios.
- Acércate a una válvula y pulsa **E** cuando aparezca la indicación para abrirla o cerrarla.
- Los manómetros M1 y M2 animan la aguja y muestran la presión simulada; el panel presenta presión, caudal normalizado, alarmas y estado de cada válvula.
- Los valores son de entrenamiento y no representan una instalación real.

## Alcance de la etapa

La instalación incluye dos tanques horizontales rotulados como 2.000 galones, sobre apoyos cortos junto al suelo, tubería amarilla, separador vertical compacto, dos reguladores, manómetros montados más cerca de la línea, válvulas interactuables, línea de bypass, bastidor, caseta, cerramiento y punto de aparición del operador. Las válvulas permiten cortar o restablecer el paso en el modelo didáctico; las agujas reaccionan a la presión simulada. La interfaz final y las texturas se añadirán cuando estén disponibles.

La geometría es procedural y sirve como base editable. Las dimensiones son proporciones visuales derivadas de las fotos, no planos certificados ni especificaciones de ingeniería.
