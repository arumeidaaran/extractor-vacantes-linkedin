# Detener una ejecución

[Volver a la portada](../../README.md)

Desde otra terminal de PowerShell, ejecuta el comando de parada. Si tienes varias pestañas, pasa el mismo `-IdPestana` que usaste al iniciar.

```powershell
& .\scripts\detener-javascript.ps1
& .\scripts\detener-javascript.ps1 -IdPestana 'ID_DE_LA_PESTANA'
```

El cargador registra los módulos activos y controla los temporizadores `setTimeout` que pasan por su envoltorio. El comando cancela esa ejecución y libera al PowerShell que espera la respuesta. Si el módulo está en un breakpoint, verifica que la pausa corresponde al origen registrado y termina la ejecución pausada. La pestaña y los datos que el código ya haya dejado en ella se conservan.

La conexión y cada solicitud CDP de parada tienen un plazo propio de 15 segundos. Si Edge tarda en confirmar un paso, el error indica qué operación agotó su espera.

Para una ejecución anterior o ajena al cargador, primero confirma en la pila de llamadas del depurador que está pausado el código que quieres terminar. Después usa `-Pausado` para enviar al depurador la orden de terminar esa ejecución al salir de la pausa.

```powershell
& .\scripts\detener-javascript.ps1 -IdPestana 'ID_DE_LA_PESTANA' -Pausado
```

Los *workers*, los intervalos, las peticiones de red y otras tareas asíncronas que el código gestione fuera del envoltorio tienen su propio ciclo de vida. La cancelación del cargador solo controla la ejecución registrada y sus temporizadores.
