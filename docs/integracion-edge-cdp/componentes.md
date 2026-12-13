# Componentes de la integración

[Volver a la portada](../../README.md)

| Componente | Responsabilidad |
| --- | --- |
| [Start-DebugModeMicrosoftEdge.ps1](../../scripts/Start-DebugModeMicrosoftEdge.ps1) | Inicia Edge con CDP o reutiliza la sesión existente. Al abrir un destino, crea únicamente la pestaña de la URL inicial. |
| [ejecutar-javascript.ps1](../../scripts/ejecutar-javascript.ps1) | Resuelve la pestaña, espera el documento, empaqueta los módulos cuando corresponde y evalúa los archivos solicitados por CDP. |
| [detener-javascript.ps1](../../scripts/detener-javascript.ps1) | Cancela la ejecución registrada o termina explícitamente una pausa del depurador. |
| [cdp.ps1](../../scripts/cdp.ps1) | Comparte la lectura de configuración, la selección de pestañas y el transporte de comandos y eventos CDP. |
| [Conectar-DepuracionEdge.ps1](../../scripts/Conectar-DepuracionEdge.ps1) | Ofrece al depurador las pestañas compatibles por el puente local `9223`. Si falta un destino compatible, la tarea de F5 abre automáticamente la URL inicial. Excluye los *workers* de la conexión automática del depurador. Edge sigue ejecutándolos. |
| [Instalar-Esbuild.ps1](../../scripts/Instalar-Esbuild.ps1) | Prepara el ejecutable de esbuild bajo demanda, con la versión fijada en [esbuild-version.txt](../../esbuild-version.txt). |

El cargador PowerShell se comunica directamente con Edge por `9222`. VS Code usa el puente en `9223` para su sesión de depuración. **Mayús+F5** desconecta el depurador. Para cancelar el código que se está ejecutando, usa el comando de parada.

El puente también filtra los registros reenviados a VS Code según la [lista de niveles](depuracion.md#filtrar-los-registros-en-vs-code). Para cambiar el sitio o el archivo de entrada, consulta la [configuración del proyecto](configuracion.md).
