# Verificación

[Volver a la portada](../../README.md)

Comprueba la ejecución con una y con dos pestañas, con y sin VS Code conectado. Con dos pestañas compatibles, verifica que PowerShell liste ambos IDs si se omite la selección y que la ejecución solo alcance la pestaña elegida. Durante la depuración, confirma que el breakpoint se alcanza en el archivo original. Prueba también la parada mientras el código está activo y mientras está pausado. En ambos casos, comprueba que termina la ejecución y que la terminal que la inició recibe la confirmación. La secuencia de pruebas del repositorio está en [AGENTS.md](../../AGENTS.md).

## Preparar los datos de prueba

1. [Configura los destinos](configuracion.md) y usa un JavaScript de tu proyecto o prepara una copia temporal de la plantilla fuera del repositorio. Para probar la parada, elige un módulo que permanezca activo el tiempo suficiente.
2. Abre la pestaña objetivo en el perfil de depuración de Edge. Para los casos con dos pestañas, abre otra URL compatible con `filtroPestana` de `edge-cdp.json` y comprueba que puedes distinguir ambos destinos.
3. Ejecuta con `-Principal` si configuraste el archivo principal o indica el archivo con `-Archivo`. Para seleccionar explícitamente el destino, añade el ID según la [guía de ejecución](ejecucion.md#elegir-una-pestaña). En los casos con depuración, pon un breakpoint en una línea ejecutable del archivo original y comprueba que Edge se detiene allí.

## Preparar cada sesión

1. Antes de pulsar **F5**, abre las pestañas que vas a usar y comprueba que la sesión de depuración anterior terminó. Si VS Code pregunta si quieres iniciar otra sesión mientras una sigue activa, cancela el aviso y desconecta la anterior con **Mayús+F5**.
2. Con dos pestañas elegibles, deja abierta otra pestaña fuera del filtro y verifica que VS Code solo ofrece las dos que coinciden. Elige la pestaña objetivo y pasa su mismo `-IdPestana` al comando de PowerShell.
3. Al terminar, detén el código de prueba y espera a que salga el proceso que lo inició. Luego desconecta el depurador. El puente de esa sesión debe liberar el puerto `9223` antes de la siguiente prueba. Si la tarea **Edge: preparar conexion CDP** sigue activa, termínala desde VS Code o cierra la ventana aislada que la lanzó. Comprueba de nuevo el cierre y deja abiertas las pestañas que ya estaban allí. Si creaste una copia temporal para las pruebas, elimínala al finalizar.

Puedes consultar el registro del puente en Windows con `netsh http show servicestate view=requestq` y buscar `127.0.0.1:9223`. Para diagnosticar un fallo de conexión, revisa la terminal de la tarea de preparación. Mientras espera el WebSocket de VS Code, el puente responde con `404` a las peticiones que llegan por HTTP normal o a una ruta distinta. Conserva el mismo plazo de espera para la conexión válida.

## Casos de prueba

| Caso | Qué comprobar |
| --- | --- |
| Ejecutar con una pestaña, sin depuración | El archivo se ejecuta en la pestaña abierta y la ejecución no inicia el depurador de VS Code. |
| Ejecutar con dos pestañas, sin depuración | Sin ID, aparecen ambas opciones. Con un ID, solo se ejecuta en la pestaña seleccionada. |
| Ejecutar con una pestaña, con depuración | Tras conectar con F5 y ejecutar el archivo, VS Code se detiene en el breakpoint del archivo original sin recargar la página. |
| Ejecutar con dos pestañas, con depuración | En F5, selecciona una pestaña y ejecuta el archivo indicando su ID. El breakpoint se alcanza en ella y la otra pestaña queda intacta. |
| Detener sin depuración | Desde otra terminal, cancela una ejecución activa y comprueba que el proceso de inicio termina sin recargar la página. |
| Detener con depuración | Pausa en un breakpoint y usa el comando de parada. Comprueba que Edge termina esa ejecución y que el proceso de inicio sale. |

Si estás comprobando el filtro de registros, elige dos niveles, reinicia la sesión y verifica que aparecen ambos. Repite con la lista vacía y comprueba que los mensajes de esos niveles quedan ocultos. Consulta [Filtrar los registros en VS Code](depuracion.md#filtrar-los-registros-en-vs-code).
