# Requisitos

[Volver a la portada](../../README.md)

- Windows con Windows PowerShell (`powershell.exe`) y Microsoft Edge.
- Visual Studio Code para depurar con **F5**. La configuración usa el depurador de navegador integrado.
- `.tools/esbuild.exe` para empaquetar módulos. Consulta [Obtener esbuild para Windows](esbuild.md). Los scripts clásicos se ejecutan directamente.
- Puerto local `9222` para CDP de Edge y puerto local `9223` para el puente de depuración de VS Code.

Los ejemplos de PowerShell se ejecutan desde la raíz del repositorio. Sustituye las rutas de ejemplo por tus archivos.

Si vas a ejecutar un JavaScript clásico desde PowerShell, basta con Windows PowerShell y Edge. Para usar importaciones y exportaciones, prepara esbuild antes de [ejecutar un módulo](ejecucion.md). Para usar breakpoints o tareas de VS Code, sigue los pasos de [apertura del espacio de trabajo](abrir-en-vs-code.md).

El puerto `9222` corresponde al perfil de Edge con depuración remota. El puerto `9223` se usa al conectar el depurador de VS Code mediante el [puente local](componentes.md).
