# extractor-vacantes-linkedin
Herramienta de automatización web desarrollada en JavaScript para extraer los títulos y enlaces de las vacantes resultantes de una búsqueda de empleo en LinkedIn, mediante navegación automatizada, paginación y manipulación del DOM.

## Objetivo

Reducir el tiempo dedicado a la recopilación manual de vacantes laborales, reuniendo en una única tabla los resultados de una búsqueda previamente realizada en LinkedIn.

## Funcionalidades

La herramienta recorre automáticamente las vacantes y las páginas de resultados de la búsqueda, obtiene el título y el enlace de cada vacante y consolida la información recopilada en una tabla.

La búsqueda y sus filtros son definidos previamente por el usuario en LinkedIn. La herramienta no realiza postulaciones a las vacantes.

## Requisitos

Se requiere un navegador compatible con la ejecución del script desde la consola de las herramientas de desarrollo y acceso a la sección de empleos de LinkedIn. No requiere la instalación de bibliotecas externas.

## Utilización

Realiza una búsqueda de empleo en LinkedIn y aplica los filtros deseados. Desde la página de resultados, abre la consola de las herramientas de desarrollo del navegador y ejecuta el script del proyecto.

La herramienta recorrerá los resultados disponibles y acumulará los títulos y enlaces de las vacantes. Al finalizar normalmente, presentará la información en una tabla en la consola.

## Resultados

| Campo | Descripción |
| --- | --- |
| Vacante | Título de la vacante laboral. |
| Enlace | Dirección de acceso a la publicación de la vacante en LinkedIn. |
