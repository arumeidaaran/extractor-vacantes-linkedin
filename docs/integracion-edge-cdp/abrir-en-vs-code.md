# Abrir en VS Code

[Volver a la portada](../../README.md)

Para usar **F5** o **Ctrl+Mayús+B**, abre el archivo de espacio de trabajo desde la raíz del repositorio:

```powershell
code .\proyecto.code-workspace
```

También puedes seleccionarlo en **Archivo → Abrir espacio de trabajo desde archivo**.

**`code .` sirve para editar los archivos.** Al abrir solo la carpeta, VS Code no carga los ajustes de `proyecto.code-workspace`, así que F5 no puede resolver el filtro de pestañas y Ctrl+Mayús+B no puede resolver la ruta del archivo principal. Los comandos directos de PowerShell leen el archivo por su cuenta y funcionan incluso con VS Code cerrado.
