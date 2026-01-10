import SwiftUI

struct StartView: View {

    private let primaryBlue = Color(red: 47/255, green: 111/255, blue: 126/255)
    private let primaryDark = Color(red: 36/255, green: 58/255, blue: 94/255)

    @State private var show = false

    // Animación “colgando”
    @State private var logoArrived = false
    @State private var logoAngle: Double = -35   // empieza inclinado (como cayendo/colgando)
    @State private var logoOpacity: Double = 0.0

    var body: some View {
        ZStack {
            primaryBlue.ignoresSafeArea()

            VStack {
                Spacer()

                VStack(spacing: 10) {

                    Text("LetterFall")
                        .font(.system(size: 46, weight: .heavy))
                        .foregroundStyle(.white)

                    Text("Donde las letras se vuelven retos")
                        .font(.system(size: 18, weight: .semibold))
                        .foregroundStyle(.white.opacity(0.95))

                    Image("logo_icon")
                        .resizable()
                        .scaledToFit()
                        .frame(width: 360, height: 360)
                        .padding(.top, 8)
                        .padding(.bottom, 6)

                        // ✅ Arranca fuera (esquina superior izquierda)
                        .offset(
                            x: logoArrived ? 0 : -240,
                            y: logoArrived ? 0 : -260
                        )

                        // ✅ “Colgando” desde la esquina (ancla topLeading)
                        .rotationEffect(.degrees(logoAngle), anchor: .topLeading)

                        // Un poquito de sombra para que se note el movimiento
                        .shadow(color: .black.opacity(0.35), radius: 14, x: 0, y: 10)

                        // Aparición suave
                        .opacity(logoOpacity)

                    NavigationLink {
                        DifficultyView()
                    } label: {
                        Text("EMPEZAR PARTIDA")
                            .font(.system(size: 18, weight: .bold))
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, 16)
                            .background(primaryDark)
                            .foregroundStyle(.white)
                            .clipShape(RoundedRectangle(cornerRadius: 26))
                            .padding(.horizontal, 28)
                            .shadow(color: .black.opacity(0.35), radius: 12, y: 6)
                    }

                    NavigationLink {
                        InstructionsView()
                    } label: {
                        Label("Instrucciones", systemImage: "info.circle")
                            .font(.system(size: 18, weight: .bold))
                            .foregroundStyle(.white)
                    }
                    .padding(.top, 4)

                }
                .opacity(show ? 1 : 0)
                .offset(y: show ? 0 : 20)
                .animation(.easeOut(duration: 0.6), value: show)

                Spacer()
            }
        }
        .onAppear {
            show = true

            // 1) aparece y “cae” desde la esquina
            withAnimation(.easeIn(duration: 0.18)) {
                logoOpacity = 1
            }
            withAnimation(.spring(response: 0.95, dampingFraction: 0.78)) {
                logoArrived = true
                logoAngle = 12   // llega “pasándose” un poquito (como peso real)
            }

            // 2) balanceo (swing) y asentado
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.70) {
                withAnimation(.easeInOut(duration: 0.35)) { logoAngle = -8 }
            }
            DispatchQueue.main.asyncAfter(deadline: .now() + 1.05) {
                withAnimation(.easeInOut(duration: 0.28)) { logoAngle = 4 }
            }
            DispatchQueue.main.asyncAfter(deadline: .now() + 1.30) {
                withAnimation(.easeOut(duration: 0.22)) { logoAngle = 0 } // queda quieto
            }
        }
        .toolbarBackground(.hidden, for: .navigationBar)
        .navigationBarTitleDisplayMode(.inline)
    }
}


