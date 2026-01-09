import SwiftUI

struct StartView: View {
    var body: some View {
        VStack(spacing: 18) {
            Spacer()
            Text("LetterFall")
                .font(.system(size: 40, weight: .bold))

            Text("Pantalla Principal")
                .foregroundStyle(.secondary)

            NavigationLink {
                DifficultyView()
            } label: {
                Image(systemName: "questionmark.circle")
                    .font(.system(size: 60, weight: .semibold))
                    .padding(.top, 10)
            }

            Spacer()

            NavigationLink {
                DifficultyView()
            } label: {
                Text("EMPEZAR PARTIDA")
                    .font(.headline)
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 14)
                    .background(Color.blue)
                    .foregroundStyle(.white)
                    .clipShape(RoundedRectangle(cornerRadius: 18))
                    .padding(.horizontal, 24)
            }

            Spacer()
        }
        .padding()
    }
}

