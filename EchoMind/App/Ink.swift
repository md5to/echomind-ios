import SwiftUI

/// EchoMind look: a warm night studio. Midnight ink, amber tape light, cream paper cards, serif titles.
enum Ink {
    static let night = Color(red: 0.07, green: 0.08, blue: 0.14)
    static let dusk = Color(red: 0.12, green: 0.13, blue: 0.22)
    static let amber = Color(red: 0.96, green: 0.63, blue: 0.25)
    static let ember = Color(red: 0.89, green: 0.36, blue: 0.24)
    static let paper = Color(red: 0.98, green: 0.95, blue: 0.89)
    static let pencil = Color(red: 0.33, green: 0.30, blue: 0.27)
    static let mist = Color.white.opacity(0.62)
    static let seal = Color(red: 0.62, green: 0.16, blue: 0.20)

    static func serif(_ size: CGFloat, _ weight: Font.Weight = .semibold) -> Font {
        .system(size: size, weight: weight, design: .serif)
    }
}

/// Deep gradient with soft tape-light glows behind every screen.
struct StudioBackdrop: View {
    var body: some View {
        ZStack {
            LinearGradient(colors: [Ink.night, Ink.dusk], startPoint: .top, endPoint: .bottom)
            Circle().fill(Ink.amber.opacity(0.18)).frame(width: 340).blur(radius: 90).offset(x: 140, y: -300)
            Circle().fill(Ink.ember.opacity(0.14)).frame(width: 300).blur(radius: 100).offset(x: -150, y: 320)
        }
        .ignoresSafeArea()
    }
}

/// Cream paper card used for questions and stories.
struct PaperCard<Content: View>: View {
    var content: Content
    init(@ViewBuilder _ c: () -> Content) { content = c() }
    var body: some View {
        content
            .padding(18)
            .frame(maxWidth: .infinity, alignment: .leading)
            .background(Ink.paper, in: RoundedRectangle(cornerRadius: 22, style: .continuous))
            .shadow(color: .black.opacity(0.35), radius: 14, y: 8)
    }
}

/// Glass panel on the dark studio.
struct GlassPanel<Content: View>: View {
    var content: Content
    init(@ViewBuilder _ c: () -> Content) { content = c() }
    var body: some View {
        content
            .padding(16)
            .frame(maxWidth: .infinity, alignment: .leading)
            .background(Color.white.opacity(0.07), in: RoundedRectangle(cornerRadius: 20, style: .continuous))
            .overlay(RoundedRectangle(cornerRadius: 20, style: .continuous).stroke(Color.white.opacity(0.10)))
    }
}

struct AmberButton: ButtonStyle {
    var filled = true
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .font(.system(size: 17, weight: .semibold, design: .rounded))
            .foregroundStyle(filled ? Ink.night : Ink.amber)
            .frame(maxWidth: .infinity, minHeight: 54)
            .background(filled ? Ink.amber : Color.clear, in: Capsule())
            .overlay(Capsule().stroke(Ink.amber, lineWidth: filled ? 0 : 1.5))
            .scaleEffect(configuration.isPressed ? 0.97 : 1)
            .animation(.easeOut(duration: 0.15), value: configuration.isPressed)
    }
}

/// Twin tape reels that spin while recording or playing.
struct Reels: View {
    var spinning: Bool
    @State private var angle: Double = 0
    var body: some View {
        HStack(spacing: 46) { reel; reel }
            .padding(.horizontal, 26).padding(.vertical, 18)
            .background(RoundedRectangle(cornerRadius: 18).fill(Ink.paper.opacity(0.95)))
            .overlay(alignment: .bottom) {
                Capsule().fill(Ink.pencil.opacity(0.35)).frame(width: 120, height: 6).padding(.bottom, 8)
            }
            .onAppear { if spinning { run() } }
            .onChange(of: spinning) { _, on in if on { run() } }
    }
    private func run() {
        withAnimation(.linear(duration: 2.2).repeatForever(autoreverses: false)) { angle = 360 }
    }
    private var reel: some View {
        ZStack {
            Circle().fill(Ink.night).frame(width: 64, height: 64)
            Circle().stroke(Ink.amber, lineWidth: 3).frame(width: 40, height: 40)
            ForEach(0..<3, id: \.self) { i in
                Capsule().fill(Ink.amber).frame(width: 4, height: 16).offset(y: -12)
                    .rotationEffect(.degrees(Double(i) * 120))
            }
        }
        .rotationEffect(.degrees(spinning ? angle : 0))
    }
}

/// Live level bars.
struct LevelBars: View {
    var levels: [Double]
    var body: some View {
        HStack(alignment: .center, spacing: 3) {
            ForEach(Array(levels.enumerated()), id: \.offset) { _, v in
                Capsule().fill(Ink.amber.opacity(0.4 + v * 0.6))
                    .frame(width: 4, height: CGFloat(6 + v * 54))
            }
        }
        .frame(height: 64)
    }
}

/// Wax seal used on Time Capsules.
struct WaxSeal: View {
    var initial: String
    var size: CGFloat = 56
    var body: some View {
        ZStack {
            Circle().fill(Ink.seal).frame(width: size, height: size)
            Circle().stroke(Color.white.opacity(0.25), lineWidth: 2).frame(width: size * 0.78, height: size * 0.78)
            Text(initial).font(Ink.serif(size * 0.42, .bold)).foregroundStyle(Ink.paper)
        }
        .shadow(color: Ink.seal.opacity(0.5), radius: 6, y: 3)
    }
}

struct Chip: View {
    var text: String
    var symbol: String
    var body: some View {
        Label(text, systemImage: symbol)
            .font(.system(size: 13, weight: .semibold, design: .rounded))
            .foregroundStyle(Ink.amber)
            .padding(.horizontal, 10).padding(.vertical, 6)
            .background(Ink.amber.opacity(0.14), in: Capsule())
    }
}
