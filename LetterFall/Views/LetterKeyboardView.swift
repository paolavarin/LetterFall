import SwiftUI

struct LetterKeyboardView: View {
    let letters: [Character] = Array("ABCDEFGHIJKLMNOPQRSTUVWXYZ")

    let guessed: Set<Character>
    let correct: Set<Character>
    let isDisabled: Bool
    let onTap: (Character) -> Void

    private let cols = Array(repeating: GridItem(.flexible(), spacing: 10), count: 7)

    var body: some View {
        LazyVGrid(columns: cols, spacing: 10) {
            ForEach(letters, id: \.self) { ch in
                Button {
                    onTap(ch)
                } label: {
                    Text(String(ch))
                        .font(.system(size: 18, weight: .bold))
                        .frame(height: 44)
                        .frame(maxWidth: .infinity)
                        .background(keyBG(for: ch))
                        .foregroundStyle(keyFG(for: ch))
                        .clipShape(RoundedRectangle(cornerRadius: 12))
                        .overlay(
                            RoundedRectangle(cornerRadius: 12)
                                .stroke(Color.black.opacity(0.08), lineWidth: 1)
                        )
                }
                .buttonStyle(.plain)
                .disabled(isDisabled || guessed.contains(ch))
                .opacity((isDisabled || guessed.contains(ch)) ? 0.55 : 1)
            }
        }
        .padding(.horizontal, 18)
        .padding(.vertical, 12)
        .background(
            RoundedRectangle(cornerRadius: 18)
                .fill(Color.black.opacity(0.04))
        )
        .padding(.horizontal, 12)
    }

    private func keyBG(for ch: Character) -> Color {
        if correct.contains(ch) { return Color.green.opacity(0.20) }
        if guessed.contains(ch) { return Color.gray.opacity(0.18) }
        return Color.white.opacity(0.92)
    }

    private func keyFG(for ch: Character) -> Color {
        if correct.contains(ch) { return Color.green.opacity(0.95) }
        if guessed.contains(ch) { return Color.gray }
        return Color.blue
    }
}
