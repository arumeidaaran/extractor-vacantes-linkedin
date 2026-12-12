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

El cargador inicia Edge con el perfil de depuración `%LOCALAPPDATA%\EdgeDebug` cuando el puerto `9222` no está disponible. Si encuentra una pestaña compatible en ese perfil, la reutiliza. Si no encuentra ninguna, abre `urlInicial` de `edge-cdp.json`. Antes de evaluar el código, espera hasta 30 segundos a que el documento seleccionado termine de cargar y permanezca estable. Esa espera comprueba el estado del navegador. Cada aplicación decide cuándo están listos sus propios datos.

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

`Ejecutado` confirma que Edge respondió al cargador. El resultado de la lógica ejecutada se comprueba en la consola de la pestaña. Añade `-Verbose` para ver la ruta CDP y los comandos de ida y vuelta.

## Elegir una pestaña

Si varias pestañas coinciden, PowerShell muestra sus URL e IDs y espera una selección explícita. Usa `-IdPestana` para ejecutar o detener en una de ellas. Un ID apunta a una pestaña que ya está abierta en el perfil de depuración.

```powershell
$destinos = Invoke-RestMethod 'http://127.0.0.1:9222/json/list'
$destinos | Where-Object { $_.type -eq 'page' } | Format-List title, url, id

& .\scripts\ejecutar-javascript.ps1 -Archivo 'C:\ruta\entrada.js' -IdPestana 'ID_DE_LA_PESTANA'
```
