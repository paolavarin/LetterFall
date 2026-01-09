import SwiftUI

struct ContentView: View {
    @StateObject private var game = GameViewModel()

    var body: some View {
        NavigationStack {
            StartView()
        }
        .environmentObject(game) // ✅ SOLO AQUÍ (una vez)
    }
}
