export function xpath(expresion, contexto = document) {
    const documento = contexto.ownerDocument || contexto;
    const coincidencias = documento.evaluate(
        expresion, contexto, null, XPathResult.ORDERED_NODE_SNAPSHOT_TYPE, null
    );
    return Array.from({ length: coincidencias.snapshotLength }, (_, indice) =>
        coincidencias.snapshotItem(indice)
    );
}
