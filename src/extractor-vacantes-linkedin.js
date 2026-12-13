import { xpath } from './utils/xpath.mjs';
globalThis.xpath = xpath;
var resultados = globalThis.resultados = [];
var listaModalidades = [
    'EN REMOTO',
    'HÍBRIDO',
    'PRESENCIAL'
];

var validacionBotónSiguiente = false;
var botónSiguiente = location.pathname.startsWith('/jobs/') && xpath(
    "((//main/div/div)[2]/div/div/div/div/div/button)[last()]"
);
if (botónSiguiente && botónSiguiente.length > 0) {
    validacionBotónSiguiente = true;
};

var contagePáginas = 1;
while (validacionBotónSiguiente) {
    console.log(`Página ${contagePáginas}`);

    var elementos = false;
    
    var validacionElementosActivos = false;
    while (!validacionElementosActivos) {
        await new Promise(resolve => setTimeout(resolve, 1000));

        var elementos = xpath("(//main/div/div)[2]/div/div/div/div/div");

        if (elementos && elementos.length > 0 && elementos[0].innerText != '') {
            validacionElementosActivos = true;
        };
    };

    elementos = xpath(
        "(//main/div/div)[2]/div/div/div/div/div[(.//p/span)[2]]"
    );
    elementos = elementos.slice(0, elementos.length - 1);

    for (var elemento of elementos) {
        var elementoCardVacante = false;
        var elementoEmpresa = false;
        var elementoUbicacion = false;
        var elementoModalidadTrabajo = false;
        var elementoEnlaceVacante = false;

        var textoEnlaceVacante = '';
        var rutaEnlaceVacante = '';
        var textoElementoEmpresa = '';
        var textoElementoUbicacion = '';
        var textoModalidadTrabajo = '';

        var ubicacionDividida = [];
        var ubicacion = {
            "ciudad": null,
            "region": null,
            "pais": null
        };

        var validacionElementoActivo = false;
        while (!validacionElementoActivo) {
            await new Promise(resolve => setTimeout(resolve, 1000));

            elementoCardVacante = xpath("(.//p/span)[2]", elemento)[0];
            

            if (elementoCardVacante && elementoCardVacante.innerText != '') {
                validacionElementoActivo = true;
            };
        }

        elementoCardVacante.scrollIntoView({block: 'center'});
        elementoCardVacante.click();

        textoEnlaceVacante = elementoCardVacante.innerText.trim();
        textoEnlaceVacante = textoEnlaceVacante.replace('Seleccionado, ', '');
        textoEnlaceVacante = textoEnlaceVacante.split('\n')[0];

        var validacionTituloActivo = false;
        var limite_tiempo = 120;
        var contage_tiempo = 1;
        while (!validacionTituloActivo && contage_tiempo <= limite_tiempo) {
            await new Promise(resolve => setTimeout(resolve, 1000));

            elementoEnlaceVacante = xpath(`//p/a[contains(text(), "${textoEnlaceVacante}")]`)[0];
            elementoEmpresa = xpath("((//main/div/div)[2]/div/div/div/div/div//p/a)[1]")[0];
            elementoUbicacion = xpath("((((//main/div/div)[2]/div/div)[2])//p/span)[1]")[0];
            elementoModalidadTrabajo = xpath("((((//main/div/div)[2]/div/div)[2])//div/a/span)[1]")[0];

            if (
                elementoEnlaceVacante && elementoEnlaceVacante.innerText != '' &&
                elementoEmpresa && elementoEmpresa.innerText != '' &&
                elementoUbicacion && elementoUbicacion.innerText != '' &&
                elementoModalidadTrabajo && elementoModalidadTrabajo.innerText != ''
            ) {
                validacionTituloActivo = true;
            };

            contage_tiempo = contage_tiempo + 1;
        }

        if (contage_tiempo > limite_tiempo) {
            throw "EnlaceVacante de la vacante no localizado";
        }

        textoElementoEmpresa = elementoEmpresa.innerText.trim();
        
        textoElementoUbicacion = elementoUbicacion.innerText.trim();

        ubicacionDividida = textoElementoUbicacion.split(',').map(item => item.trim());
        ubicacion.ciudad = ubicacionDividida[0] || null;
        ubicacion.region = ubicacionDividida[1] || null;
        ubicacion.pais = ubicacionDividida[2] || null;

        textoModalidadTrabajo = elementoModalidadTrabajo.innerText.trim();
    
        if (!listaModalidades.includes(textoModalidadTrabajo.toUpperCase())) {
            textoModalidadTrabajo = null;
        }

        if (elementoEnlaceVacante && elementoEnlaceVacante.href.includes('jobs')) {
            rutaEnlaceVacante = elementoEnlaceVacante.href
        }

        resultados.push({
            Vacante: textoEnlaceVacante,
            EnlaceVacante: rutaEnlaceVacante,
            NombreEmpresa: textoElementoEmpresa,
            ciudadVacante: ubicacion.ciudad,
            regionVacante: ubicacion.region,
            paisVacante: ubicacion.pais,
            ModalidadTrabajo: textoModalidadTrabajo,
        });
    };

    botónSiguiente = xpath(
        "((//main/div/div)[2]/div/div/div/div/div/button)[last()]"
    );

    validacionBotónSiguiente = false;
    if (botónSiguiente && botónSiguiente.length > 0) {
        botónSiguiente[0].scrollIntoView({block: 'center'});
        botónSiguiente[0].click();
        validacionBotónSiguiente = true;
    };

    await new Promise(resolve => setTimeout(resolve, 1000));
    contagePáginas = contagePáginas + 1;
};

console.table(
    resultados, 
    [
        "Vacante",
        "EnlaceVacante",
        "NombreEmpresa",
        "ciudadVacante",
        "regionVacante",
        "paisVacante",
        "ModalidadTrabajo"
    ]
);
