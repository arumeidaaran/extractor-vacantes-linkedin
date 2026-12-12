# Verificación de Edge y VS Code

Para cada cambio en este proyecto, comprueba los seis casos de integración. Indica cuáles ejecutaste, sus resultados y cualquier bloqueo. Si falla un caso, diagnostícalo y repítelo. Si corriges un fallo de la integración, vuelve a ejecutar los seis casos.

Consulta las URL exactas de Jobs y Perfil en el archivo local `AGENTS.local.md` del directorio de Git. Si ese archivo no existe, solicita los destinos antes de ejecutar las pruebas con páginas reales.

## Preparación y cierre de cada caso

1. Usa una ventana de prueba de VS Code con `proyecto.code-workspace`. Identifica y conserva la pestaña original de Jobs. Antes de iniciar un caso, comprueba que la ejecución de prueba anterior haya terminado, que VS Code ya no muestre una sesión de depuración activa y que el puente local en `9223` se haya cerrado. Verifica el registro local de forma pasiva. En Windows, usa `netsh http show servicestate view=requestq` y busca `127.0.0.1:9223`.
2. Prepara las pestañas **antes** de pulsar F5. Para el caso de una pestaña, deja solo Jobs. Para el de dos, abre también Perfil, espera a que se estabilice la carga inicial y confirma ambos IDs antes de conectar un depurador nuevo. En el selector de VS Code elige Jobs y usa su mismo ID al ejecutar desde PowerShell. Si aparece un aviso de que ya hay una sesión o tarea en curso, cancela el nuevo intento, cierra la sesión y la tarea de prueba anteriores y vuelve a comprobar el puerto antes de repetir F5.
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

Verifica el comportamiento con el código activo o pausado, además del mensaje de la terminal. Usa la pila de llamadas para comprobar una pausa. Puedes comparar el ID de la pestaña y `performance.timeOrigin` antes y después para comprobar que conserva el documento. Si tienes que usar `-Pausado` como recuperación, indícalo al informar el resultado de la parada normal. Antes de atribuir un fallo al puente, comprueba el estado de Edge en `9222`, la salida de la tarea de preparación en VS Code y que no haya quedado otra sesión de prueba usando `9223`.

Las reglas de negocio y los selectores de LinkedIn pertenecen a `src/`. Los scripts de integración se encargan del arranque, la selección de pestañas, el ciclo del documento, el empaquetado, la conexión CDP y la parada. Los destinos y puntos de entrada específicos del proyecto se declaran en la configuración. Conserva la ejecución y la depuración como acciones explícitas e independientes.
