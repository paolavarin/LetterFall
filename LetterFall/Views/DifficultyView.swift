import SwiftUI

struct DifficultyView: View {
    @EnvironmentObject var game: GameViewModel
    @Environment(\.dismiss) private var dismiss

    // Fondo principal
    private let primaryBlue = Color(red: 47/255, green: 111/255, blue: 126/255)

    // Paleta refinada
    private let titleWhite = Color.white
    private let ink = Color(red: 28/255, green: 45/255, blue: 74/255)         // texto oscuro elegante
    private let easyBG = Color(red: 240/255, green: 244/255, blue: 242/255)    // crema
    private let mediumBG = Color(red: 167/255, green: 186/255, blue: 196/255)  // azul gris claro
    private let hardBG = Color(red: 24/255, green: 45/255, blue: 78/255)       // navy profundo

    var body: some View {
        ZStack {
            primaryBlue.ignoresSafeArea()

            VStack(spacing: 18) {

                // Botón de regreso
                HStack {
                    Button { dismiss() } label: {
                        Image(systemName: "chevron.left")
                            .font(.system(size: 20, weight: .bold))
                            .foregroundStyle(.white)
                            .frame(width: 44, height: 44)
                            .contentShape(Rectangle())
                    }
                    Spacer()
                }
                .padding(.horizontal, 18)
                .padding(.top, 8)

                // Título y subtítulo (más grandes y agrupados)
                VStack(spacing: 8) {
                    Text("LetterFall")
                        .font(.system(size: 48, weight: .heavy))
                        .foregroundStyle(titleWhite)

                    Text("Elige tu dificultad")
                        .font(.system(size: 22, weight: .semibold))
                        .foregroundStyle(titleWhite.opacity(0.95))
                }
                .padding(.top, 26) // baja el bloque completo

                Spacer(minLength: 14)

                // Botones de dificultad
                VStack(spacing: 18) {
                    ForEach(Difficulty.allCases) { diff in
                        NavigationLink {
                            GameView(difficulty: diff)
                        } label: {
                            Text(diff.rawValue)
                                .font(.system(size: 34, weight: .heavy))
                                .frame(maxWidth: .infinity)
                                .padding(.vertical, 28)
                                .background(buttonBackground(for: diff))
                                .foregroundStyle(buttonTextColor(for: diff))
                                .clipShape(RoundedRectangle(cornerRadius: 26))
                                .shadow(color: .black.opacity(0.22), radius: 10, y: 6)
                        }
                        .buttonStyle(.plain)
                    }
                }
                .padding(.horizontal, 26)

                Spacer()
            }
        }
        .navigationBarBackButtonHidden(true)
        .toolbarBackground(.hidden, for: .navigationBar)
        .navigationBarTitleDisplayMode(.inline)
    }

    // MARK: - Colores por dificultad
    private func buttonBackground(for diff: Difficulty) -> Color {
        switch diff {
        case .facil:
            return easyBG
        case .medio:
            return mediumBG
        case .dificil:
            return hardBG
        }
    }

    private func buttonTextColor(for diff: Difficulty) -> Color {
        switch diff {
        case .facil:
            return ink
        case .medio, .dificil:
            return .white
        }
    }
}

