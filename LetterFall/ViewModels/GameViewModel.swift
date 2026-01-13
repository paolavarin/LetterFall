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

    var maxMistakes: Int { difficulty.maxMistakes }
    var remainingLives: Int { max(0, maxMistakes - mistakes) }

    var displayWord: String {
        word.map { guessed.contains($0) ? String($0) : "_" }
            .joined(separator: " ")
    }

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

    private func loadWord() async {
        isLoading = true
        defer { isLoading = false }

        do {
            if let w = try await service.fetchRandomWord(for: difficulty), !w.isEmpty {
                word = w
                errorMessage = nil

                print("PALABRA EN JUEGO:", w)

                revealInitialLetters()
                return
            

            } else {
                word = ""
                errorMessage = "No se pudo obtener una palabra del diccionario."
                return
            }
        } catch {
            word = ""
            errorMessage = "Error al conectar con el diccionario."
            return
        }
    }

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

        if let v = vowelCandidates.randomElement() {
            chosen.append(v)
        }

        while chosen.count < min(n, uniqueLetters.count) {
            if let c = uniqueLetters.randomElement(), !chosen.contains(c) {
                chosen.append(c)
            }
        }

        for c in chosen {
            guessed.insert(c)
        }

        evaluateEnd()
    }
}

