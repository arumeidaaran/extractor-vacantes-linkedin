# Configuración

[Volver a la portada](../../README.md)

Edita [edge-cdp.json](../../edge-cdp.json) para adaptar la integración a tu proyecto. La plantilla deja `urlInicial`, `archivoPrincipal` y `filtroPestana` vacíos para que configures los de tu aplicación. Usa JSON sin comentarios ni comas finales.

| Campo de `edge-cdp.json` | Función |
| --- | --- |
| `urlInicial` | Dirección `http://`, `https://` o `file://`, o ruta de un archivo HTML existente relativa a la raíz. El arranque abre ese destino cuando no encuentra una pestaña compatible. |
| `filtroPestana` | Patrón que identifica las pestañas donde pueden conectarse PowerShell y VS Code. Debe coincidir con `urlInicial`. |
| `archivoPrincipal` | Ruta relativa del archivo que ejecutan `-Principal` y **Ctrl+Mayús+B**. |
| `entradasModulo` | Rutas relativas de los `.js` que el cargador debe tratar como módulos. Usa `[]` si no necesitas declarar ninguno. Los `.mjs` se reconocen automáticamente y el empaquetado sigue sus importaciones. |
| `nivelesConsola` | Lista de niveles que se muestran en PowerShell y en la Consola de depuración de VS Code. Consulta [cómo filtrar los registros](depuracion.md#filtrar-los-registros-en-vs-code). |
| `claveEjecucion` | Identificador que comparten los comandos de inicio y parada para localizar una ejecución controlada. Admite letras, números, puntos, guiones y guiones bajos. |

## Filtro de pestañas

Define `filtroPestana` en `edge-cdp.json`. Por ejemplo, si usas `https://example.com/` como URL inicial, el filtro `https://example.com/*` incluye la página principal y sus rutas.

PowerShell aplica ese patrón al buscar la pestaña donde ejecutar o detener el código. Al pulsar **F5**, el puente CDP usa el mismo valor para limitar las pestañas que descubre VS Code. El archivo [.vscode/launch.json](../../.vscode/launch.json) contiene la configuración genérica de la conexión.

Para cambiar de destino, actualiza `urlInicial` y `filtroPestana` de modo que coincidan. Si el depurador está conectado, desconéctalo y vuelve a pulsar **F5** para usar el filtro actualizado. Con varias pestañas elegibles, elige el destino al conectar el depurador y pasa su ID a PowerShell. Consulta [cómo elegir una pestaña](ejecucion.md#elegir-una-pestaña).
