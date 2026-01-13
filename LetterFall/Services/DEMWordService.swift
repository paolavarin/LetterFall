import Foundation

final class DEMWordService {
// api
    private let url = URL(string: "https://api.diccionariodemexico.mx/random")!

    func fetchRandomWord(for difficulty: Difficulty) async throws -> String? {
        let (data, response) = try await URLSession.shared.data(from: url)

        if let http = response as? HTTPURLResponse, http.statusCode != 200 {
            throw URLError(.badServerResponse)
        }

        let json = try JSONSerialization.jsonObject(with: data, options: [])

        var candidates: [String] = []
        collectStrings(from: json, into: &candidates)

        let cleaned = candidates
            .map { normalize($0) }
            .filter { isReasonable($0) }

        guard !cleaned.isEmpty else { return nil }

        let scored = cleaned.map { (word: $0, score: score($0, for: difficulty)) }

        
        let bestScore = scored.map(\.score).max() ?? Int.min
        if bestScore < 0 { return nil }

        
        let sorted = scored.sorted { $0.score > $1.score }
        let topCount = max(1, Int(Double(sorted.count) * 0.10))
        let topSlice = sorted.prefix(topCount)

        return topSlice.randomElement()?.word
    }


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


    private func normalize(_ input: String) -> String {
        let upper = input.uppercased()
        let noAccents = upper.folding(options: .diacriticInsensitive, locale: .current)
        return String(noAccents.filter { $0.isLetter })
    }

    private func isReasonable(_ w: String) -> Bool {
        guard !w.isEmpty else { return false }
        guard w.count >= 3 && w.count <= 16 else { return false }
        guard w.allSatisfy({ $0.isLetter }) else { return false }
        return true
    }


    private func score(_ word: String, for difficulty: Difficulty) -> Int {
        let ortho = orthoComplexity(word)

        
        let commonness = commonnessHeuristic(word)

        let lengthBonus = lengthHeuristic(word)

        switch difficulty {
        case .facil:
           
            return (commonness * 3) + (lengthBonus) - (ortho * 2)

        case .medio:
            return (commonness * 2) + (lengthBonus) + (ortho * 1)

        case .dificil:
            
            return (ortho * 3) + (lengthBonus) + (commonness * 1)
        }
    }

 
    private func orthoComplexity(_ w: String) -> Int {
        var score = 0

        if w.contains(where: { "KWXZ".contains($0) }) { score += 4 }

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

        score += consonantClusterPenalty(w)

        return score
    }

   
    private func commonnessHeuristic(_ w: String) -> Int {
        var score = 0

        let vowels = Set("AEIOU")
        let vowelCount = w.filter { vowels.contains($0) }.count
        score += min(6, vowelCount)

        if w.contains(where: { "KWXZ".contains($0) }) { score -= 6 }

        let cluster = consonantClusterPenalty(w)
        score -= cluster * 2

        if w.count >= 13 { score -= 2 }

       
        if w.count <= 3 { score -= 1 }

        return score
    }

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
                if run >= 3 { penalty += 1 }
            }
        }
        return penalty
    }
}

