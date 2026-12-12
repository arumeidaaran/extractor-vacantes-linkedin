# Integración con Edge y Visual Studio Code

Los scripts PowerShell ejecutan archivos JavaScript en el contexto de una pestaña de Microsoft Edge mediante Chrome DevTools Protocol (CDP). La ejecución desde PowerShell, la conexión del depurador de VS Code y la parada son acciones independientes. El sitio, la selección de pestañas y los puntos de entrada se configuran fuera de los scripts de integración.

## Requisitos

- Windows con Windows PowerShell (`powershell.exe`) y Microsoft Edge.
- Visual Studio Code para depurar con **F5**. La configuración usa el depurador de navegador integrado.
- `.tools/esbuild.exe` para empaquetar módulos. Consulta [Obtener esbuild para Windows](#obtener-esbuild-para-windows). Los scripts clásicos se ejecutan directamente.
- Puerto local `9222` para CDP de Edge y puerto local `9223` para el puente de depuración de VS Code.

Los ejemplos de PowerShell se ejecutan desde la raíz del repositorio. Sustituye las rutas de ejemplo por tus archivos.

## Obtener esbuild para Windows

La versión que usa el instalador está en [esbuild-version.txt](esbuild-version.txt), en la raíz del proyecto. Para actualizarla, abre el archivo con el Bloc de notas, reemplaza el número de versión, guarda y vuelve a ejecutar el instalador. [Guía oficial de esbuild](https://esbuild.github.io/getting-started/#download-a-build)

### Instalación automática

1. Abre la carpeta `scripts` en el Explorador de archivos.
2. Haz clic derecho en `Instalar-Esbuild.ps1` y elige **Ejecutar con PowerShell**. Si la opción está oculta, abre **Mostrar más opciones**.
3. Abre la carpeta `.tools` del proyecto y comprueba que contiene `esbuild.exe`.

El instalador detecta la arquitectura de Windows, descarga el paquete, verifica la versión y deja el ejecutable en `.tools`. Conserva el archivo si ya es de la versión indicada. Requiere conexión a Internet y `tar.exe` de Windows.

### Instalación manual

1. En Windows, abre **Configuración → Sistema → Acerca de** y busca **Tipo de sistema**. Usa **win32-x64** para x64, **win32-arm64** para ARM64 o **win32-ia32** para x86 de 32 bits.
2. Copia esta dirección en el navegador. Reemplaza las dos apariciones de **PLATAFORMA** por la opción anterior y **VERSIÓN** por el número de `esbuild-version.txt`. Pulsa **Entrar** para descargar el archivo.

   `https://registry.npmjs.org/@esbuild/PLATAFORMA/-/PLATAFORMA-VERSIÓN.tgz`
3. En **Descargas**, haz clic derecho sobre el archivo `.tgz` y selecciona **Extraer todo** si aparece. Si Windows no ofrece esa opción, abre el archivo con 7-Zip y selecciona **Extraer**. Si al extraer aparece un archivo `.tar`, extráelo también. Abre la carpeta `package` que se obtiene al final. [Descarga de 7-Zip](https://www.7-zip.org/download.html)
4. En el Explorador de archivos, abre la carpeta del proyecto, donde está el README. Si todavía no existe, crea una carpeta llamada `.tools`, con el punto al principio.
5. Copia `esbuild.exe` desde la carpeta `package` y pégalo directamente dentro de `.tools`. Abre `.tools` y comprueba que ves el archivo allí. Si Windows oculta las extensiones, puede aparecer con el nombre **esbuild** y el tipo **Aplicación**.

## Abrir en VS Code

Para usar **F5** o **Ctrl+Mayús+B**, abre el archivo de espacio de trabajo desde la raíz del repositorio:

```powershell
code .\proyecto.code-workspace
```

También puedes seleccionarlo en **Archivo → Abrir espacio de trabajo desde archivo**.

**`code .` sirve para editar los archivos.** Al abrir solo la carpeta, VS Code no carga los ajustes de `proyecto.code-workspace`, así que F5 no puede resolver el filtro de pestañas y Ctrl+Mayús+B no puede resolver la ruta del archivo principal. Los comandos directos de PowerShell leen el archivo por su cuenta y funcionan incluso con VS Code cerrado.

## Configuración

[proyecto.code-workspace](proyecto.code-workspace) contiene los valores que cambian entre proyectos. Utiliza JSON sin comentarios ni comas finales para que VS Code y PowerShell puedan leerlo.

| Campo | Función |
| --- | --- |
| `edgeCdp.urlInicial` | URL concreta que el arranque abre si ninguna pestaña coincide con el filtro. Ejemplo `https://example.com/`. |
| `edgeCdp.filtroPestana` | Patrón de URL que comparten PowerShell y el depurador para encontrar pestañas elegibles. Admite comodines, como `https://example.com/*`. |
| `edgeCdp.archivoPrincipal` | Ruta relativa del archivo que ejecuta la tarea predeterminada con **Ctrl+Mayús+B**. |
| `edgeCdp.entradasModulo` | Rutas relativas de los archivos `.js` que deben empaquetarse siempre como módulos. Las dependencias se resuelven mediante `import`. |
| `edgeCdp.claveEjecucion` | Identificador que comparten los comandos de inicio y parada para localizar una ejecución controlada. Admite letras, números, puntos, guiones y guiones bajos. |

[.vscode/launch.json](.vscode/launch.json) toma el filtro de pestañas del workspace y [.vscode/tasks.json](.vscode/tasks.json) toma de allí el archivo principal. Para cambiar de sitio o de punto de entrada, edita los valores del `.code-workspace`.

## Ejecutar desde PowerShell

```powershell
& .\scripts\ejecutar-javascript.ps1 -Archivo 'C:\ruta\entrada.js'
```

El cargador inicia Edge con el perfil de depuración `%LOCALAPPDATA%\EdgeDebug` cuando el puerto `9222` no está disponible. Si encuentra una pestaña compatible en ese perfil, la reutiliza. Si no encuentra ninguna, abre `edgeCdp.urlInicial`. Antes de evaluar el código, espera hasta 30 segundos a que el documento seleccionado termine de cargar y permanezca estable. Esa espera comprueba el estado del navegador. Cada aplicación decide cuándo están listos sus propios datos.

Puedes pasar varios archivos explícitamente. Se ejecutan en el orden indicado en la misma pestaña.

```powershell
& .\scripts\ejecutar-javascript.ps1 -Archivo @('C:\ruta\primero.js', 'C:\ruta\segundo.js')
```

- **JavaScript clásico.** Se evalúa directamente en la página, con su ruta local y las utilidades de la consola de DevTools disponibles.
- **Módulos.** Los `.mjs` y los `.js` incluidos en `edgeCdp.entradasModulo` se empaquetan automáticamente. Para tratar otro `.js` como módulo, añade `-Modulo`. El empaquetado sigue las importaciones y genera un mapa de fuentes en memoria para depurar los archivos originales.

```powershell
& .\scripts\ejecutar-javascript.ps1 -Archivo 'C:\ruta\entrada.js' -Modulo
```

`Ejecutado` confirma que Edge respondió al cargador. El resultado de la lógica ejecutada se comprueba en la consola de la pestaña. Añade `-Verbose` para ver la ruta CDP y los comandos de ida y vuelta.

### Elegir una pestaña

Si varias pestañas coinciden, PowerShell muestra sus URL e IDs y espera una selección explícita. Usa `-IdPestana` para ejecutar o detener en una de ellas. Un ID apunta a una pestaña que ya está abierta en el perfil de depuración.

```powershell
$destinos = Invoke-RestMethod 'http://127.0.0.1:9222/json/list'
$destinos | Where-Object { $_.type -eq 'page' } | Format-List title, url, id

& .\scripts\ejecutar-javascript.ps1 -Archivo 'C:\ruta\entrada.js' -IdPestana 'ID_DE_LA_PESTANA'
```

## Depurar desde Visual Studio Code

1. Abre `proyecto.code-workspace` en VS Code y guarda el archivo que quieres depurar.
2. Pon un breakpoint en una línea ejecutable del archivo original y pulsa **F5** con la configuración CDP del workspace.
3. Si VS Code muestra un selector, elige la pestaña que quieres depurar.
4. Ejecuta el archivo en esa misma pestaña desde PowerShell o mediante la tarea de JavaScript activo. **Ctrl+Mayús+B** ejecuta el archivo declarado en `edgeCdp.archivoPrincipal`.

F5 prepara la conexión del depurador. La evaluación del archivo empieza con el comando o la tarea de ejecución. El puente se conecta a la pestaña abierta sin navegarla ni recargarla. Mientras el archivo aún no se haya cargado, el breakpoint puede aparecer vacío. El cargador asigna una URL al código evaluado y esbuild incorpora mapas de fuentes en los módulos.

En **Edge → DevTools → Fuentes → Área de trabajo** puedes añadir la carpeta del repositorio para ver sus archivos locales. El área de trabajo y los archivos cargados en el contexto de la página cumplen funciones distintas.

## Detener una ejecución

Desde otra terminal de PowerShell, ejecuta el comando de parada. Si tienes varias pestañas, pasa el mismo `-IdPestana` que usaste al iniciar.

```powershell
& .\scripts\detener-javascript.ps1
& .\scripts\detener-javascript.ps1 -IdPestana 'ID_DE_LA_PESTANA'
```

El cargador registra los módulos activos y controla los temporizadores `setTimeout` que pasan por su envoltorio. El comando cancela esa ejecución y libera al PowerShell que espera la respuesta. Si el módulo está en un breakpoint, verifica que la pausa corresponde al origen registrado y termina la ejecución pausada. La pestaña y los datos que el código ya haya dejado en ella se conservan.

Para una ejecución anterior o ajena al cargador, primero confirma en la pila de llamadas del depurador que está pausado el código que quieres terminar. Después usa `-Pausado` para enviar al depurador la orden de terminar esa ejecución al salir de la pausa.

```powershell
& .\scripts\detener-javascript.ps1 -IdPestana 'ID_DE_LA_PESTANA' -Pausado
```

Los *workers*, los intervalos, las peticiones de red y otras tareas asíncronas que el código gestione fuera del envoltorio tienen su propio ciclo de vida. La cancelación del cargador solo controla la ejecución registrada y sus temporizadores.

## Componentes de la integración

| Componente | Responsabilidad |
| --- | --- |
| [Start-DebugModeMicrosoftEdge.ps1](scripts/Start-DebugModeMicrosoftEdge.ps1) | Inicia Edge con CDP o reutiliza la sesión existente. Abre la URL inicial únicamente cuando hace falta. |
| [ejecutar-javascript.ps1](scripts/ejecutar-javascript.ps1) | Resuelve la pestaña, espera el documento, empaqueta los módulos cuando corresponde y evalúa los archivos solicitados por CDP. |
| [detener-javascript.ps1](scripts/detener-javascript.ps1) | Cancela la ejecución registrada o termina explícitamente una pausa del depurador. |
| [cdp.ps1](scripts/cdp.ps1) | Comparte la lectura de configuración, la selección de pestañas y el transporte de comandos y eventos CDP. |
| [Conectar-DepuracionEdge.ps1](scripts/Conectar-DepuracionEdge.ps1) | Abre el puente WebSocket local `9223` durante la sesión de VS Code. Excluye los *workers* de la conexión automática del depurador. Edge sigue ejecutándolos. |

El cargador PowerShell se comunica directamente con Edge por `9222`. VS Code usa el puente en `9223` para su sesión de depuración. **Mayús+F5** desconecta el depurador. Para cancelar el código que se está ejecutando, usa el comando de parada.

## Verificación

Comprueba la ejecución con una y con dos pestañas, con y sin VS Code conectado. Con dos pestañas compatibles, verifica que PowerShell liste ambos IDs si se omite la selección y que la ejecución solo alcance la pestaña elegida. Durante la depuración, confirma que el breakpoint se alcanza en el archivo original. Prueba también la parada mientras el código está activo y mientras está pausado. En ambos casos, comprueba que termina la ejecución y que la terminal que la inició recibe la confirmación. La secuencia de pruebas del repositorio está en [AGENTS.md](AGENTS.md).
