/**
 * Carga un archivo CSV seleccionado por el usuario y convierte
 * sus registros en un arreglo de objetos JavaScript.
 *
 * Los nombres de las propiedades se obtienen automáticamente
 * de los encabezados del archivo CSV.
 *
 * La función admite archivos CSV delimitados por punto
 * y coma (;). No admite campos que contengan saltos de línea.
 *
 * @param {boolean} [exportadoDevTools=false] - Indica si el archivo
 * fue exportado desde DevTools. Cuando es verdadero, se omite
 * la columna "(índice)" y se eliminan las comillas simples
 * externas de los valores.
 *
 * @returns {Promise<Object[]>} Promesa que se resuelve con un
 * arreglo de objetos, donde cada objeto representa un registro
 * del archivo CSV.
 *
 * @throws {Error} La promesa se rechaza cuando se cancela
 * la selección del archivo o se produce un error durante
 * su lectura o procesamiento.
 *
 * @example
 * // Cargar un archivo CSV convencional.
 * var datos = await cargarCSV();
 * console.table(datos);
 *
 * @example
 * // Cargar un archivo CSV exportado desde DevTools.
 * var resultados = await cargarCSV(true);
 * console.table(resultados, ['Vacante', 'Enlace']);
 */
function cargarCSV(exportadoDevTools = false) {
    return new Promise((resolve, reject) => {
        var archivo = document.createElement('input');
        archivo.type = 'file';
        archivo.accept = '.csv';

        archivo.onchange = async function () {
            try {
                var contenido = await archivo.files[0].text();
                var lineas = contenido.trimEnd().split(/\r?\n/);
                var resultados = [];

                var encabezados = lineas[0].split(';');

                for (var linea of lineas.slice(1)) {
                    var campos = [...linea.matchAll(/(?:^|;)(?:"((?:[^"]|"")*)"|([^;]*))/g)]
                        .map(campo => {
                            var valor = (campo[1] ?? campo[2])
                                .replace(/""/g, '"');

                            if (exportadoDevTools) {
                                valor = valor.replace(/^'|'$/g, '');
                            };

                            return valor;
                        });

                    var registro = {};

                    for (var i = 0; i < encabezados.length; i++) {
                        if (exportadoDevTools && encabezados[i] === '(índice)') {
                            continue;
                        };

                        registro[encabezados[i]] = campos[i];
                    };

                    resultados.push(registro);
                };

                resolve(resultados);
            } catch (error) {
                reject(error);
            };
        };

        archivo.oncancel = function () {
            reject(new Error('Selección de archivo cancelada'));
        };

        archivo.click();
    });
};
