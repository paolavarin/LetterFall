import SwiftUI

struct HangmanGallowsView: View {
    /// 0 = nada, 6 = completo
    let stage: Int
    var lineColor: Color = Color.black.opacity(0.85)

    // animación opcional
    var swingAngle: Double = 0
    var shakeX: CGFloat = 0

    var body: some View {
        ZStack {
            GallowsShape()
                .stroke(lineColor, style: StrokeStyle(lineWidth: 6, lineCap: .round, lineJoin: .round))

            if stage >= 1 {
                RopeShape()
                    .stroke(lineColor, style: StrokeStyle(lineWidth: 6, lineCap: .round, lineJoin: .round))
            }
            if stage >= 2 { HeadShape().stroke(lineColor, lineWidth: 6) }
            if stage >= 3 { BodyShape().stroke(lineColor, style: StrokeStyle(lineWidth: 6, lineCap: .round)) }
            if stage >= 4 { ArmsShape().stroke(lineColor, style: StrokeStyle(lineWidth: 6, lineCap: .round)) }
            if stage >= 5 { LeftLegShape().stroke(lineColor, style: StrokeStyle(lineWidth: 6, lineCap: .round)) }
            if stage >= 6 { RightLegShape().stroke(lineColor, style: StrokeStyle(lineWidth: 6, lineCap: .round)) }
        }
        .frame(maxWidth: .infinity)
        .aspectRatio(1.15, contentMode: .fit)     // ✅ asegura que se vea TODO completo
        .padding(.horizontal, 34)
        .rotationEffect(.degrees(swingAngle), anchor: .top)
        .offset(x: shakeX)
    }
}

// MARK: - Shapes
private struct GallowsShape: Shape {
    func path(in r: CGRect) -> Path {
        var p = Path()
        let baseY = r.maxY * 0.92
        let leftX = r.minX + r.width * 0.18
        let topY  = r.minY + r.height * 0.12
        let beamX = r.minX + r.width * 0.72

        p.move(to: CGPoint(x: leftX - 40, y: baseY))
        p.addLine(to: CGPoint(x: leftX + 70, y: baseY))

        p.move(to: CGPoint(x: leftX, y: baseY))
        p.addLine(to: CGPoint(x: leftX, y: topY))

        p.addLine(to: CGPoint(x: beamX, y: topY))

        p.move(to: CGPoint(x: leftX, y: topY + 40))
        p.addLine(to: CGPoint(x: leftX + 80, y: topY + 10))
        return p
    }
}

private struct RopeShape: Shape {
    func path(in r: CGRect) -> Path {
        var p = Path()
        let topY  = r.minY + r.height * 0.12
        let beamX = r.minX + r.width * 0.72
        let ropeEndY = topY + r.height * 0.12
        p.move(to: CGPoint(x: beamX, y: topY))
        p.addLine(to: CGPoint(x: beamX, y: ropeEndY))
        return p
    }
}

private struct HeadShape: Shape {
    func path(in r: CGRect) -> Path {
        var p = Path()
        let topY  = r.minY + r.height * 0.12
        let beamX = r.minX + r.width * 0.72
        let center = CGPoint(x: beamX, y: topY + r.height * 0.18)
        p.addEllipse(in: CGRect(x: center.x - 28, y: center.y - 28, width: 56, height: 56))
        return p
    }
}

private struct BodyShape: Shape {
    func path(in r: CGRect) -> Path {
        var p = Path()
        let topY  = r.minY + r.height * 0.12
        let beamX = r.minX + r.width * 0.72
        let start = CGPoint(x: beamX, y: topY + r.height * 0.23)
        let end   = CGPoint(x: beamX, y: topY + r.height * 0.42)
        p.move(to: start)
        p.addLine(to: end)
        return p
    }
}

private struct ArmsShape: Shape {
    func path(in r: CGRect) -> Path {
        var p = Path()
        let topY  = r.minY + r.height * 0.12
        let beamX = r.minX + r.width * 0.72
        let y = topY + r.height * 0.30
        p.move(to: CGPoint(x: beamX - 55, y: y))
        p.addLine(to: CGPoint(x: beamX + 55, y: y))
        return p
    }
}

private struct LeftLegShape: Shape {
    func path(in r: CGRect) -> Path {
        var p = Path()
        let topY  = r.minY + r.height * 0.12
        let beamX = r.minX + r.width * 0.72
        let start = CGPoint(x: beamX, y: topY + r.height * 0.42)
        let end   = CGPoint(x: beamX - 45, y: topY + r.height * 0.56)
        p.move(to: start)
        p.addLine(to: end)
        return p
    }
}

private struct RightLegShape: Shape {
    func path(in r: CGRect) -> Path {
        var p = Path()
        let topY  = r.minY + r.height * 0.12
        let beamX = r.minX + r.width * 0.72
        let start = CGPoint(x: beamX, y: topY + r.height * 0.42)
        let end   = CGPoint(x: beamX + 45, y: topY + r.height * 0.56)
        p.move(to: start)
        p.addLine(to: end)
        return p
    }
}
