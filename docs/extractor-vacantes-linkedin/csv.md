# Cargar un CSV

[Volver a la portada](../../README.md)

[`src/cargar-csv.js.js`](../../src/cargar-csv.js.js) define `cargarCSV`. Puedes usarlo para volver a abrir datos que guardaste previamente. La función abre el selector de archivos, lee el CSV en la pestaña y devuelve una promesa con un objeto por registro.

1. Carga `src/cargar-csv.js.js` como [JavaScript clásico](../integracion-edge-cdp/ejecucion.md) en la pestaña donde quieras consultar los datos.
2. En la consola de esa misma pestaña, evalúa `await cargarCSV()` para un archivo convencional o `await cargarCSV(true)` para un CSV exportado desde DevTools. Puedes guardar el arreglo devuelto en una variable y consultarlo con `console.table`.
3. Elige el archivo en el selector. Puedes probar con el [CSV incluido en el repositorio](../../datos/datos-prueba-11122026.csv) usando el modo de DevTools.

La primera fila aporta los nombres de las propiedades. La función espera un punto y coma entre campos y una fila por registro. El modo de DevTools omite la columna `(índice)` y quita las comillas simples externas de los valores. Si cancelas la selección o falla la lectura, la promesa se rechaza.
