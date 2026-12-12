# Configuración

[Volver a la portada](../../README.md)

[proyecto.code-workspace](../../proyecto.code-workspace) contiene los valores que cambian entre proyectos. Utiliza JSON sin comentarios ni comas finales para que VS Code y PowerShell puedan leerlo.

| Campo | Función |
| --- | --- |
| `edgeCdp.urlInicial` | URL concreta que el arranque abre si ninguna pestaña coincide con el filtro. Ejemplo `https://example.com/`. |
| `edgeCdp.filtroPestana` | Patrón de URL que comparten PowerShell y el depurador para encontrar pestañas elegibles. Admite comodines, como `https://example.com/*`. |
| `edgeCdp.archivoPrincipal` | Ruta relativa del archivo que ejecuta la tarea predeterminada con **Ctrl+Mayús+B**. |
| `edgeCdp.entradasModulo` | Rutas relativas de los archivos `.js` que deben empaquetarse siempre como módulos. Las dependencias se resuelven mediante `import`. |
| `edgeCdp.nivelesConsola` | Niveles que llegan a la Consola de depuración de VS Code. Consulta [Filtrar los registros en VS Code](depuracion.md#filtrar-los-registros-en-vs-code). |
| `edgeCdp.claveEjecucion` | Identificador que comparten los comandos de inicio y parada para localizar una ejecución controlada. Admite letras, números, puntos, guiones y guiones bajos. |

[.vscode/launch.json](../../.vscode/launch.json) toma el filtro de pestañas del workspace y [.vscode/tasks.json](../../.vscode/tasks.json) toma de allí el archivo principal. Para cambiar de sitio o de punto de entrada, edita los valores del `.code-workspace`.
