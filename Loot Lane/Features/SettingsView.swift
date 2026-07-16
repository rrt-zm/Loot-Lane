import SwiftUI

struct SettingsView: View {
    @Environment(GameStore.self) private var store
    let onClose: () -> Void
    @State private var showResetConfirm = false
    @State private var showingPrivacy = false

    var body: some View {
        ScreenScaffold(title: "Settings", glyph: "gearshape.fill", onClose: onClose) {
            ScrollView {
                VStack(spacing: 18) {
                    audioSection
                    gameplaySection
                    appearanceSection
                    dataSection
                    aboutSection
                }
                .padding(.horizontal, Metrics.pagePadding)
                .padding(.vertical, 16)
            }
            .scrollIndicators(.hidden)
        }
        .alert("Reset all progress?", isPresented: $showResetConfirm) {
            Button("Reset Everything", role: .destructive) {
                store.resetProgress()
                onClose()
            }
            Button("Cancel", role: .cancel) {}
        } message: {
            Text("This permanently erases souls, unlocks, codex, quests, achievements and stats. This cannot be undone.")
        }
        .sheet(isPresented: $showingPrivacy) {
            PrivacyPolicyView()
        }
    }

    private var audioSection: some View {
        settingsCard("Audio & Haptics", glyph: "speaker.wave.2.fill") {
            toggleRow("Sound Effects", "speaker.wave.2.fill", store.profile.settings.soundEnabled) { value in
                store.updateSettings { $0.soundEnabled = value }
            }
            toggleRow("Music", "music.note", store.profile.settings.musicEnabled) { value in
                store.updateSettings { $0.musicEnabled = value }
            }
            toggleRow("Haptics", "iphone.radiowaves.left.and.right", store.profile.settings.hapticsEnabled) { value in
                store.updateSettings { $0.hapticsEnabled = value }
            }
        }
    }

    private var gameplaySection: some View {
        settingsCard("Gameplay", glyph: "gamecontroller.fill") {
            VStack(alignment: .leading, spacing: 8) {
                HStack {
                    Image(systemName: "hand.draw.fill").foregroundStyle(Theme.palette.torch).frame(width: 24)
                    Text("Swipe Sensitivity").font(.body(15)).foregroundStyle(Theme.palette.parchment)
                    Spacer()
                    Text(sensitivityLabel).font(.heading(13)).foregroundStyle(Theme.palette.mist)
                }
                Slider(value: Binding(
                    get: { store.profile.settings.gestureSensitivity },
                    set: { value in store.updateSettings { $0.gestureSensitivity = value } }
                ), in: 0...1)
                .tint(Theme.palette.torch)
            }
            .padding(.vertical, 4)
            Divider().overlay(Theme.palette.panelEdge)
            toggleRow("Left-Handed Layout", "hand.point.left.fill", store.profile.settings.leftHanded) { value in
                store.updateSettings { $0.leftHanded = value }
            }
        }
    }

    private var sensitivityLabel: String {
        let value = store.profile.settings.gestureSensitivity
        if value < 0.33 { return "Low" }
        if value < 0.66 { return "Medium" }
        return "High"
    }

    private var appearanceSection: some View {
        settingsCard("Appearance", glyph: "paintbrush.fill") {
            toggleRow("Lighter Dungeon Theme", "sun.max.fill", store.profile.settings.lighterTheme) { value in
                store.updateSettings { $0.lighterTheme = value }
            }
            toggleRow("High Quality Effects", "sparkles", store.profile.settings.highQuality) { value in
                store.updateSettings { $0.highQuality = value }
            }
            toggleRow("Reduce Motion", "figure.walk.motion", store.profile.settings.reducedMotion) { value in
                store.updateSettings { $0.reducedMotion = value }
            }
        }
    }

    private var dataSection: some View {
        settingsCard("Data", glyph: "externaldrive.fill") {
            Button {
                store.feedback.tap()
                showingPrivacy = true
            } label: {
                actionRow("Privacy Policy", "hand.raised.fill", Theme.palette.torch)
            }
            .buttonStyle(.plain)
            Divider().overlay(Theme.palette.panelEdge)
            Button {
                store.feedback.tap()
                store.replayTutorial()
            } label: {
                actionRow("Replay Tutorial", "book.fill", Theme.palette.torch)
            }
            .buttonStyle(.plain)
            Divider().overlay(Theme.palette.panelEdge)
            Button {
                store.feedback.warning()
                showResetConfirm = true
            } label: {
                actionRow("Reset All Progress", "trash.fill", Theme.palette.ember)
            }
            .buttonStyle(.plain)
        }
    }

    private var aboutSection: some View {
        settingsCard("About", glyph: "info.circle.fill") {
            aboutRow("Loot Lane", "A pocket roguelike dungeon crawl.")
            Divider().overlay(Theme.palette.panelEdge)
            aboutRow("Version", "1.0")
            Divider().overlay(Theme.palette.panelEdge)
            aboutRow("Play", "Fully offline. No ads. No tracking.")
        }
    }

    private func settingsCard<Content: View>(_ title: String, glyph: String, @ViewBuilder content: () -> Content) -> some View {
        VStack(alignment: .leading, spacing: 10) {
            SectionHeader(title, glyph: glyph)
            VStack(spacing: 8) { content() }
                .padding(14)
                .background(RoundedRectangle(cornerRadius: 16, style: .continuous).fill(Theme.palette.panel)
                    .overlay(RoundedRectangle(cornerRadius: 16, style: .continuous).stroke(Theme.palette.panelEdge, lineWidth: 1)))
        }
    }

    private func toggleRow(_ label: String, _ glyph: String, _ value: Bool, onChange: @escaping (Bool) -> Void) -> some View {
        HStack {
            Image(systemName: glyph).foregroundStyle(Theme.palette.torch).frame(width: 24)
            Text(label).font(.body(15)).foregroundStyle(Theme.palette.parchment)
            Spacer()
            Toggle("", isOn: Binding(get: { value }, set: { onChange($0) }))
                .labelsHidden()
                .tint(Theme.palette.torch)
        }
    }

    private func actionRow(_ label: String, _ glyph: String, _ tint: Color) -> some View {
        HStack {
            Image(systemName: glyph).foregroundStyle(tint).frame(width: 24)
            Text(label).font(.body(15)).foregroundStyle(Theme.palette.parchment)
            Spacer()
            Image(systemName: "chevron.right").font(.system(size: 12)).foregroundStyle(Theme.palette.mist)
        }
    }

    private func aboutRow(_ label: String, _ value: String) -> some View {
        HStack {
            Text(label).font(.body(14)).foregroundStyle(Theme.palette.mist)
            Spacer()
            Text(value).font(.heading(13)).foregroundStyle(Theme.palette.parchment).multilineTextAlignment(.trailing)
        }
    }
}
