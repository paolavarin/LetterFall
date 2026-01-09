import SwiftUI

struct GameView: View {
    @EnvironmentObject var game: GameViewModel
    let difficulty: Difficulty

    @State private var showResult = false
    private let letters = Array("ABCDEFGHIJKLMNOPQRSTUVWXYZ")

    var body: some View {
        VStack(spacing: 16) {

            // Top bar
            HStack {
                Spacer()
                Text("LetterFall")
                    .font(.headline)
                Spacer()

                // vidas
                HStack(spacing: 4) {
                    ForEach(0..<game.maxMistakes, id: \.self) { i in
                        Image(systemName: i < game.remainingLives ? "heart.fill" : "heart")
                    }
                }
            }
            .padding(.top, 8)

            Spacer()

            Image(systemName: "figure.stand")
                .font(.system(size: 90))

            Text(game.displayWord.isEmpty ? " " : game.displayWord)
                .font(.system(size: 34, weight: .semibold))
                .padding(.top, 8)

            if game.isLoading {
                ProgressView().padding(.top, 8)
            }

            Spacer()

            // Teclado
            let columns = Array(repeating: GridItem(.flexible(), spacing: 10), count: 7)

            LazyVGrid(columns: columns, spacing: 10) {
                ForEach(letters, id: \.self) { ch in
                    Button {
                        game.pick(letter: ch)
                    } label: {
                        Text(String(ch))
                            .font(.headline)
                            .frame(maxWidth: .infinity)
                            .frame(height: 44)
                            .background(Color.gray.opacity(0.15))
                            .clipShape(RoundedRectangle(cornerRadius: 10))
                    }
                    .disabled(game.guessed.contains(ch) || game.didWin || game.didLose || game.word.isEmpty)
                }
            }

            Spacer(minLength: 10)
        }
        .padding(.horizontal)
        .navigationBarTitleDisplayMode(.inline)
        .navigationDestination(isPresented: $showResult) {
            ResultView(didWin: game.didWin, word: game.word, difficulty: difficulty)
        }
        .onAppear {
            game.startNewGame(difficulty: difficulty)
        }
        .onChange(of: game.didWin) { newValue in
            if newValue { showResult = true }
        }
        .onChange(of: game.didLose) { newValue in
            if newValue { showResult = true }
        }
    }
}

