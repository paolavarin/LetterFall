import SwiftUI

struct DifficultyView: View {
    @EnvironmentObject var game: GameViewModel

    var body: some View {
        VStack(spacing: 24) {
            Text("Selecciona dificultad")
                .font(.largeTitle.bold())
                .padding(.top, 20)

            ForEach(Difficulty.allCases) { diff in
                NavigationLink {
                    GameView(difficulty: diff)
                } label: {
                    Text(diff.rawValue)
                        .font(.headline)
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 14)
                        .background(color(for: diff))
                        .foregroundStyle(textColor(for: diff))
                        .clipShape(RoundedRectangle(cornerRadius: 16))
                        .padding(.horizontal, 24)
                }
            }

            Spacer()
        }
        .navigationTitle("Dificultad")
        .navigationBarTitleDisplayMode(.inline)
    }

    private func color(for diff: Difficulty) -> Color {
        switch diff {
        case .facil: return .green.opacity(0.20)
        case .medio: return .yellow.opacity(0.25)
        case .dificil: return .red.opacity(0.18)
        }
    }

    private func textColor(for diff: Difficulty) -> Color {
        switch diff {
        case .facil: return .green
        case .medio: return .orange
        case .dificil: return .red
        }
    }
}

