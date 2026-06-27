import SwiftUI

struct InkPanel<Content: View>: View {
    var tint: Color
    var corner: CGFloat
    var content: () -> Content

    init(tint: Color = Theme.palette.panel, corner: CGFloat = Metrics.panelCorner, @ViewBuilder content: @escaping () -> Content) {
        self.tint = tint
        self.corner = corner
        self.content = content
    }

    var body: some View {
        content()
            .background(
                RoundedRectangle(cornerRadius: corner, style: .continuous)
                    .fill(
                        LinearGradient(
                            colors: [tint, tint.opacity(0.7)],
                            startPoint: .top,
                            endPoint: .bottom
                        )
                    )
                    .overlay(
                        RoundedRectangle(cornerRadius: corner, style: .continuous)
                            .stroke(Theme.palette.panelEdge, lineWidth: 1.2)
                    )
                    .shadow(color: .black.opacity(0.45), radius: 12, x: 0, y: 8)
            )
    }
}

struct OrnateCard<Content: View>: View {
    var accent: Color
    var content: () -> Content

    init(accent: Color, @ViewBuilder content: @escaping () -> Content) {
        self.accent = accent
        self.content = content
    }

    var body: some View {
        content()
            .background(
                ZStack {
                    RoundedRectangle(cornerRadius: Metrics.cardCorner, style: .continuous)
                        .fill(
                            LinearGradient(
                                colors: [Theme.palette.panel, Theme.palette.dusk],
                                startPoint: .topLeading,
                                endPoint: .bottomTrailing
                            )
                        )
                    RoundedRectangle(cornerRadius: Metrics.cardCorner, style: .continuous)
                        .stroke(
                            LinearGradient(
                                colors: [accent.opacity(0.9), accent.opacity(0.25)],
                                startPoint: .top,
                                endPoint: .bottom
                            ),
                            lineWidth: 1.6
                        )
                    RoundedRectangle(cornerRadius: Metrics.cardCorner - 5, style: .continuous)
                        .stroke(Theme.palette.panelEdge.opacity(0.5), lineWidth: 0.8)
                        .padding(5)
                }
            )
            .shadow(color: accent.opacity(0.18), radius: 16, x: 0, y: 6)
    }
}

struct RuneButtonStyle: ButtonStyle {
    var fill: Color
    var textColor: Color
    var prominent: Bool

    init(fill: Color, textColor: Color = .white, prominent: Bool = true) {
        self.fill = fill
        self.textColor = textColor
        self.prominent = prominent
    }

    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .font(.heading(17))
            .foregroundStyle(textColor)
            .padding(.vertical, 14)
            .frame(maxWidth: .infinity)
            .background(
                RoundedRectangle(cornerRadius: 16, style: .continuous)
                    .fill(
                        LinearGradient(
                            colors: prominent ? [fill, fill.opacity(0.72)] : [Theme.palette.panel, Theme.palette.dusk],
                            startPoint: .top,
                            endPoint: .bottom
                        )
                    )
                    .overlay(
                        RoundedRectangle(cornerRadius: 16, style: .continuous)
                            .stroke(fill.opacity(prominent ? 0.9 : 0.5), lineWidth: 1.4)
                    )
            )
            .overlay(
                RoundedRectangle(cornerRadius: 16, style: .continuous)
                    .fill(Color.white.opacity(configuration.isPressed ? 0.08 : 0))
            )
            .scaleEffect(configuration.isPressed ? 0.96 : 1)
            .shadow(color: prominent ? fill.opacity(0.4) : .clear, radius: configuration.isPressed ? 4 : 12, x: 0, y: 6)
            .animation(.spring(response: 0.3, dampingFraction: 0.6), value: configuration.isPressed)
    }
}

struct IconChip: View {
    var glyph: String
    var text: String
    var tint: Color

    var body: some View {
        HStack(spacing: 6) {
            Image(systemName: glyph)
                .font(.system(size: 12, weight: .bold))
            Text(text)
                .font(.numeric(15))
        }
        .foregroundStyle(tint)
        .padding(.horizontal, 11)
        .padding(.vertical, 7)
        .background(
            Capsule(style: .continuous)
                .fill(Theme.palette.ink.opacity(0.55))
                .overlay(Capsule().stroke(tint.opacity(0.4), lineWidth: 1))
        )
    }
}

struct StatBar: View {
    var value: Int
    var maxValue: Int
    var tint: Color
    var trackTint: Color
    var glyph: String

    var fraction: CGFloat {
        guard maxValue > 0 else { return 0 }
        return CGFloat(max(0, min(value, maxValue))) / CGFloat(maxValue)
    }

    var body: some View {
        GeometryReader { geo in
            ZStack(alignment: .leading) {
                Capsule().fill(trackTint)
                Capsule()
                    .fill(LinearGradient(colors: [tint, tint.opacity(0.6)], startPoint: .leading, endPoint: .trailing))
                    .frame(width: max(0, geo.size.width * fraction))
                    .animation(.spring(response: 0.4, dampingFraction: 0.8), value: fraction)
                HStack(spacing: 5) {
                    Image(systemName: glyph).font(.system(size: 11, weight: .bold))
                    Text("\(value)/\(maxValue)").font(.numeric(13))
                }
                .foregroundStyle(.white)
                .shadow(color: .black.opacity(0.7), radius: 2)
                .padding(.leading, 10)
            }
        }
        .frame(height: 22)
    }
}

