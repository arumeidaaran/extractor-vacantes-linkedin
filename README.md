# Extractor de vacantes de LinkedIn

Este proyecto recorre los resultados de una búsqueda de empleo abierta en LinkedIn y reúne el título y el enlace de las vacantes. Los datos quedan disponibles en la pestaña como `resultados` y se muestran en una tabla de la consola. El proyecto también incluye una utilidad independiente para leer archivos CSV guardados previamente.

## Índice

- [Empezar](#empezar)
- [Estructura del proyecto](#estructura-del-proyecto)
- [Cómo se relacionan las dos capas](#cómo-se-relacionan-las-dos-capas)
- [Documentación del extractor](#documentación-del-extractor)
  - [Recorrido, resultados y selectores](docs/extractor-vacantes-linkedin/extractor.md)
  - [Carga de CSV](docs/extractor-vacantes-linkedin/csv.md)
- [Documentación de la integración Edge/CDP](#documentación-de-la-integración-edgecdp)
  - [Requisitos](docs/integracion-edge-cdp/requisitos.md)
  - [Obtener esbuild para Windows](docs/integracion-edge-cdp/esbuild.md) · [instalación automática](docs/integracion-edge-cdp/esbuild.md#instalación-automática) o [manual](docs/integracion-edge-cdp/esbuild.md#instalación-manual)
  - [Abrir en VS Code](docs/integracion-edge-cdp/abrir-en-vs-code.md)
  - [Configuración](docs/integracion-edge-cdp/configuracion.md)
  - [Ejecutar desde PowerShell](docs/integracion-edge-cdp/ejecucion.md) · [elegir una pestaña](docs/integracion-edge-cdp/ejecucion.md#elegir-una-pestaña)
  - [Depurar desde VS Code](docs/integracion-edge-cdp/depuracion.md) · [filtrar los registros](docs/integracion-edge-cdp/depuracion.md#filtrar-los-registros-en-vs-code)
  - [Detener una ejecución](docs/integracion-edge-cdp/parada.md)
  - [Componentes de la integración](docs/integracion-edge-cdp/componentes.md)
  - [Verificación](docs/integracion-edge-cdp/verificacion.md)

## Empezar

1. Revisa los [requisitos](docs/integracion-edge-cdp/requisitos.md) e [instala esbuild](docs/integracion-edge-cdp/esbuild.md). El extractor usa un módulo JavaScript.
2. Abre tu búsqueda de empleo en la ventana de Edge que usa CDP. Puedes abrir esa ventana con `scripts/Start-DebugModeMicrosoftEdge.ps1`.
3. Desde la raíz del repositorio, ejecuta el archivo principal en PowerShell.

   ```powershell
   & .\scripts\ejecutar-javascript.ps1 -Principal
   ```

4. Sigue los mensajes en la terminal donde ejecutaste el comando. Los resultados quedan disponibles como `resultados` en la pestaña. Si hay varias pestañas compatibles, [elige la búsqueda por su ID](docs/integracion-edge-cdp/ejecucion.md#elegir-una-pestaña).

Para depurar, abre la raíz con `code .` o abre [`proyecto.code-workspace`](proyecto.code-workspace). Pon un breakpoint en el extractor y pulsa **F5**. Si hay una sola pestaña compatible en Edge con CDP, F5 la reutiliza. Si hay varias, elige la búsqueda en el selector. Si falta un destino compatible, F5 inicia Edge con CDP cuando hace falta y abre automáticamente solo la pestaña de `urlInicial`.

Tras conectar, ejecuta con **Ctrl+Mayús+B** si hay una sola pestaña compatible. Si hay varias, usa PowerShell con `-IdPestana` y el ID de la pestaña elegida en F5. La ejecución carga el contexto del extractor en esa pestaña. Una vez ejecutada la inicialización, puedes consultar `typeof xpath` en la **Consola de depuración**. [Guía de depuración](docs/integracion-edge-cdp/depuracion.md).

Para interrumpir la ejecución, usa el [comando de parada](docs/integracion-edge-cdp/parada.md) desde otra terminal.

## Estructura del proyecto

| Ruta | Contenido |
| --- | --- |
| [`src/`](src/) | Extractor, utilidad XPath y lector independiente de CSV. |
| [`datos/`](datos/) | CSV de prueba que se puede abrir con el lector. |
| [`scripts/`](scripts/) | Arranque de Edge, ejecución y parada, puente CDP e instalador de esbuild. |
| [`edge-cdp.json`](edge-cdp.json) | URL inicial, filtro de pestañas y entrada del extractor, junto con sus opciones de ejecución. |
| [`.vscode/`](.vscode/) | Configuración genérica de la conexión y las tareas de VS Code. |
| [`proyecto.code-workspace`](proyecto.code-workspace) | Archivo opcional para abrir el repositorio como espacio de trabajo. |
| [`esbuild-version.txt`](esbuild-version.txt) y `.tools/` | Versión configurada y carpeta local del ejecutable. |
| [`docs/`](docs/) | Documentación detallada de cada capa. |

## Cómo se relacionan las dos capas

El JavaScript de `src/` lee el DOM de LinkedIn, recorre las vacantes y reúne los resultados. La integración selecciona una pestaña, resuelve los módulos y entrega el JavaScript a Edge mediante CDP. También ofrece acciones separadas para depurar y detener la ejecución.

Si cambia el diseño de LinkedIn, revisa los selectores del extractor. La URL inicial y la entrada del extractor se configuran en [`edge-cdp.json`](edge-cdp.json), que también define el patrón `https://www.linkedin.com/*` en `filtroPestana`. PowerShell y el puente CDP del depurador usan ese mismo valor para encontrar las pestañas compatibles. [`.vscode/launch.json`](.vscode/launch.json) contiene la configuración genérica de conexión. Para cambiar el destino o el archivo de entrada, sigue la [guía de configuración](docs/integracion-edge-cdp/configuracion.md).

## Documentación del extractor

Las guías de [`docs/extractor-vacantes-linkedin/`](docs/extractor-vacantes-linkedin/) siguen el nombre del repositorio. Explican [cómo se recorre la búsqueda](docs/extractor-vacantes-linkedin/extractor.md), qué campos se guardan y [cómo se carga un CSV](docs/extractor-vacantes-linkedin/csv.md).

## Documentación de la integración Edge/CDP

Las guías de [`docs/integracion-edge-cdp/`](docs/integracion-edge-cdp/) describen cómo instalar las herramientas, ejecutar JavaScript en una pestaña y conectar el depurador de VS Code. El [mapa de componentes](docs/integracion-edge-cdp/componentes.md) explica qué hace cada script y la [guía de verificación](docs/integracion-edge-cdp/verificacion.md) reúne los seis casos de prueba.
