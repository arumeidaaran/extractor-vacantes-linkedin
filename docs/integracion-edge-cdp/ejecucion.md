# Ejecutar desde PowerShell

[Volver a la portada](../../README.md)

[Configura la URL inicial y el filtro de pestañas](configuracion.md) antes de ejecutar desde la raíz del repositorio.

```powershell
& .\scripts\ejecutar-javascript.ps1 -Archivo 'C:\ruta\entrada.js'
```

También puedes usar el operador `.` y rutas absolutas desde otra carpeta de PowerShell.

```powershell
. 'C:\dev\projects\proyecto\scripts\ejecutar-javascript.ps1' -Archivo 'C:\dev\projects\proyecto\archivo.js'
```

El cargador inicia Edge con el perfil `%LOCALAPPDATA%\EdgeDebug` cuando el puerto local de CDP `9222` no está disponible. Reutiliza una pestaña compatible o abre únicamente `urlInicial` de `edge-cdp.json`. En cada intento de conexión, espera hasta 30 segundos a que el documento seleccionado termine de cargar y permanezca estable. Esa espera comprueba el estado del navegador. Cada aplicación decide cuándo están listos sus propios datos.

Si Edge cierra el WebSocket durante la preparación, el cargador vuelve a conectar una vez al mismo ID de pestaña antes de enviar el JavaScript. Si se pierde la conexión durante la evaluación, el cargador informa que el resultado quedó sin confirmar. Cualquier nueva ejecución requiere un comando explícito.

Para ejecutar el `archivoPrincipal` de `edge-cdp.json`, usa el mismo comando con `-Principal`. Es el modo que usa **Ctrl+Mayús+B**.

```powershell
& .\scripts\ejecutar-javascript.ps1 -Principal
```

Puedes pasar varios archivos explícitamente. Se ejecutan en el orden indicado en la misma pestaña.

```powershell
& .\scripts\ejecutar-javascript.ps1 -Archivo @('C:\ruta\primero.js', 'C:\ruta\segundo.js')
```

- **JavaScript clásico.** Se evalúa directamente en la página, con su ruta local y las utilidades de la consola de DevTools disponibles.
- **Módulos.** Los `.mjs` y los `.js` incluidos en `entradasModulo` de `edge-cdp.json` se empaquetan automáticamente. Para tratar otro `.js` como módulo, añade `-Modulo`. El empaquetado sigue las importaciones y genera un mapa de fuentes en memoria para depurar los archivos originales.

```powershell
& .\scripts\ejecutar-javascript.ps1 -Archivo 'C:\ruta\entrada.js' -Modulo
```

`Ejecutado` confirma que Edge respondió al cargador. Añade `-Verbose` para ver los pasos de arranque de Edge y los comandos CDP de ida y vuelta.

## Ver los mensajes en la terminal

El cargador muestra `console.log` en tiempo real en la terminal desde la que ejecutas el comando, incluida la **Terminal integrada** de VS Code. Esta salida funciona con F5 desactivado y muestra los mensajes que emite el código lanzado durante esa ejecución.

La terminal muestra los textos y valores simples directamente. Para objetos y listas usa la descripción que envía Edge, por ejemplo `Array(10)`. Para `console.table` se omite el resumen si la lista de datos está vacía.

El cargador lee `nivelesConsola` en `edge-cdp.json` al iniciar. El nivel `info` incluye `console.log`. Si omites la opción, se muestran todos los niveles. Con `[]`, se ocultan los registros. La **Consola de depuración** de VS Code recibe su propia salida durante una sesión F5. [Cómo elegir los niveles de consola](depuracion.md#filtrar-los-registros-en-vs-code).

## Elegir una pestaña

Si varias pestañas coinciden, PowerShell muestra sus URL e IDs y espera una selección explícita. Usa `-IdPestana` para ejecutar o detener en una de ellas. Un ID apunta a una pestaña que ya está abierta en la ventana de Edge con CDP.

```powershell
$destinos = Invoke-RestMethod 'http://127.0.0.1:9222/json/list'
$destinos | Where-Object { $_.type -eq 'page' } | Format-List title, url, id

& .\scripts\ejecutar-javascript.ps1 -Archivo 'C:\ruta\entrada.js' -IdPestana 'ID_DE_LA_PESTANA'
```
