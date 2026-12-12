# Obtener esbuild para Windows

[Volver a la portada](../../README.md)

La versión que usa el instalador está en [esbuild-version.txt](../../esbuild-version.txt), en la raíz del proyecto. Para actualizarla, abre el archivo con el Bloc de notas, reemplaza el número de versión, guarda y vuelve a ejecutar el instalador. [Guía oficial de esbuild](https://esbuild.github.io/getting-started/#download-a-build)

## Instalación automática

1. Abre la carpeta `scripts` en el Explorador de archivos.
2. Haz clic derecho en `Instalar-Esbuild.ps1` y elige **Ejecutar con PowerShell**. Si la opción está oculta, abre **Mostrar más opciones**.
3. Abre la carpeta `.tools` del proyecto y comprueba que contiene `esbuild.exe`.

El instalador detecta la arquitectura de Windows, descarga el paquete, verifica la versión y deja el ejecutable en `.tools`. Conserva el archivo si ya es de la versión indicada. Requiere conexión a Internet y `tar.exe` de Windows.

## Instalación manual

1. En Windows, abre **Configuración → Sistema → Acerca de** y busca **Tipo de sistema**. Usa **win32-x64** para x64, **win32-arm64** para ARM64 o **win32-ia32** para x86 de 32 bits.
2. Copia esta dirección en el navegador. Reemplaza las dos apariciones de **PLATAFORMA** por la opción anterior y **VERSIÓN** por el número de `esbuild-version.txt`. Pulsa **Entrar** para descargar el archivo.

   `https://registry.npmjs.org/@esbuild/PLATAFORMA/-/PLATAFORMA-VERSIÓN.tgz`
3. En **Descargas**, haz clic derecho sobre el archivo `.tgz` y selecciona **Extraer todo** si aparece. Si Windows no ofrece esa opción, abre el archivo con 7-Zip y selecciona **Extraer**. Si al extraer aparece un archivo `.tar`, extráelo también. Abre la carpeta `package` que se obtiene al final. [Descarga de 7-Zip](https://www.7-zip.org/download.html)
4. En el Explorador de archivos, abre la carpeta del proyecto, donde está el README. Si todavía no existe, crea una carpeta llamada `.tools`, con el punto al principio.
5. Copia `esbuild.exe` desde la carpeta `package` y pégalo directamente dentro de `.tools`. Abre `.tools` y comprueba que ves el archivo allí. Si Windows oculta las extensiones, puede aparecer con el nombre **esbuild** y el tipo **Aplicación**.
