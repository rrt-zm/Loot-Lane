import SwiftUI

struct RunView: View {
    @Environment(GameStore.self) private var store
    @State private var dragOffset: CGSize = .zero
    @State private var showAbandon = false

    private var swipeThreshold: CGFloat {
        70 - CGFloat(store.profile.settings.gestureSensitivity) * 38
    }

    var body: some View {
        ZStack {
            if let run = store.run {
                let palette = FloorContent.palette(for: GameContent.floor(run.floorIndex).paletteId)
                DungeonBackdrop(palette: palette, animated: store.animationsEnabled)

                VStack(spacing: 10) {
                    RunTopBar(run: run, onAbandon: { showAbandon = true })
                    LaneView(run: run, dragOffset: dragOffset, available: store.availableGestures())
                        .frame(maxHeight: .infinity)
                    RunHUD(run: run)
                }
                .padding(.horizontal, 14)
                .padding(.top, 10)
                .padding(.bottom, 12)
                .contentShape(Rectangle())
                .gesture(laneDrag)

                phaseOverlay(run: run)
            } else {
                LoaderView(label: "Entering the lane...")
            }
        }
        .alert("Abandon this run?", isPresented: $showAbandon) {
            Button("Abandon", role: .destructive) { store.abandonRun() }
            Button("Keep Going", role: .cancel) {}
        } message: {
            Text("You will still earn souls for how far you reached.")
        }
    }

    private var laneDrag: some Gesture {
        DragGesture(minimumDistance: 12)
            .onChanged { value in
                guard store.phase == .exploring else { return }
                dragOffset = limited(value.translation)
            }
            .onEnded { value in
                defer { withAnimation(.spring(response: 0.35, dampingFraction: 0.7)) { dragOffset = .zero } }
                guard store.phase == .exploring else { return }
                let t = value.translation
                if abs(t.width) > abs(t.height) {
                    if t.width <= -swipeThreshold { store.handleSwipe(.left) }
                    else if t.width >= swipeThreshold { store.handleSwipe(.right) }
                } else {
                    if t.height <= -swipeThreshold { store.handleSwipe(.up) }
                    else if t.height >= swipeThreshold { store.handleSwipe(.down) }
                }
            }
    }

    private func limited(_ translation: CGSize) -> CGSize {
        CGSize(width: max(-40, min(40, translation.width)), height: max(-60, min(60, translation.height)))
    }

    @ViewBuilder
    private func phaseOverlay(run: RunState) -> some View {
        switch store.phase {
        case .combat(let report):
            CombatOverlay(report: report)
                .transition(.opacity)
        case .reward(let options):
            RewardDraftView(title: "Choose Your Spoils", options: options, allowSkip: true)
                .transition(.move(edge: .bottom).combined(with: .opacity))
        case .skillDraft(let skills):
            SkillDraftView(skills: skills)
                .transition(.move(edge: .bottom).combined(with: .opacity))
        case .shop(let offers):
            ShopView(offers: offers)
                .transition(.move(edge: .bottom).combined(with: .opacity))
        case .shrine(let room):
            ShrineView(room: room)
                .transition(.move(edge: .bottom).combined(with: .opacity))
        case .exploring, .descend, .ended:
            EmptyView()
        }
    }
}

struct RunTopBar: View {
    let run: RunState
    let onAbandon: () -> Void

    var body: some View {
        let floor = GameContent.floor(run.floorIndex)
        HStack(spacing: 12) {
            Button(action: onAbandon) {
                Image(systemName: "flag.slash.fill")
                    .font(.system(size: 15, weight: .bold))
                    .foregroundStyle(Theme.palette.mist)
                    .frame(width: 38, height: 38)
                    .background(Circle().fill(Theme.palette.panel))
            }
            VStack(alignment: .leading, spacing: 1) {
                Text(floor.name).font(.heading(16)).foregroundStyle(Theme.palette.parchment)
                Text("Floor \(run.floorIndex) of \(run.maxFloor) · Depth \(run.depth)")
                    .font(.system(size: 11, weight: .semibold, design: .rounded))
                    .foregroundStyle(Theme.palette.mist)
            }
            Spacer()
            IconChip(glyph: "dollarsign.circle.fill", text: "\(run.gold)", tint: Theme.palette.torch)
            if run.isDaily {
                Image(systemName: "calendar").foregroundStyle(Theme.palette.arcane)
            }
        }
    }
}
