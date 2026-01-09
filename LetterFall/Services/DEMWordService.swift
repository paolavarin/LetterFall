import Foundation

final class DEMWordService {

    private let url = URL(string: "https://api.diccionariodemexico.mx/random")!

    func fetchRandomWord(for difficulty: Difficulty) async throws -> String? {
        let (data, response) = try await URLSession.shared.data(from: url)

        if let http = response as? HTTPURLResponse, http.statusCode != 200 {
            throw URLError(.badServerResponse)
        }

        let json = try JSONSerialization.jsonObject(with: data, options: [])

        var candidates: [String] = []
        collectStrings(from: json, into: &candidates)

        // Normaliza + filtra basura
        let cleaned = candidates
            .map { normalize($0) }
            .filter { isReasonable($0) }

        guard !cleaned.isEmpty else { return nil }

        // Score por dificultad y elegir la mejor (o top)
        let scored = cleaned.map { (word: $0, score: score($0, for: difficulty)) }

        // Si todo sale muy bajo, regresa nil para que tu VM haga fallback
        let bestScore = scored.map(\.score).max() ?? Int.min
        if bestScore < 0 { return nil }

        // Agarra random entre el top 10% (para que no repita siempre la misma “mejor”)
        let sorted = scored.sorted { $0.score > $1.score }
        let topCount = max(1, Int(Double(sorted.count) * 0.10))
        let topSlice = sorted.prefix(topCount)

        return topSlice.randomElement()?.word
    }

    // MARK: - Helpers (JSON)

    private func collectStrings(from any: Any, into arr: inout [String]) {
        if let s = any as? String {
            arr.append(s)
            return
        }
        if let dict = any as? [String: Any] {
            for (_, v) in dict { collectStrings(from: v, into: &arr) }
            return
        }
        if let list = any as? [Any] {
            for v in list { collectStrings(from: v, into: &arr) }
            return
        }
    }

    // MARK: - Texto

    private func normalize(_ input: String) -> String {
        let upper = input.uppercased()
        let noAccents = upper.folding(options: .diacriticInsensitive, locale: .current)
        return String(noAccents.filter { $0.isLetter })
    }

    /// “Razonable” = no vacío, tamaño decente, no puro raro.
    private func isReasonable(_ w: String) -> Bool {
        guard !w.isEmpty else { return false }
        guard w.count >= 3 && w.count <= 16 else { return false }
        guard w.allSatisfy({ $0.isLetter }) else { return false }
        return true
    }

    // MARK: - Scoring (dificultad real)

    private func score(_ word: String, for difficulty: Difficulty) -> Int {
        // 1) Complejidad ortográfica
        let ortho = orthoComplexity(word)

        // 2) “Comunidad” aproximada (heurística)
        //    - penaliza letras raras y clusters raros para "fácil"
        let commonness = commonnessHeuristic(word)

        // 3) Longitud (suave, no manda)
        let lengthBonus = lengthHeuristic(word)

        switch difficulty {
        case .facil:
            // Queremos MUY común y POCA complejidad
            // Mucha complejidad resta
            return (commonness * 3) + (lengthBonus) - (ortho * 2)

        case .medio:
            // Balance: algo de reto pero no alien
            return (commonness * 2) + (lengthBonus) + (ortho * 1)

        case .dificil:
            // Queremos ortografía retadora, común ya no importa tanto
            return (ortho * 3) + (lengthBonus) + (commonness * 1)
        }
    }

    /// Sube con cosas “difíciles” en español: K/W/X/Z, HUE/HUA, GUE/GUI, QUE/QUI, LL/RR, muchas consonantes seguidas.
    private func orthoComplexity(_ w: String) -> Int {
        var score = 0

        // letras raras
        if w.contains(where: { "KWXZ".contains($0) }) { score += 4 }

        // patrones
        let patterns: [(String, Int)] = [
            ("HUE", 3), ("HUA", 3),
            ("GUE", 2), ("GUI", 2),
            ("QUE", 2), ("QUI", 2),
            ("LL", 2), ("RR", 2),
            ("CH", 1)
        ]
        for (p, s) in patterns {
            if w.contains(p) { score += s }
        }

        // clusters de consonantes (3+ seguidas)
        score += consonantClusterPenalty(w)

        return score
    }

    /// “Común” aproximado:
    /// - bonifica vocales
    /// - penaliza K/W/X/Z
    /// - penaliza clusters consonantes
    /// - penaliza demasiado largo (ligero)
    private func commonnessHeuristic(_ w: String) -> Int {
        var score = 0

        let vowels = Set("AEIOU")
        let vowelCount = w.filter { vowels.contains($0) }.count
        score += min(6, vowelCount) // hasta +6

        if w.contains(where: { "KWXZ".contains($0) }) { score -= 6 }

        let cluster = consonantClusterPenalty(w)
        score -= cluster * 2

        if w.count >= 13 { score -= 2 } // ligero

        // si es extremadamente corta, puede ser ambigua, baja un poco
        if w.count <= 3 { score -= 1 }

        return score
    }

    /// Longitud como “apoyo”, no como regla dura
    private func lengthHeuristic(_ w: String) -> Int {
        switch w.count {
        case 4...8: return 2
        case 9...12: return 1
        case 3: return 0
        default: return 0
        }
    }

    private func consonantClusterPenalty(_ w: String) -> Int {
        let vowels = Set("AEIOU")
        var run = 0
        var penalty = 0

        for ch in w {
            if vowels.contains(ch) {
                run = 0
            } else {
                run += 1
                if run >= 3 { penalty += 1 } // cada letra extra en racha suma
            }
        }
        return penalty
    }
}

