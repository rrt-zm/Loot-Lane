import SwiftUI

struct LaneView: View {
    let run: RunState
    let dragOffset: CGSize
    let available: Set<SwipeDirection>

    private var upcoming: [LaneNode] {
        let start = run.position + 1
        let end = min(run.dungeon.nodes.count, run.position + 4)
        guard start < end else { return [] }
        return Array(run.dungeon.nodes[start..<end]).reversed()
    }

    var body: some View {
        VStack(spacing: 12) {
            bossBeacon
            ForEach(upcoming) { node in
                UpcomingRoomChip(node: node)
                    .opacity(opacity(for: node))
                    .scaleEffect(scale(for: node))
            }
            Spacer(minLength: 4)
            focalArea
        }
    }

    private func opacity(for node: LaneNode) -> Double {
        let distance = Double(node.index - run.position)
        return max(0.28, 1.0 - distance * 0.22)
    }

    private func scale(for node: LaneNode) -> Double {
        let distance = Double(node.index - run.position)
        return max(0.82, 1.0 - distance * 0.05)
    }

    private var bossBeacon: some View {
        let remaining = max(0, run.dungeon.bossNodeIndex - run.position)
        return HStack(spacing: 10) {
            Image(systemName: "skull.fill").foregroundStyle(Theme.roomColor(.boss))
            Text(remaining == 0 ? "The Boss Awaits" : "\(remaining) room\(remaining == 1 ? "" : "s") to the boss")
                .font(.heading(13))
                .foregroundStyle(Theme.palette.mist)
            Rectangle().fill(Theme.palette.panelEdge).frame(height: 1)
        }
        .padding(.horizontal, 4)
    }

    @ViewBuilder
    private var focalArea: some View {
        if let node = run.currentNode {
            VStack(spacing: 8) {
                if available.contains(.up) {
                    SwipeArrow(glyph: "chevron.up", label: "Enter", tint: Theme.palette.torch)
                }
                if node.isFork && node.chosenSide == nil {
                    HStack(spacing: 12) {
                        ForkBranchCard(room: node.left ?? node.main, side: "Swipe Left", glyph: "chevron.left", tint: Theme.palette.mist)
                        ForkBranchCard(room: node.right ?? node.main, side: "Swipe Right", glyph: "chevron.right", tint: Theme.palette.ember)
                    }
                    .offset(x: dragOffset.width)
                } else {
                    FocalRoomCard(room: node.activeRoom)
                        .offset(x: dragOffset.width, y: dragOffset.height)
                }
                HeroBadge(run: run)
                if available.contains(.down) {
                    SwipeArrow(glyph: "chevron.down", label: "Retreat & Rest (\(run.restCharges))", tint: Theme.palette.mist)
                }
            }
        }
    }
}

struct SwipeArrow: View {
    let glyph: String
    let label: String
    let tint: Color
    @State private var bob = false

    var body: some View {
        HStack(spacing: 6) {
            Image(systemName: glyph).font(.system(size: 16, weight: .heavy))
            Text(label).font(.system(size: 12, weight: .bold, design: .rounded))
        }
        .foregroundStyle(tint)
        .opacity(bob ? 1 : 0.55)
        .animation(.easeInOut(duration: 0.9).repeatForever(autoreverses: true), value: bob)
        .onAppear { bob = true }
    }
}

struct FocalRoomCard: View {
    let room: RoomInstance
    @State private var pulse = false

    var body: some View {
        let accent = Theme.roomColor(room.kind)
        OrnateCard(accent: accent) {
            VStack(spacing: 12) {
                HStack {
                    RoomTypeBadge(kind: room.kind)
                    Spacer()
                    if room.goldReward > 0 {
                        IconChip(glyph: "dollarsign.circle.fill", text: "\(room.goldReward)", tint: Theme.palette.torch)
                    }
                }
                RoomCenterArt(room: room, accent: accent)
                RoomCaption(room: room)
            }
            .padding(18)
        }
        .frame(maxWidth: .infinity)
        .scaleEffect(pulse ? 1.0 : 0.985)
        .animation(.easeInOut(duration: 1.4).repeatForever(autoreverses: true), value: pulse)
        .onAppear { pulse = true }
    }
}

struct RoomCenterArt: View {
    let room: RoomInstance
    let accent: Color

    var body: some View {
        ZStack {
            Circle()
                .fill(RadialGradient(colors: [accent.opacity(0.35), .clear], center: .center, startRadius: 2, endRadius: 70))
                .frame(width: 130, height: 130)
            if let enemyId = room.enemyId, let enemy = GameContent.enemy(enemyId) {
                VStack(spacing: 6) {
                    Image(systemName: enemy.glyph)
                        .font(.system(size: 52, weight: .bold))
                        .foregroundStyle(Theme.schoolColor(enemy.school))
                    Text(enemy.name).font(.heading(15)).foregroundStyle(Theme.palette.parchment)
                    Text(enemy.archetype.title)
                        .font(.system(size: 11, weight: .bold, design: .rounded))
                        .foregroundStyle(Theme.palette.mist)
                }
            } else {
                Image(systemName: room.kind.glyph)
                    .font(.system(size: 54, weight: .bold))
                    .foregroundStyle(accent)
            }
        }
        .frame(height: 140)
    }
}

