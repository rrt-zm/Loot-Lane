import SwiftUI

private struct OnboardingPage: Identifiable {
    let id: Int
    let glyph: String
    let title: String
    let body: String
    let accent: Color
}

struct OnboardingView: View {
    @Environment(GameStore.self) private var store
    @State private var index = 0

    private let pages: [OnboardingPage] = [
        OnboardingPage(id: 0, glyph: "arrow.up", title: "One Lane, One Thumb",
                       body: "Loot Lane is a pocket roguelike. The dungeon is a vertical ribbon of rooms. Swipe up to advance into the next room and fight what waits inside.",
                       accent: Color(hex: "F2B33D")),
        OnboardingPage(id: 1, glyph: "figure.fencing", title: "Combat is Automatic",
                       body: "You don't tap to attack. Fights resolve from your gear, relics and skills. Your real game is preparation and routing, not reflexes.",
                       accent: Color(hex: "E0563B")),
        OnboardingPage(id: 2, glyph: "arrow.triangle.branch", title: "Choose Your Path",
                       body: "At a fork, swipe left for the safe path with guaranteed treasure, or right for the perilous path: tougher foes, richer rewards.",
                       accent: Color(hex: "6BA8E0")),
        OnboardingPage(id: 3, glyph: "arrow.uturn.down", title: "Retreat and Rest",
                       body: "Swipe down to bind your wounds, spending a rest charge to heal. Rest rooms heal you for free. Know when to push and when to recover.",
                       accent: Color(hex: "6FC8B0")),
        OnboardingPage(id: 4, glyph: "circle.hexagongrid.fill", title: "Build Your Power",
                       body: "Collect weapons, potions and relics. Combine them into builds — fire mage, armored tank, poison rogue — and watch synergies snowball.",
                       accent: Color(hex: "9B6DE0")),
        OnboardingPage(id: 5, glyph: "flame.circle.fill", title: "Death Feeds the Hub",
                       body: "Runs are short and usually fatal. Every fallen hero yields souls — spend them in the hub on permanent upgrades, classes and deeper floors. Then dive again.",
                       accent: Color(hex: "F2B33D"))
    ]

    var body: some View {
        VStack(spacing: 0) {
            HStack {
                Text("LOOT LANE")
                    .font(.display(22))
                    .foregroundStyle(Theme.palette.parchment)
                    .tracking(3)
                Spacer()
                Button("Skip") { store.completeOnboarding() }
                    .font(.heading(15))
                    .foregroundStyle(Theme.palette.mist)
            }
            .padding(.horizontal, Metrics.pagePadding)
            .padding(.top, 16)

            TabView(selection: $index) {
                ForEach(pages) { page in
                    OnboardingPageView(page: page)
                        .tag(page.id)
                }
            }
            .tabViewStyle(.page(indexDisplayMode: .never))
            .animation(.easeInOut, value: index)

            HStack(spacing: 8) {
                ForEach(pages) { page in
                    Capsule()
                        .fill(page.id == index ? Theme.palette.torch : Theme.palette.panelEdge)
                        .frame(width: page.id == index ? 26 : 8, height: 8)
                        .animation(.spring(response: 0.3, dampingFraction: 0.7), value: index)
                }
            }
            .padding(.vertical, 18)

            Button(index == pages.count - 1 ? "Enter the Dungeon" : "Continue") {
                store.feedback.tap()
                if index == pages.count - 1 {
                    store.completeOnboarding()
                } else {
                    withAnimation { index += 1 }
                }
            }
            .buttonStyle(RuneButtonStyle(fill: Theme.palette.torch, textColor: Theme.palette.ink))
            .padding(.horizontal, Metrics.pagePadding)
            .padding(.bottom, 28)
        }
    }
}

private struct OnboardingPageView: View {
    let page: OnboardingPage
    @State private var float = false

    var body: some View {
        VStack(spacing: 28) {
            Spacer()
            ZStack {
                Circle()
                    .fill(RadialGradient(colors: [page.accent.opacity(0.4), .clear], center: .center, startRadius: 5, endRadius: 130))
                    .frame(width: 240, height: 240)
                Circle()
                    .stroke(page.accent.opacity(0.5), lineWidth: 1.5)
                    .frame(width: 168, height: 168)
                Circle()
                    .stroke(page.accent.opacity(0.25), lineWidth: 1)
                    .frame(width: 200, height: 200)
                Image(systemName: page.glyph)
                    .font(.system(size: 76, weight: .bold))
                    .foregroundStyle(page.accent)
                    .offset(y: float ? -8 : 8)
            }
            .animation(.easeInOut(duration: 2).repeatForever(autoreverses: true), value: float)

            VStack(spacing: 14) {
                Text(page.title)
                    .font(.display(28))
                    .foregroundStyle(Theme.palette.parchment)
                    .multilineTextAlignment(.center)
                Text(page.body)
                    .font(.body(16))
                    .foregroundStyle(Theme.palette.mist)
                    .multilineTextAlignment(.center)
                    .lineSpacing(4)
                    .padding(.horizontal, 28)
            }
            Spacer()
        }
        .onAppear { float = true }
    }
}
