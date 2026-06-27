import SwiftUI

struct DungeonBackdrop: View {
    var palette: DungeonPalette
    var animated: Bool
    @State private var drift = false

    var body: some View {
        ZStack {
            LinearGradient(
                colors: [palette.abyss, palette.dusk, palette.ink],
                startPoint: .top,
                endPoint: .bottom
            )
            RadialGradient(
                colors: [palette.torch.opacity(0.16), .clear],
                center: .topLeading,
                startRadius: 10,
                endRadius: 420
            )
            RadialGradient(
                colors: [palette.arcane.opacity(0.12), .clear],
                center: .bottomTrailing,
                startRadius: 10,
                endRadius: 380
            )
            EmberField(palette: palette, animated: animated)
                .opacity(0.7)
        }
        .ignoresSafeArea()
    }
}

struct EmberFieldParticle: Identifiable {
    let id: Int
    let x: CGFloat
    let size: CGFloat
    let speed: Double
    let delay: Double
    let drift: CGFloat
}

struct EmberField: View {
    var palette: DungeonPalette
    var animated: Bool

    private let particles: [EmberFieldParticle] = (0..<26).map { i in
        let seed = Double(i)
        return EmberFieldParticle(
            id: i,
            x: CGFloat((seed * 53.13).truncatingRemainder(dividingBy: 1.0)),
            size: CGFloat(2 + (seed * 1.7).truncatingRemainder(dividingBy: 3.0)),
            speed: 6 + (seed * 1.3).truncatingRemainder(dividingBy: 7.0),
            delay: (seed * 0.7).truncatingRemainder(dividingBy: 5.0),
            drift: CGFloat(-14 + (seed * 2.1).truncatingRemainder(dividingBy: 28.0))
        )
    }

    @State private var rise = false

    var body: some View {
        GeometryReader { geo in
            ZStack {
                ForEach(particles) { p in
                    Circle()
                        .fill(palette.torch.opacity(0.5))
                        .frame(width: p.size, height: p.size)
                        .blur(radius: 0.5)
                        .position(
                            x: p.x * geo.size.width + (rise ? p.drift : 0),
                            y: rise ? -20 : geo.size.height + 20
                        )
                        .opacity(rise ? 0 : 0.9)
                        .animation(
                            animated ? .linear(duration: p.speed).repeatForever(autoreverses: false).delay(p.delay) : nil,
                            value: rise
                        )
                }
            }
            .onAppear { if animated { rise = true } }
        }
    }
}

struct BurstParticle: Identifiable {
    let id: Int
    let angle: Double
    let distance: CGFloat
    let size: CGFloat
}

struct BurstEffect: View {
    var color: Color
    var trigger: Int
    @State private var fired = false

    private let shards: [BurstParticle] = (0..<12).map { i in
        BurstParticle(
            id: i,
            angle: Double(i) / 12 * 360,
            distance: 30 + CGFloat((Double(i) * 7.3).truncatingRemainder(dividingBy: 24)),
            size: 4 + CGFloat((Double(i) * 1.7).truncatingRemainder(dividingBy: 4))
        )
    }

    var body: some View {
        ZStack {
            ForEach(shards) { s in
                Circle()
                    .fill(color)
                    .frame(width: s.size, height: s.size)
                    .offset(
                        x: fired ? cos(s.angle * .pi / 180) * s.distance : 0,
                        y: fired ? sin(s.angle * .pi / 180) * s.distance : 0
                    )
                    .opacity(fired ? 0 : 1)
            }
        }
        .onChange(of: trigger) { _, _ in
            fired = false
            withAnimation(.easeOut(duration: 0.55)) { fired = true }
        }
    }
}

struct ShimmerModifier: ViewModifier {
    @State private var phase: CGFloat = -1
    var active: Bool
    func body(content: Content) -> some View {
        content.overlay(
            GeometryReader { geo in
                LinearGradient(
                    colors: [.clear, .white.opacity(0.35), .clear],
                    startPoint: .leading,
                    endPoint: .trailing
                )
                .frame(width: geo.size.width * 0.5)
                .offset(x: phase * geo.size.width * 1.5)
                .blendMode(.plusLighter)
            }
            .mask(content)
            .allowsHitTesting(false)
        )
        .onAppear {
            guard active else { return }
            withAnimation(.linear(duration: 1.8).repeatForever(autoreverses: false)) { phase = 1 }
        }
    }
}

extension View {
    func shimmer(active: Bool = true) -> some View { modifier(ShimmerModifier(active: active)) }
}

struct FloatingHint: View {
    var glyph: String
    var label: String
    var tint: Color
    @State private var bob = false

    var body: some View {
        VStack(spacing: 4) {
            Image(systemName: glyph)
                .font(.system(size: 20, weight: .bold))
            Text(label).font(.system(size: 10, weight: .bold, design: .rounded))
        }
        .foregroundStyle(tint)
        .offset(y: bob ? -4 : 4)
        .opacity(0.85)
        .animation(.easeInOut(duration: 1.1).repeatForever(autoreverses: true), value: bob)
        .onAppear { bob = true }
    }
}
