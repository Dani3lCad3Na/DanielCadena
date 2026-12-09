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

- Pulsa **M** para abrir o cerrar el panel de telemetría y escoger cualquiera de cinco escenarios.
- Acércate a una válvula y pulsa **E** cuando aparezca la indicación para abrirla o cerrarla.
- Los tres manómetros P1, P2 y P3 animan una aguja sobre una escala curva de 0–250 PSI. El panel refleja la presión a la salida del separador, después del trabajador y después del monitor.
- Escenarios disponibles: operación estable, sobrepresión del separador, falla del trabajador, falla de ambos reguladores y operación por bypass.
- En el escenario de respaldo, V5 gira en saltos de 90°. A 90° entrega 20 PSI; a 180°, 120 PSI; a 270°, 187 PSI; y a 360°, 250 PSI. Las posiciones mayores a 90° activan la alarma didáctica de sobrepresión.
- Los valores y comportamientos son didácticos; no representan controles certificados ni deben usarse para operar una instalación real.

## Alcance de la etapa

La instalación incluye dos tanques horizontales ampliados y apoyados junto al suelo, una línea amarilla de alimentación común, un separador vertical con visor de inspección y drenaje, regulador trabajador, regulador monitor, tres manómetros montados cerca de la tubería, válvulas interactivas, una derivación bypass posterior y próxima al tren principal, una salida que baja al nivel del suelo para representar la red municipal, bastidor ampliado, caseta, cerramiento y punto de aparición del operador. En la práctica de sobrepresión, el indicador P1 queda limitado a 250 PSI y el alivio didáctico se abre al alcanzar ese umbral. En la práctica de falla del trabajador, P2 sube mientras el monitor sostiene P3 cerca de 20 PSI; con falla doble, P3 llega al límite y la interfaz pide aislar la salida. La ruta de actividades y evaluación se prepara antes de avanzar a animaciones y escenarios guiados.

La geometría es procedural y sirve como base editable. Las dimensiones son proporciones visuales derivadas de las fotos, no planos certificados ni especificaciones de ingeniería.