struct SectionHeader: View {
    var title: String
    var glyph: String
    var accent: Color

    init(_ title: String, glyph: String, accent: Color = Theme.palette.torch) {
        self.title = title
        self.glyph = glyph
        self.accent = accent
    }

    var body: some View {
        HStack(spacing: 10) {
            Image(systemName: glyph)
                .font(.system(size: 15, weight: .bold))
                .foregroundStyle(accent)
            Text(title.uppercased())
                .font(.heading(15))
                .tracking(2)
                .foregroundStyle(Theme.palette.parchment)
            Rectangle()
                .fill(LinearGradient(colors: [accent.opacity(0.5), .clear], startPoint: .leading, endPoint: .trailing))
                .frame(height: 1)
        }
    }
}

struct RarityBadge: View {
    var rarity: Rarity
    var body: some View {
        Text(rarity.title.uppercased())
            .font(.system(size: 9, weight: .heavy, design: .rounded))
            .tracking(1.2)
            .foregroundStyle(Theme.rarityColor(rarity))
            .padding(.horizontal, 7)
            .padding(.vertical, 3)
            .background(
                Capsule().fill(Theme.rarityColor(rarity).opacity(0.16))
                    .overlay(Capsule().stroke(Theme.rarityColor(rarity).opacity(0.5), lineWidth: 0.8))
            )
    }
}

struct GlyphMedallion: View {
    var glyph: String
    var tint: Color
    var size: CGFloat

    var body: some View {
        ZStack {
            Circle()
                .fill(RadialGradient(colors: [tint.opacity(0.35), Theme.palette.ink], center: .center, startRadius: 1, endRadius: size * 0.7))
            Circle().stroke(tint.opacity(0.7), lineWidth: 1.4)
            Image(systemName: glyph)
                .font(.system(size: size * 0.42, weight: .bold))
                .foregroundStyle(tint)
        }
        .frame(width: size, height: size)
    }
}

struct ToastView: View {
    var text: String
    var glyph: String
    var tint: Color

    var body: some View {
        HStack(spacing: 10) {
            Image(systemName: glyph).font(.system(size: 16, weight: .bold)).foregroundStyle(tint)
            Text(text).font(.heading(15)).foregroundStyle(Theme.palette.parchment)
        }
        .padding(.horizontal, 18)
        .padding(.vertical, 12)
        .background(
            Capsule().fill(Theme.palette.panel)
                .overlay(Capsule().stroke(tint.opacity(0.6), lineWidth: 1.2))
                .shadow(color: .black.opacity(0.5), radius: 10, y: 4)
        )
    }
}

struct EmptyStateView: View {
    var glyph: String
    var title: String
    var message: String

    var body: some View {
        VStack(spacing: 14) {
            ZStack {
                Circle().stroke(Theme.palette.panelEdge, lineWidth: 1.5).frame(width: 92, height: 92)
                Image(systemName: glyph)
                    .font(.system(size: 38, weight: .light))
                    .foregroundStyle(Theme.palette.mist)
            }
            Text(title).font(.heading(19)).foregroundStyle(Theme.palette.parchment)
            Text(message)
                .font(.body(14))
                .foregroundStyle(Theme.palette.mist)
                .multilineTextAlignment(.center)
                .padding(.horizontal, 30)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
    }
}

struct LoaderView: View {
    var label: String
    @State private var spin = false
    @State private var pulse = false

    var body: some View {
        VStack(spacing: 18) {
            ZStack {
                ForEach(0..<8) { i in
                    Circle()
                        .fill(Theme.palette.torch.opacity(0.85))
                        .frame(width: 8, height: 8)
                        .offset(y: -26)
                        .rotationEffect(.degrees(Double(i) / 8 * 360))
                        .opacity(pulse ? 0.3 : 1)
                        .animation(.easeInOut(duration: 0.9).repeatForever().delay(Double(i) * 0.1), value: pulse)
                }
                Image(systemName: "flame.fill")
                    .font(.system(size: 22))
                    .foregroundStyle(Theme.palette.ember)
            }
            .rotationEffect(.degrees(spin ? 360 : 0))
            .animation(.linear(duration: 6).repeatForever(autoreverses: false), value: spin)
            Text(label).font(.heading(15)).foregroundStyle(Theme.palette.parchment)
        }
        .onAppear { spin = true; pulse = true }
    }
}

struct PressableScale: ViewModifier {
    @State private var pressed = false
    var scale: CGFloat = 0.95
    func body(content: Content) -> some View {
        content
            .scaleEffect(pressed ? scale : 1)
            .animation(.spring(response: 0.25, dampingFraction: 0.6), value: pressed)
            .onLongPressGesture(minimumDuration: 0, pressing: { pressed = $0 }, perform: {})
    }
}

extension View {
    func pressableScale(_ scale: CGFloat = 0.95) -> some View { modifier(PressableScale(scale: scale)) }
}
