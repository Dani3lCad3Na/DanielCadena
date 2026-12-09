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
- Los cuatro manómetros P1–P4 animan la aguja sobre una escala curva de 0–250 PSI: P1 mide la salida del separador, P2 la salida de R1 trabajador, P3 la salida de R2 monitor y P4 la presión del bypass. P2 y P3 operan normalmente cerca del objetivo de 20 PSI.
- Escenarios disponibles: operación estable, sobrepresión del separador, falla del trabajador, falla de ambos reguladores y operación por bypass.
- La línea principal y el bypass salen del separador y se vuelven a unir antes de V3, el corte de emergencia municipal. V1 aísla la alimentación del separador, V2 aísla la línea principal, V4 aísla la descarga de R2 antes de P3, V5 es la única válvula del bypass y V6 es el alivio didáctico.
- En el escenario de respaldo, V5 gira en saltos de 90°. P4 registra 20 PSI a 90°, 120 PSI a 180°, 187 PSI a 270° y 250 PSI a 360°. Cualquier apertura mayor a 90° activa la alarma de sobrepresión.
- Los valores y comportamientos son didácticos; no representan controles certificados ni deben usarse para operar una instalación real.

## Alcance de la etapa

La instalación incluye dos tanques horizontales ampliados y apoyados junto al suelo, con un rótulo breve que aparece al acercarse; una línea amarilla de alimentación común; un separador vertical con visor de inspección, drenaje, válvula de entrada y manómetro P1; dos rutas en paralelo: línea principal con V2, trabajador R1, P2, monitor R2, válvula V4 y P3, y bypass retrasado respecto a la línea principal con una sola válvula giratoria V5 y manómetro P4. Las rutas se unen antes de V3, el corte de emergencia a la salida municipal. Se retiraron los postes perimetrales para dejar libre el paso; los soportes bajo las tuberías permanecen. En la práctica de sobrepresión, P1 queda limitado a 250 PSI y el alivio didáctico se abre al alcanzar ese umbral. En la práctica de falla del trabajador, P2 sube mientras el monitor sostiene P3 cerca de 20 PSI; con falla doble, P3 llega al límite y la interfaz pide aislar la salida. La ruta de actividades y evaluación se prepara antes de avanzar a animaciones y escenarios guiados.

La geometría es procedural y sirve como base editable. Las dimensiones son proporciones visuales derivadas de las fotos, no planos certificados ni especificaciones de ingeniería.
