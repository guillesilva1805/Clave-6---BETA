import Foundation

struct DisciplinaActividad: Identifiable, Hashable, Equatable {
    let id = UUID()
    let nombre: String
    let actividades: [String]
    
    static func == (lhs: DisciplinaActividad, rhs: DisciplinaActividad) -> Bool {
        lhs.nombre == rhs.nombre && lhs.actividades == rhs.actividades
    }
    
    func hash(into hasher: inout Hasher) {
        hasher.combine(nombre)
        hasher.combine(actividades)
    }
}

struct DisciplinasYActividades {
    static let todas: [DisciplinaActividad] = [
        DisciplinaActividad(nombre: "MDT", actividades: [
            "Desbroce manual",
            "Desbroce con equipo",
            "Construccion de acceso",
            "Excavacion puntual con equipo",
            "Excavacion manual",
            "Excavacion masiva",
            "Perfilado",
            "Relleno controlado puntual",
            "Relleno controlado masivo",
            "Relleno no controlado",
            "Instalacion de cable de tierra p/contrapeso"
        ]),
        DisciplinaActividad(nombre: "TOPOGRAFIA", actividades: [
            "Replanteo topografico de trazo",
            "Replanteo topografico de acceso",
            "Replanteo topografico de torre",
            "Replanteo topografico en Subestacion",
            "Liberacion topografica"
        ]),
        DisciplinaActividad(nombre: "CIVIL", actividades: [
            "Colocacion de solado",
            "Colocacion de acero de refuerzo",
            "Colocacion encofrado",
            "Retiro de encofrado",
            "Colocacion de anclajes",
            "Colocacion de concreto 240 manual",
            "Colocacion de concreto 240 con mixer",
            "Colocacion de muro block"
        ]),
        DisciplinaActividad(nombre: "MONTAJE", actividades: [
            "Seleccion de elementos",
            "Transporte de estructuras",
            "Prearmado",
            "Izaje de estructuras",
            "Revision y Verticalizacion",
            "Torqueo",
            "Instalación de señaletica"
        ]),
        DisciplinaActividad(nombre: "TENDIDO", actividades: [
            "Instalacion de poleas manual",
            "Instalacion de poleas con winche",
            "Riega de cordina",
            "Tendido de conductor",
            "Tendido de OPGW",
            "Tendido de cable de guarda",
            "Tendido de ADSS",
            "Flechado, amarre y engrapado",
            "Instalacion de amortiguadores",
            "Instalacion de cajas de empalme"
        ]),
        DisciplinaActividad(nombre: "ELECTRICIDAD", actividades: [
            "Tendido de barras",
            "Montaje de tableros",
            "Cableado y conexionado MD",
            "Cableado y conexionado BT",
            "Instalación de malla a tierra",
            "Soldadura exotermica",
            "Instalacion de luminaria",
            "Instalacion de tomacorriente, interruptor, pararrayos",
            "Instalacion de tuberia PVC bancoducto"
        ])
    ]
} 