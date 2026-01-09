import SwiftUI

struct ResultView: View {
    @EnvironmentObject var game: GameViewModel
    @Environment(\.dismiss) private var dismiss

    let didWin: Bool
    let word: String
    let difficulty: Difficulty

    var body: some View {
        VStack(spacing: 20) {
            Spacer()

            Image(systemName: didWin ? "checkmark.seal.fill" : "xmark.octagon.fill")
                .font(.system(size: 90))
                .foregroundStyle(didWin ? .green : .red)

            Text(didWin ? "¡FELICIDADES!" : "¡PERDISTE!")
                .font(.system(size: 36, weight: .bold))
                .foregroundStyle(didWin ? .green : .red)

            Text(word)
                .font(.system(size: 34, weight: .semibold))

            Spacer()

            Button {
                // ✅ reinicia y CIERRA esta pantalla
                game.startNewGame(difficulty: difficulty)
                dismiss()
            } label: {
                Text(didWin ? "Volver a jugar" : "Volver a intentar")
                    .font(.headline)
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 16)
                    .background(Color.blue)
                    .foregroundStyle(.white)
                    .clipShape(RoundedRectangle(cornerRadius: 18))
                    .padding(.horizontal, 24)
            }

            Spacer(minLength: 20)
        }
        .navigationBarBackButtonHidden(true)
    }
}

