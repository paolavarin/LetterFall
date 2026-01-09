import Foundation

enum Difficulty: String, CaseIterable, Identifiable {
    case facil = "Fácil"
    case medio = "Medio"
    case dificil = "Difícil"

    var id: String { rawValue }

    var maxMistakes: Int {
        switch self {
        case .facil: return 8
        case .medio: return 6
        case .dificil: return 4
        }
    }

    /// Rango de longitud de palabra por dificultad
    var lengthRange: ClosedRange<Int> {
        switch self {
        case .facil: return 4...6
        case .medio: return 7...9
        case .dificil: return 10...14
        }
    }

    /// ✅ Cuántas letras se revelan al iniciar
    var revealedLettersCount: Int {
        switch self {
        case .facil: return 2
        case .medio: return 1
        case .dificil: return 0
        }
    }
}
