# Depurar desde Visual Studio Code

[Volver a la portada](../../README.md)

1. Abre la raíz del repositorio en VS Code, guarda el archivo y pon un breakpoint en una línea ejecutable del original. Pulsa **F5** con la configuración CDP del workspace.
2. El puente aplica `filtroPestana` de `edge-cdp.json` y reutiliza las pestañas compatibles que ya están abiertas en Edge con CDP. Si VS Code muestra el selector, elige la pestaña que quieres depurar.
3. Si falta una pestaña compatible, F5 inicia Edge con CDP cuando hace falta y abre automáticamente solo la pestaña de `urlInicial` de `edge-cdp.json`. La página se abre sin pedir confirmación y las pestañas existentes se conservan.
4. Espera a que aparezcan los controles de depuración. Ejecuta el archivo en esa misma pestaña desde PowerShell o mediante la tarea de JavaScript activo. **Ctrl+Mayús+B** ejecuta el archivo declarado en `archivoPrincipal` de `edge-cdp.json` cuando hay una sola pestaña compatible. Si hay varias, ejecuta desde PowerShell y pasa el ID de la pestaña seleccionada.

F5 conecta el depurador y conserva el documento al reutilizar una pestaña. El comando o la tarea de ejecución carga el archivo en esa pestaña. En ese momento se vinculan los breakpoints del archivo y sus variables y funciones pasan a estar disponibles según avanza el código. El cargador asigna una URL al código evaluado y esbuild incorpora mapas de fuentes en los módulos.

El depurador usa mapas de fuentes locales e incrustados. `resolveSourceMapLocations` de `.vscode/launch.json` omite los mapas HTTP y HTTPS, así como los de extensiones y páginas internas de Edge. Durante una sesión, `nivelesConsola` se aplica a los registros emitidos por Edge.

Para iniciar otra sesión, termina primero la ejecución con el [comando de parada](parada.md) si sigue activa. Después desconecta con **Mayús+F5** y espera a que se cierre el puente antes de volver a pulsar **F5**. Si estás cambiando el número de pestañas durante una prueba, sigue la [secuencia de verificación](verificacion.md#preparar-cada-sesión).

## Filtrar los registros en VS Code

1. Abre `edge-cdp.json` y busca `nivelesConsola`.
2. Elige qué quieres ver en la **Consola de depuración**.

   | Qué quieres ver | Cómo dejar la opción |
   | --- | --- |
   | Advertencias y errores en la misma sesión | Usa `["warning", "error"]`. |
   | Información, advertencias y errores en la misma sesión | Usa `["info", "warning", "error"]`. |
   | Ocultar todos los niveles de registro | Deja la opción con una lista vacía, `[]`. |
   | Mostrar todos los niveles | Elimina la opción `nivelesConsola` de `edge-cdp.json`. |

   Puedes combinar `verbose` (por ejemplo, `console.debug`), `info` (`console.log` y `console.info`), `warning` (`console.warn`) y `error` (`console.error`).

3. Guarda el archivo. Si ya estás depurando, desconecta la sesión y vuelve a pulsar **F5**. El puente lee la lista cuando se inicia la conexión.

El puente CDP aplica `nivelesConsola` a los mensajes de la página y de tus scripts que reenvía a la **Consola de depuración** durante una sesión F5. Las excepciones sin capturar que emite la página se clasifican como `error`. La consola sigue mostrando el resultado o error de una expresión que evalúas manualmente y los mensajes de estado del depurador. Edge DevTools conserva sus propios filtros.

El cargador de PowerShell aplica la misma lista a los mensajes del código que ejecuta. Esa salida se muestra en la terminal que lanzó el comando, incluso con F5 desactivado. [Ver los mensajes en la terminal](ejecucion.md#ver-los-mensajes-en-la-terminal).

En **Edge → DevTools → Fuentes → Área de trabajo** puedes añadir la carpeta del repositorio para ver sus archivos locales. El área de trabajo y los archivos cargados en el contexto de la página cumplen funciones distintas.
