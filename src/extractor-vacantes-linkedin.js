import { xpath } from './utils/xpath.mjs';
globalThis.xpath = xpath;
var resultados = globalThis.resultados = [];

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
        var enlaceVacante = false;
        var textoEnlace = false;

        var validacionElementoActivo = false;
        while (!validacionElementoActivo) {
            await new Promise(resolve => setTimeout(resolve, 1000));

            elementoCardVacante = xpath("(.//p/span)[2]", elemento)[0];
            elementoEmpresa = xpath("((//main/div/div)[2]/div/div/div/div/div//p/a)[1]")[0];

            if (
                elementoCardVacante && elementoCardVacante.innerText != '' &&
                elementoEmpresa && elementoEmpresa.innerText != ''
            ) {
                validacionElementoActivo = true;
            };
        }

        elementoCardVacante.scrollIntoView({block: 'center'});
        elementoCardVacante.click();

        textoEnlace = elementoCardVacante.innerText.trim();
        textoEnlace = textoEnlace.replace('Seleccionado, ', '');
        textoEnlace = textoEnlace.split('\n')[0];

        var validacionTituloActivo = false;
        var limite_tiempo = 120;
        var contage_tiempo = 1;
        while (!validacionTituloActivo && contage_tiempo <= limite_tiempo) {
            await new Promise(resolve => setTimeout(resolve, 1000));

            enlaceVacante = xpath(`//p/a[contains(text(), "${textoEnlace}")]`)[0];

            if (enlaceVacante && enlaceVacante.innerText != '') {
                validacionTituloActivo = true;
            };

            contage_tiempo = contage_tiempo + 1;
        }

        if (contage_tiempo > limite_tiempo) {
            throw "Enlace de la vacante no localizado";
        }
    
        if (enlaceVacante && enlaceVacante.href.includes('jobs')) {
            resultados.push({
                Vacante: textoEnlace,
                Enlace: enlaceVacante.href
            });
        }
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

console.table(resultados, ['Vacante', 'Enlace']);
