import SwiftUI

struct RootView: View {
    @Environment(GameStore.self) private var store
    @Environment(\.scenePhase) private var scenePhase

    var body: some View {
        ZStack {
            DungeonBackdrop(palette: Theme.palette, animated: store.animationsEnabled)

            Group {
                switch store.screen {
                case .onboarding:
                    OnboardingView()
                case .hub:
                    HubView()
                case .loadout:
                    LoadoutView()
                case .run:
                    RunView()
                case .summary:
                    RunSummaryView()
                }
            }
            .transition(.opacity.combined(with: .scale(scale: 0.98)))

            ToastHost()
            AchievementHost()
        }
        .animation(.easeInOut(duration: 0.35), value: store.screen)
        .onChange(of: scenePhase) { _, phase in
            if phase == .background || phase == .inactive {
                store.persist()
            }
        }
    }
}

struct ToastHost: View {
    @Environment(GameStore.self) private var store

    var body: some View {
        VStack(spacing: 8) {
            ForEach(store.toasts) { toast in
                ToastView(text: toast.text, glyph: toast.glyph, tint: Theme.toneColor(toast.tone))
                    .transition(.move(edge: .top).combined(with: .opacity))
            }
            Spacer()
        }
        .padding(.top, 64)
        .animation(.spring(response: 0.4, dampingFraction: 0.8), value: store.toasts)
        .allowsHitTesting(false)
    }
}

struct AchievementHost: View {
    @Environment(GameStore.self) private var store

    var body: some View {
        VStack {
            Spacer()
            if let popup = store.achievementQueue.first {
                AchievementBanner(popup: popup)
                    .id(popup.id)
                    .transition(.move(edge: .bottom).combined(with: .opacity))
                    .onAppear {
                        Task {
                            try? await Task.sleep(nanoseconds: 2_600_000_000)
                            store.dismissAchievement(popup.id)
                        }
                    }
            }
        }
        .padding(.bottom, 40)
        .animation(.spring(response: 0.5, dampingFraction: 0.75), value: store.achievementQueue)
    }
}

struct AchievementBanner: View {
    var popup: AchievementPopup
    @State private var shine = false

    var body: some View {
        HStack(spacing: 14) {
            GlyphMedallion(glyph: popup.glyph, tint: Theme.palette.torch, size: 48)
            VStack(alignment: .leading, spacing: 3) {
                Text("ACHIEVEMENT UNLOCKED")
                    .font(.system(size: 10, weight: .heavy, design: .rounded))
                    .tracking(1.5)
                    .foregroundStyle(Theme.palette.torch)
                Text(popup.name)
                    .font(.heading(17))
                    .foregroundStyle(Theme.palette.parchment)
                Text(popup.detail)
                    .font(.body(12))
                    .foregroundStyle(Theme.palette.mist)
                    .lineLimit(2)
            }
            Spacer(minLength: 0)
        }
        .padding(16)
        .frame(maxWidth: .infinity)
        .background(
            RoundedRectangle(cornerRadius: 18, style: .continuous)
                .fill(Theme.palette.panel)
                .overlay(RoundedRectangle(cornerRadius: 18, style: .continuous).stroke(Theme.palette.torch.opacity(0.7), lineWidth: 1.4))
                .shadow(color: .black.opacity(0.5), radius: 14, y: 6)
        )
        .shimmer(active: shine)
        .padding(.horizontal, 20)
        .onAppear { shine = true }
    }
}
