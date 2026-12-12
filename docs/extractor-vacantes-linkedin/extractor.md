# Extractor de vacantes

[Volver a la portada](../../README.md)

## Página de entrada

Abre la búsqueda de empleo cuyos resultados quieres recopilar. El extractor espera una ruta que empiece por `/jobs/` y que el selector de paginación encuentre un botón. La consulta y los filtros de la búsqueda se eligen en la página antes de ejecutar el archivo.

Ejecuta [`src/extractor-vacantes-linkedin.js`](../../src/extractor-vacantes-linkedin.js) en esa pestaña. Si prefieres usar PowerShell o breakpoints, el [inicio rápido de la portada](../../README.md#empezar) describe la conexión.

## Recorrido y resultados

1. El extractor espera a que aparezcan las tarjetas de resultados.
2. Se desplaza hasta cada tarjeta seleccionada por su XPath, hace clic y espera el enlace de la vacante en el panel de detalle.
3. Guarda el título en `Vacante` y la URL en `Enlace` cuando encuentra un enlace de empleo. Después intenta avanzar con el botón de paginación.
4. Al acabar, muestra los objetos en una tabla. También puedes revisar el arreglo `resultados` en la consola de esa pestaña. Una ejecución nueva reinicia el arreglo.

El extractor recopila los dos campos en memoria. La [utilidad CSV](csv.md) sirve para leer un archivo que ya tienes.

## Selectores y tiempos de espera

[`src/utils/xpath.mjs`](../../src/utils/xpath.mjs) proporciona `xpath`. Usa el evaluador XPath del documento y devuelve un arreglo de nodos. Puede buscar en todo el documento o, con una expresión relativa, dentro de una tarjeta. El extractor también deja esta función disponible como `xpath` en la consola de la pestaña.

Los selectores dependen del DOM de LinkedIn. Si cambia la página, la búsqueda puede quedar vacía o la ejecución puede quedarse esperando tarjetas. La espera por el enlace de una vacante tiene un límite de aproximadamente dos minutos. Si se agota, el extractor lanza un error y los resultados que ya reunió siguen en el arreglo de la sesión.
