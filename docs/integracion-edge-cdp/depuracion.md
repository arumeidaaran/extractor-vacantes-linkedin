# Depurar desde Visual Studio Code

[Volver a la portada](../../README.md)

1. Abre la raíz del repositorio en VS Code y guarda el archivo que quieres depurar.
2. Pon un breakpoint en una línea ejecutable del archivo original y pulsa **F5** con la configuración CDP del workspace.
3. El puente aplica `filtroPestana` de `edge-cdp.json`. Si hay varias pestañas que coinciden y VS Code muestra el selector, elige la que quieres depurar.
4. Ejecuta el archivo en esa misma pestaña desde PowerShell o mediante la tarea de JavaScript activo. **Ctrl+Mayús+B** ejecuta el archivo declarado en `archivoPrincipal` de `edge-cdp.json`. Si hay varias pestañas elegibles, ejecuta desde PowerShell y pasa el ID de la pestaña seleccionada.

F5 prepara la conexión del depurador. La evaluación del archivo empieza con el comando o la tarea de ejecución. El puente se conecta a la pestaña abierta sin navegarla ni recargarla. Mientras el archivo aún no se haya cargado, el breakpoint puede aparecer vacío. El cargador asigna una URL al código evaluado y esbuild incorpora mapas de fuentes en los módulos.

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

El puente CDP aplica `nivelesConsola` a los mensajes que reenvía a la **Consola de depuración** durante una sesión F5, tanto los de la página como los de tus scripts. Las excepciones de JavaScript y los mensajes propios del depurador pueden aparecer incluso con la lista vacía. Edge DevTools conserva sus propios filtros.

El cargador de PowerShell aplica la misma lista a los mensajes del código que ejecuta. Esa salida se muestra en la terminal que lanzó el comando, incluso con F5 desactivado. [Ver los mensajes en la terminal](ejecucion.md#ver-los-mensajes-en-la-terminal).

En **Edge → DevTools → Fuentes → Área de trabajo** puedes añadir la carpeta del repositorio para ver sus archivos locales. El área de trabajo y los archivos cargados en el contexto de la página cumplen funciones distintas.
