import Foundation

struct Articulo: Decodable {
    let palabra: String

    init(palabra: String) {
        self.palabra = palabra
    }

    enum CodingKeys: String, CodingKey {
        case palabra, Palabra
        case lema, Lema
        case texto, Texto
        case forma, Forma
        case palabraFormada, PalabraFormada
        case palabraAleatoriaFormada, PalabraAleatoriaFormada
    }

    init(from decoder: Decoder) throws {
        let c = try decoder.container(keyedBy: CodingKeys.self)

        let keys: [CodingKeys] = [
            .palabra, .Palabra,
            .palabraFormada, .PalabraFormada,
            .palabraAleatoriaFormada, .PalabraAleatoriaFormada,
            .lema, .Lema,
            .texto, .Texto,
            .forma, .Forma
        ]

        for k in keys {
            if let v = try? c.decode(String.self, forKey: k),
               !v.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty {
                palabra = v
                return
            }
        }

        palabra = ""
    }
}

