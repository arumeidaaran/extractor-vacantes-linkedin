# Verificación de Edge y VS Code

Para cada cambio en este proyecto, comprueba los seis casos de integración. Indica cuáles ejecutaste, sus resultados y cualquier bloqueo. Usa estas páginas reales en el perfil de Edge para depuración:

Consulta las URL exactas de Jobs y Perfil en el archivo local `AGENTS.local.md` del directorio de Git. Si ese archivo no existe, solicita los destinos antes de ejecutar las pruebas con páginas reales.

| Caso | Resultado esperado |
| --- | --- |
| Ejecutar sin depuración con una pestaña | En Jobs, el archivo solicitado se ejecuta en esa pestaña. VS Code no inicia una sesión de depuración. |
| Ejecutar sin depuración con dos pestañas | Abre Jobs y el perfil. Sin `-IdPestana`, el cargador se detiene y muestra ambos IDs. Con un ID se ejecuta solo en esa pestaña. |
| Ejecutar con depuración con una pestaña | Con Jobs abierta, pulsa F5 y ejecuta el archivo. VS Code se detiene en un breakpoint del archivo original sin recargar el documento. |
| Ejecutar con depuración con dos pestañas | Con Jobs y el perfil abiertos, elige Jobs en el selector de F5 y pasa su ID al ejecutar. El breakpoint se alcanza en Jobs sin recargar el documento y el perfil permanece intacto. |
| Detener sin depuración | Detén una ejecución activa desde PowerShell. El código en Edge y el PowerShell que lo inició terminan sin recargar la pestaña. |
| Detener con depuración | Detén una ejecución pausada en un breakpoint. Edge sale de esa ejecución y el PowerShell que la inició termina. |

Verifica el comportamiento con el código activo o pausado, además del mensaje de la terminal. Detén las ejecuciones que inicies para probar y cierra únicamente las pestañas que abras temporalmente para la prueba.

Las reglas de negocio y los selectores de LinkedIn pertenecen a `src/`. Los scripts de integración se encargan del arranque, la selección de pestañas, el ciclo del documento, el empaquetado, la conexión CDP y la parada. Los destinos y puntos de entrada específicos del proyecto se declaran en la configuración. Conserva la ejecución y la depuración como acciones explícitas e independientes.
