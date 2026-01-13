import SwiftUI

struct GameView: View {
    @EnvironmentObject var game: GameViewModel
    let difficulty: Difficulty

    @State private var showResult = false

    @State private var swingAngle: Double = 0
    @State private var shakeX: CGFloat = 0
    @State private var prevLives: Int = 0

    var body: some View {
        VStack(spacing: 16) {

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

            HangmanGallowsView(
                stage: hangStage,
                lineColor: .black.opacity(0.85),
                swingAngle: swingAngle,
                shakeX: shakeX
            )

            Text(game.displayWord.isEmpty ? " " : game.displayWord)
                .font(.system(size: 34, weight: .semibold))
                .padding(.top, 6)

            if game.isLoading {
                ProgressView().padding(.top, 8)
            }

            Spacer()

            LetterKeyboardView(
                guessed: game.guessed,
                correct: correctLetters,
                isDisabled: game.didWin || game.didLose || game.word.isEmpty || game.isLoading
            ) { ch in
                let before = game.remainingLives
                game.pick(letter: ch)

                DispatchQueue.main.async {
                    if game.remainingLives < before {
                        animateWrong()
                    }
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
            prevLives = game.remainingLives
        }
        .onChange(of: game.didWin) { newValue in
            if newValue { showResult = true }
        }
        .onChange(of: game.didLose) { newValue in
            if newValue { showResult = true }
        }
    }

   
    private var hangStage: Int {
        let mistakes = max(0, game.maxMistakes - game.remainingLives)
        return min(6, mistakes)
    }

    private var correctLetters: Set<Character> {
        let wordSet = Set(game.word.uppercased().filter { $0.isLetter })
        return wordSet.intersection(game.guessed)
    }

    private func animateWrong() {
        withAnimation(.easeInOut(duration: 0.08)) { shakeX = -10 }
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.08) {
            withAnimation(.easeInOut(duration: 0.08)) { shakeX = 10 }
        }
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.16) {
            withAnimation(.easeOut(duration: 0.10)) { shakeX = 0 }
        }

        withAnimation(.easeInOut(duration: 0.22)) { swingAngle = 10 }
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.22) {
            withAnimation(.easeInOut(duration: 0.22)) { swingAngle = -6 }
        }
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.44) {
            withAnimation(.easeOut(duration: 0.20)) { swingAngle = 0 }
        }
    }
}
