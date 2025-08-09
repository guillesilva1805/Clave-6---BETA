import Foundation

struct DisciplinaOffline {
    let nombre: String
    let actividades: [String]
}

struct OfflineData {
    static let disciplinas: [DisciplinaOffline] = [
        DisciplinaOffline(nombre: "MDT", actividades: [
            "Desbroce manual",
            "Desbroce con equipo",
            "Construcción de acceso",
            "Excavación puntual con equipo",
            "Excavación manual",
            "Excavación masiva",
            "Perfilado",
            "Relleno controlado puntual",
            "Relleno controlado masivo",
            "Relleno no controlado",
            "Instalación de cable de tierra p/contrapeso"
        ]),
        DisciplinaOffline(nombre: "TOPOGRAFIA", actividades: [
            "Replanteo topográfico de trazo",
            "Replanteo topográfico de acceso",
            "Replanteo topográfico de torre",
            "Replanteo topográfico en Subestación",
            "Liberación topográfica"
        ]),
        DisciplinaOffline(nombre: "CIVIL", actividades: [
            "Colocación de solado",
            "Colocación de acero de refuerzo",
            "Colocación encofrado",
            "Retiro de encofrado",
            "Colocación de anclajes",
            "Colocación de concreto 240 manual",
            "Colocación de concreto 240 con mixer",
            "Colocación de muro block"
        ]),
        DisciplinaOffline(nombre: "MONTAJE", actividades: [
            "Selección de elementos",
            "Transporte de estructuras",
            "Prearmado",
            "Izaje de estructuras",
            "Revisión y verticalización",
            "Torquero",
            "Instalación de señalética"
        ]),
        DisciplinaOffline(nombre: "TENDIDO", actividades: [
            "Instalación de poleas manual",
            "Instalación de poleas con winche",
            "Riega de cordina",
            "Tendido de conductor",
            "Tendido de OPGW",
            "Tendido de cable de guarda",
            "Tendido de ADSS",
            "Flechado, amarre y engrapado",
            "Instalación de amortiguadores",
            "Instalación de cajas de empalme"
        ]),
        DisciplinaOffline(nombre: "ELECTRICIDAD", actividades: [
            "Tendido de barras",
            "Montaje de tableros",
            "Cableado y conexionado MD",
            "Cableado y conexionado BT",
            "Instalación de malla a tierra",
            "Soldadura exotérmica",
            "Instalación de luminaria",
            "Instalación de tomacorriente, interruptor, pararrayos",
            "Instalación de tubería PVC bancoducto"
        ])
    ]
} 
