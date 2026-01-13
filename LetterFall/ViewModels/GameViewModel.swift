import Foundation
import SwiftUI
import Combine

@MainActor
final class GameViewModel: ObservableObject {

    @Published var isLoading = false
    @Published var errorMessage: String?

    @Published var difficulty: Difficulty = .facil
    @Published private(set) var word: String = ""
    @Published private(set) var guessed: Set<Character> = []
    @Published private(set) var mistakes: Int = 0

    @Published var didWin = false
    @Published var didLose = false

    private let service = DEMWordService()

    // MARK: - Computed

    var maxMistakes: Int { difficulty.maxMistakes }
    var remainingLives: Int { max(0, maxMistakes - mistakes) }

    var displayWord: String {
        word.map { guessed.contains($0) ? String($0) : "_" }
            .joined(separator: " ")
    }

    // MARK: - Game Flow

    func startNewGame(difficulty: Difficulty) {
        self.difficulty = difficulty
        guessed = []
        mistakes = 0
        didWin = false
        didLose = false
        errorMessage = nil
        word = ""

        Task { await loadWord() }
    }

    func pick(letter: Character) {
        guard !didWin, !didLose else { return }
        guard !guessed.contains(letter) else { return }
        guard !word.isEmpty else { return }

        guessed.insert(letter)

        if !word.contains(letter) {
            mistakes += 1
        }

        evaluateEnd()
    }

    private func evaluateEnd() {
        guard !word.isEmpty else { return }
        let allGuessed = word.allSatisfy { guessed.contains($0) }

        if allGuessed {
            didWin = true
        } else if mistakes >= maxMistakes {
            didLose = true
        }
    }

    // MARK: - Word Loading

    private func loadWord() async {
        isLoading = true
        defer { isLoading = false }

        // 1) intenta con API varias veces
        for attempt in 1...30 {
            do {
                if let w = try await service.fetchRandomWord(for: difficulty), !w.isEmpty {
                    word = w
                    errorMessage = nil
                    print("✅ Usando API (intento \(attempt)):", w)
                    revealInitialLetters()
                    return
                }
            } catch {
                // si quieres ver el error real:
                print("❌ Error API (intento \(attempt)):", error.localizedDescription)
            }
        }

        // 2) fallback local
        let fallback = localWord(for: difficulty)
        print("📦 Fallback usado:", fallback)
        word = fallback
        errorMessage = nil
        revealInitialLetters()
    }

    // MARK: - Reveal Letters (Hints)

    private func revealInitialLetters() {
        let n = difficulty.revealedLettersCount
        guard n > 0 else { return }
        guard !word.isEmpty else { return }

        let letters = Array(word)
        let uniqueLetters = Array(Set(letters))

        guard !uniqueLetters.isEmpty else { return }

        var chosen: [Character] = []
        let vowels: Set<Character> = ["A","E","I","O","U"]
        let vowelCandidates = uniqueLetters.filter { vowels.contains($0) }

        // 1) Intenta meter 1 vocal primero (si existe)
        if let v = vowelCandidates.randomElement() {
            chosen.append(v)
        }

        // 2) Completa hasta n con letras distintas
        while chosen.count < min(n, uniqueLetters.count) {
            if let c = uniqueLetters.randomElement(), !chosen.contains(c) {
                chosen.append(c)
            }
        }

        // Inserta sin penalizar
        for c in chosen {
            guessed.insert(c)
        }

        evaluateEnd()
    }

    // MARK: - Local fallback words

    private func localWord(for difficulty: Difficulty) -> String {
        switch difficulty {
        case .facil:
            let words = [
                "CASA","PERRO","GATO","LUNA","MESA","AGUA","FLOR","BOLA","ROPA",
                "RANA","NUBE","TREN","SILLA","PLATO","VINO"
            ].map { $0.uppercased() }
                .filter { difficulty.lengthRange.contains($0.count) }

            return words.randomElement() ?? "CASA"

        case .medio:
            let words = [
                "VENTANA",
                "ESCUELA",
                "JUGADOR",
                "HISTORIA",
                "CULTURA",
                "BOTELLA",
                "TECLADO",
                "PANTALLA"
            ].map { $0.uppercased() }
                .filter { difficulty.lengthRange.contains($0.count) }

            return words.randomElement() ?? "VENTANA"

        case .dificil:
            let words = [
                "ELECTRICIDAD",
                "PROGRAMACION",
                "CONSTITUCION",
                "CONOCIMIENTO",
                "ADMINISTRACION"
            ].map { $0.uppercased() }
                .filter { difficulty.lengthRange.contains($0.count) }

            return words.randomElement() ?? "PROGRAMACION"
        }
    }
}