struct RoomCaption: View {
    let room: RoomInstance

    var body: some View {
        Text(caption)
            .font(.body(13))
            .foregroundStyle(Theme.palette.mist)
            .multilineTextAlignment(.center)
            .frame(maxWidth: .infinity)
    }

    private var caption: String {
        switch room.kind {
        case .combat: return "An enemy blocks the way. Swipe up to fight."
        case .elite: return "An elite foe guards rich rewards."
        case .boss: return "The floor boss looms. Swipe up to challenge it."
        case .treasure: return "A cache of loot waits to be claimed."
        case .shop: return "A wandering merchant offers wares."
        case .shrine: return room.shrineTitle.isEmpty ? "A shrine hums with old magic." : room.shrineTitle
        case .rest: return "A safe haven. Swipe up to rest and heal."
        case .trap: return "Something feels wrong here. Tread carefully."
        case .fork: return "The path splits ahead."
        }
    }
}

struct RoomTypeBadge: View {
    let kind: RoomKind
    var body: some View {
        HStack(spacing: 6) {
            Image(systemName: kind.glyph).font(.system(size: 11, weight: .bold))
            Text(kind.title.uppercased()).font(.system(size: 11, weight: .heavy, design: .rounded)).tracking(1)
        }
        .foregroundStyle(Theme.roomColor(kind))
        .padding(.horizontal, 10)
        .padding(.vertical, 5)
        .background(Capsule().fill(Theme.roomColor(kind).opacity(0.16)))
    }
}

struct UpcomingRoomChip: View {
    let node: LaneNode
    var body: some View {
        let room = node.isFork ? node.main : node.main
        let kind: RoomKind = node.isFork ? .fork : room.kind
        return HStack(spacing: 10) {
            Image(systemName: kind.glyph)
                .font(.system(size: 14, weight: .bold))
                .foregroundStyle(Theme.roomColor(kind))
                .frame(width: 24)
            Text(node.isFork ? "Fork in the path" : labelText(room))
                .font(.heading(13))
                .foregroundStyle(Theme.palette.parchment)
            Spacer()
            if node.isFork {
                Image(systemName: "arrow.triangle.branch").foregroundStyle(Theme.palette.mist)
            }
        }
        .padding(.horizontal, 14)
        .padding(.vertical, 11)
        .frame(maxWidth: .infinity)
        .background(
            RoundedRectangle(cornerRadius: 14, style: .continuous)
                .fill(Theme.palette.panel.opacity(0.75))
                .overlay(RoundedRectangle(cornerRadius: 14, style: .continuous).stroke(Theme.roomColor(kind).opacity(0.4), lineWidth: 1))
        )
    }

    private func labelText(_ room: RoomInstance) -> String {
        if let id = room.enemyId, let enemy = GameContent.enemy(id) { return enemy.name }
        return room.kind.title
    }
}

struct ForkBranchCard: View {
    let room: RoomInstance
    let side: String
    let glyph: String
    let tint: Color

    var body: some View {
        let accent = Theme.roomColor(room.kind)
        VStack(spacing: 8) {
            HStack(spacing: 4) {
                Image(systemName: glyph).font(.system(size: 12, weight: .heavy))
                Text(side).font(.system(size: 11, weight: .bold, design: .rounded))
            }
            .foregroundStyle(tint)
            Image(systemName: room.enemyId != nil ? (GameContent.enemy(room.enemyId!)?.glyph ?? room.kind.glyph) : room.kind.glyph)
                .font(.system(size: 34, weight: .bold))
                .foregroundStyle(accent)
            Text(room.risk == .safe ? "Safe Path" : "Perilous")
                .font(.heading(13))
                .foregroundStyle(Theme.palette.parchment)
            Text(room.risk == .safe ? "Guaranteed reward" : "Big risk, big loot")
                .font(.system(size: 10, weight: .semibold, design: .rounded))
                .foregroundStyle(Theme.palette.mist)
                .multilineTextAlignment(.center)
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 16)
        .background(
            RoundedRectangle(cornerRadius: 18, style: .continuous)
                .fill(Theme.palette.panel)
                .overlay(RoundedRectangle(cornerRadius: 18, style: .continuous).stroke(accent.opacity(0.55), lineWidth: 1.4))
        )
    }
}

struct HeroBadge: View {
    let run: RunState
    @State private var breathe = false

    var body: some View {
        let cls = GameContent.classDef(run.classId)
        let accent = Color(hex: cls?.accentHex ?? "F2B33D")
        return ZStack {
            Circle()
                .fill(RadialGradient(colors: [accent.opacity(0.5), .clear], center: .center, startRadius: 1, endRadius: 38))
                .frame(width: 76, height: 76)
            Circle().stroke(accent, lineWidth: 2).frame(width: 56, height: 56)
            Image(systemName: cls?.glyph ?? "person.fill")
                .font(.system(size: 26, weight: .bold))
                .foregroundStyle(accent)
        }
        .scaleEffect(breathe ? 1.05 : 0.97)
        .animation(.easeInOut(duration: 1.8).repeatForever(autoreverses: true), value: breathe)
        .onAppear { breathe = true }
    }
}
