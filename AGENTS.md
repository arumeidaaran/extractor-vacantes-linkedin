# Verificación de Edge y VS Code

Para cada cambio en este proyecto, comprueba los seis casos de integración. Indica cuáles ejecutaste, sus resultados y cualquier bloqueo. Si falla un caso, diagnostícalo y repítelo. Si corriges un fallo de la integración, vuelve a ejecutar los seis casos.

## Reglas del proyecto y configuración de las pruebas

- Antes de probar, consulta `AGENTS.md`, `README.md` y las guías aplicables. Identifica la configuración efectiva en `edge-cdp.json`, `.vscode/launch.json`, `.vscode/tasks.json`, `.vscode/settings.json`, `proyecto.code-workspace` y `esbuild-version.txt`.
- Ejecuta cada caso por el flujo documentado que corresponda, desde PowerShell o desde VS Code. Respeta los destinos, el filtro, los puntos de entrada, el modo de módulos, los niveles de consola, los puertos y las versiones configuradas. Aplica también las reglas del proyecto para preparar, ejecutar, depurar, detener y cerrar cada sesión.
- Conserva los ajustes del proyecto durante la prueba. Si la plantilla aún tiene datos de aplicación vacíos, complétalos solo en una copia temporal y conserva los ajustes de integración. Si una condición configurada impide ejecutar un caso, informa qué no se pudo verificar y repite el caso cuando puedas probarlo en las condiciones previstas.

## Datos de prueba

Consulta las URL exactas de Jobs y Perfil en el archivo local `AGENTS.local.md` del directorio de Git. Si ese archivo no existe, solicita los destinos antes de ejecutar las pruebas con páginas reales. Conserva las URL de prueba en el archivo local.

## Protocolo y transporte de la prueba

- Para verificar un destino HTTPS, prueba con `https://` y comprueba en la página la URL efectiva, `location.protocol` e `isSecureContext`. Si hay una redirección a HTTP o un error de certificado, informa el bloqueo. Conserva la configuración TLS del navegador.
- Las consultas a `http://127.0.0.1:9222` y el WebSocket de `inspectUri` en `9223` corresponden al CDP local. Conserva ese transporte tal como lo configura la integración, también al depurar una página HTTPS.
- Conserva `vscode-edge-devtools.useHttps` en `.vscode/settings.json`. La extensión Edge DevTools usa ese ajuste para consultar su lista de destinos remotos. Los seis casos usan el depurador integrado de VS Code. Si verificas la extensión, ejecútala en el perfil de prueba con ese ajuste y registra su resultado por separado.

## Arranque de la ventana de prueba de VS Code

1. Crea directorios temporales separados para los datos de usuario y las extensiones de VS Code. Antes del primer arranque, escribe en `User/settings.json` del directorio de datos `"workbench.startupEditor": "none"`, `"workbench.welcomePage.walkthroughs.openOnInstall": false`, `"window.openFilesInNewWindow": "off"`, `"extensions.autoCheckUpdates": false` y `"extensions.autoUpdate": false`.
2. Abre `proyecto.code-workspace` con `code --new-window`, `--user-data-dir` y `--extensions-dir` apuntando a esos directorios. Usa `--skip-welcome` y `--skip-release-notes` al arrancar. Para la prueba con archivos controlados, usa también `--disable-extensions` y `--disable-workspace-trust` solo en esa instancia aislada.
3. Abre el JavaScript en la línea del breakpoint con `code --reuse-window --goto`, usando los mismos directorios de datos y extensiones. Espera a que la pestaña del archivo sea el editor activo. Si aparece Bienvenida, Primeros pasos o un diálogo que cubre el editor, ciérralo en la ventana de prueba y vuelve a abrir el archivo con `--goto`.
4. Antes de enviar teclas, confirma que la ventana aislada está en primer plano. Añade el breakpoint y comprueba que figura en la lista de VS Code para el archivo y la línea correctos. Pulsa F5 después de verificar estos pasos. Si falta el editor activo o el breakpoint, corrige el arranque antes de intentar conectar el depurador.

## Preparación y cierre de cada caso

