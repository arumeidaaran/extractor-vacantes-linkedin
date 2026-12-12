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
2. Abre tu búsqueda de empleo en el perfil de depuración de Edge. Si aún no está abierto, puedes iniciarlo con `scripts/Start-DebugModeMicrosoftEdge.ps1`.
3. Desde la raíz del repositorio, ejecuta el archivo principal en PowerShell.

   ```powershell
   & .\scripts\ejecutar-javascript.ps1 -Archivo .\src\extractor-vacantes-linkedin.js
   ```

4. Consulta la tabla en la consola de Edge DevTools. Si hay varias pestañas compatibles, [elige la búsqueda por su ID](docs/integracion-edge-cdp/ejecucion.md#elegir-una-pestaña).

Si quieres depurar, abre `proyecto.code-workspace` en VS Code, pulsa **F5** y después ejecuta el archivo. Para interrumpirlo, usa el [comando de parada](docs/integracion-edge-cdp/parada.md) desde otra terminal.

## Estructura del proyecto

| Ruta | Contenido |
| --- | --- |
| [`src/`](src/) | Extractor, utilidad XPath y lector independiente de CSV. |
| [`datos/`](datos/) | CSV de prueba que se puede abrir con el lector. |
| [`scripts/`](scripts/) | Arranque de Edge, ejecución y parada, puente CDP e instalador de esbuild. |
| [`.vscode/`](.vscode/) | Configuración de depuración y tareas de VS Code. |
| [`proyecto.code-workspace`](proyecto.code-workspace) | Destino, entradas JavaScript y niveles de registro de la sesión de depuración. |
| [`esbuild-version.txt`](esbuild-version.txt) y `.tools/` | Versión configurada y carpeta local del ejecutable. |
| [`docs/`](docs/) | Documentación detallada de cada capa. |

## Cómo se relacionan las dos capas

El JavaScript de `src/` lee el DOM de LinkedIn, recorre las vacantes y reúne los resultados. La integración selecciona una pestaña, resuelve los módulos y entrega el JavaScript a Edge mediante CDP. También ofrece acciones separadas para depurar y detener la ejecución.

Si cambia el diseño de LinkedIn, revisa los selectores del extractor. Si reutilizas la integración con otro sitio o archivo, ajusta el destino y las entradas en la [configuración del espacio de trabajo](docs/integracion-edge-cdp/configuracion.md).

## Documentación del extractor

Las guías de [`docs/extractor-vacantes-linkedin/`](docs/extractor-vacantes-linkedin/) siguen el nombre del repositorio. Explican [cómo se recorre la búsqueda](docs/extractor-vacantes-linkedin/extractor.md), qué campos se guardan y [cómo se carga un CSV](docs/extractor-vacantes-linkedin/csv.md).

## Documentación de la integración Edge/CDP

Las guías de [`docs/integracion-edge-cdp/`](docs/integracion-edge-cdp/) describen cómo instalar las herramientas, ejecutar JavaScript en una pestaña y conectar el depurador de VS Code. El [mapa de componentes](docs/integracion-edge-cdp/componentes.md) explica qué hace cada script y la [guía de verificación](docs/integracion-edge-cdp/verificacion.md) reúne los seis casos de prueba.
