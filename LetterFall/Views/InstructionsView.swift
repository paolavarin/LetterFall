import SwiftUI

struct InstructionsView: View {
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        NavigationStack {
            VStack(alignment: .leading, spacing: 14) {

                Text("¿Cómo se juega?")
                    .font(.title2.bold())

                Text("• Elige una dificultad.\n• Adivina la palabra tocando letras.\n• Cada error te quita una vida.\n• Ganas si completas la palabra antes de quedarte sin vidas.")
                    .font(.body)

                Spacer()
            }
            .padding(20)
            .navigationTitle("Instrucciones")
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button("Cerrar") { dismiss() }
                }
            }
        }
    }
}