1. Usa una ventana de prueba de VS Code con `proyecto.code-workspace`. Identifica y conserva la pestaña original de Jobs. Antes de iniciar un caso, comprueba que la ejecución de prueba anterior haya terminado, que VS Code ya no muestre una sesión de depuración activa y que el puente local en `9223` se haya cerrado. Verifica el registro local de forma pasiva. En Windows, usa `netsh http show servicestate view=requestq` y busca `127.0.0.1:9223`.
2. Prepara las pestañas **antes** de pulsar F5. Para el caso de una pestaña, deja solo Jobs entre las que coinciden con `filtroPestana`. Para el de dos, abre también Perfil, confirma que ambas coinciden con el filtro, espera a que se estabilice la carga inicial y anota ambos IDs antes de conectar un depurador nuevo. En el caso de dos pestañas con depuración, deja abierta también una pestaña fuera del filtro para comprobar que el selector de F5 la omite. En el selector de VS Code elige Jobs y usa su mismo ID al ejecutar desde PowerShell. Si aparece un aviso de que ya hay una sesión o tarea en curso, cancela el nuevo intento, cierra la sesión y la tarea de prueba anteriores y vuelve a comprobar el puerto antes de repetir F5.
3. Al cerrar un caso, detén el código de prueba si sigue activo y espera a que termine el PowerShell que lo inició. Después desconecta el depurador con **Mayús+F5** y confirma que desaparece la sesión y se libera el puente. Si queda activa la tarea de preparación CDP iniciada por la prueba, termina esa tarea en VS Code o cierra la ventana aislada que la lanzó. Espera a que se libere `9223` y verifica el cierre también cuando el caso falle.
4. Cierra únicamente las pestañas y ventanas que abriste para probar. Comprueba en `/json/list` de Edge en `9222` que las pestañas temporales ya desaparecieron antes de empezar un caso con una sola pestaña. Puedes abrir una ventana de prueba nueva para el siguiente caso con depuración una vez que el puente anterior esté cerrado. Al finalizar, confirma que la pestaña original sigue abierta, que no queda código de prueba activo y que la tarea del puente ya terminó.

## Casos de prueba

| Caso | Resultado esperado |
| --- | --- |
| Ejecutar sin depuración con una pestaña | En Jobs, el archivo solicitado se ejecuta en esa pestaña. VS Code no inicia una sesión de depuración. |
| Ejecutar sin depuración con dos pestañas | Abre Jobs y el perfil. Sin `-IdPestana`, el cargador se detiene y muestra ambos IDs. Con un ID se ejecuta solo en esa pestaña. |
| Ejecutar con depuración con una pestaña | Con Jobs abierta, pulsa F5 y ejecuta el archivo. VS Code se detiene en un breakpoint del archivo original sin recargar el documento. |
| Ejecutar con depuración con dos pestañas | Con Jobs y el perfil abiertos, elige Jobs en el selector de F5 y pasa su ID al ejecutar. El breakpoint se alcanza en Jobs sin recargar el documento y el perfil permanece intacto. |
| Detener sin depuración | Detén una ejecución activa desde PowerShell. El código en Edge y el PowerShell que lo inició terminan sin recargar la pestaña. |
| Detener con depuración | Detén una ejecución pausada en un breakpoint. Edge sale de esa ejecución y el PowerShell que la inició termina. |

Elimina únicamente la copia y los perfiles temporales que hayas creado para la prueba después de cerrar sus procesos.

Verifica el comportamiento con el código activo o pausado, además del mensaje de la terminal. Usa la pila de llamadas para comprobar una pausa. Puedes comparar el ID de la pestaña y `performance.timeOrigin` antes y después para comprobar que conserva el documento. Si tienes que usar `-Pausado` como recuperación, indícalo al informar el resultado de la parada normal. Antes de atribuir un fallo al puente, comprueba el estado de Edge en `9222`, la salida de la tarea de preparación en VS Code y que no haya quedado otra sesión de prueba usando `9223`.

Las reglas de negocio y los selectores de LinkedIn pertenecen a `src/`. Los scripts de integración se encargan del arranque, la selección de pestañas, el ciclo del documento, el empaquetado, la conexión CDP y la parada. Los destinos y puntos de entrada específicos del proyecto se declaran en la configuración. Conserva la ejecución y la depuración como acciones explícitas e independientes.
