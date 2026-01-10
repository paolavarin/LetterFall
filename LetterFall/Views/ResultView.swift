import SwiftUI

struct ResultView: View {
    @EnvironmentObject var game: GameViewModel
    @Environment(\.dismiss) private var dismiss

    let didWin: Bool
    let word: String
    let difficulty: Difficulty

    private let winGreen = Color(red: 70/255, green: 190/255, blue: 110/255)
    private let navy = Color(red: 28/255, green: 45/255, blue: 74/255)
    private let buttonBlue = Color(red: 0/255, green: 122/255, blue: 255/255)

    var body: some View {
        VStack(spacing: 0) {

            // MARK: Header (LetterFall + corazones)
            HStack {
                Text("LetterFall")
                    .font(.system(size: 20, weight: .bold))
                    .foregroundStyle(navy)

                Spacer()

                HStack(spacing: 6) {
                    ForEach(0..<game.maxMistakes, id: \.self) { i in
                        Image(systemName: i < game.remainingLives ? "heart.fill" : "heart")
                            .foregroundStyle(.green)
                    }
                }
            }
            .padding(.horizontal, 20)
            .padding(.top, 12)

            Spacer()

            // MARK: Horca (sin persona si ganó)
            HangmanGallowsView(
                stage: didWin ? 1 : 6,
                lineColor: navy.opacity(0.5)
            )
            .frame(maxWidth: 280)
            .padding(.bottom, 10)

            // MARK: Textos
            Text(didWin ? "¡FELICIDADES!" : "¡PERDISTE!")
                .font(.system(size: 42, weight: .heavy))
                .foregroundStyle(didWin ? winGreen : .red)

            Text(didWin ? "GANASTE" : "LA PALABRA ERA")
                .font(.system(size: 22, weight: .bold))
                .foregroundStyle(navy.opacity(0.7))
                .padding(.top, 4)

            Text(spacedWord(word))
                .font(.system(size: 36, weight: .heavy))
                .foregroundStyle(navy)
                .padding(.top, 14)

            Spacer()

            // MARK: Botón
            Button {
                game.startNewGame(difficulty: difficulty)
                dismiss()
            } label: {
                Text("Volver a jugar")
                    .font(.system(size: 20, weight: .bold))
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 18)
                    .background(buttonBlue)
                    .foregroundStyle(.white)
                    .clipShape(RoundedRectangle(cornerRadius: 22))
                    .shadow(color: .black.opacity(0.25), radius: 10, y: 6)
                    .padding(.horizontal, 28)
            }

            Spacer(minLength: 24)
        }
        .navigationBarBackButtonHidden(true)
    }

    private func spacedWord(_ w: String) -> String {
        let letters = w.uppercased().filter { $0.isLetter }
        return letters.map { String($0) }.joined(separator: "  ")
    }
}
