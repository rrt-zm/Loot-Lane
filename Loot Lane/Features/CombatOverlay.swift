import SwiftUI

private struct DamageFloater: Identifiable {
    let id: Int
    let text: String
    let color: Color
    let side: CombatSide
    let crit: Bool
}

struct CombatOverlay: View {
    let report: CombatReport
    @Environment(GameStore.self) private var store

    @State private var heroHealth: Int = 0
    @State private var enemyHealth: Int = 0
    @State private var caption: String = ""
    @State private var floaters: [DamageFloater] = []
    @State private var heroFlash = false
    @State private var enemyFlash = false
    @State private var enemyShake = false
    @State private var heroShake = false
    @State private var floaterId = 0
    @State private var finished = false
    @State private var started = false

    var body: some View {
        ZStack {
            Rectangle()
                .fill(Theme.palette.ink.opacity(0.86))
                .ignoresSafeArea()

            VStack(spacing: 18) {
                Text("BATTLE").font(.display(20)).tracking(4).foregroundStyle(Theme.palette.ember)

                enemyPanel
                clashIcon
                heroPanel

                Text(caption)
                    .font(.body(14))
                    .foregroundStyle(Theme.palette.parchment)
                    .frame(height: 40)
                    .multilineTextAlignment(.center)
                    .padding(.horizontal, 24)

                Text("Tap to speed up")
                    .font(.system(size: 11, weight: .semibold, design: .rounded))
                    .foregroundStyle(Theme.palette.mist)
            }
            .padding(.horizontal, 24)

            ForEach(floaters) { floater in
                FloaterView(floater: floater)
                    .id(floater.id)
            }
        }
        .contentShape(Rectangle())
        .onTapGesture { skip() }
        .onAppear {
            guard !started else { return }
            started = true
            heroHealth = report.heroHealthStart
            enemyHealth = report.enemyHealthStart
            Task { await playback() }
        }
    }

    private var enemyPanel: some View {
        VStack(spacing: 10) {
            ZStack {
                Circle()
                    .fill(RadialGradient(colors: [Theme.schoolColor(report.enemySchool).opacity(0.4), .clear], center: .center, startRadius: 2, endRadius: 70))
                    .frame(width: 140, height: 140)
                Image(systemName: report.enemyGlyph)
                    .font(.system(size: 60, weight: .bold))
                    .foregroundStyle(enemyFlash ? .white : Theme.schoolColor(report.enemySchool))
            }
            .scaleEffect(enemyShake ? 1.08 : 1)
            .offset(x: enemyShake ? 6 : 0)
            Text(report.enemyName).font(.heading(17)).foregroundStyle(Theme.palette.parchment)
            HealthMeter(value: enemyHealth, maxValue: report.enemyHealthStart, tint: Theme.palette.ember)
                .frame(width: 220)
        }
    }

    private var heroPanel: some View {
        VStack(spacing: 8) {
            HealthMeter(value: heroHealth, maxValue: report.heroMaxHealth, tint: Color(hex: "5FCF80"))
                .frame(width: 220)
            HStack(spacing: 8) {
                Image(systemName: "person.fill")
                    .font(.system(size: 22, weight: .bold))
                    .foregroundStyle(heroFlash ? .white : Theme.palette.torch)
                Text("You").font(.heading(15)).foregroundStyle(Theme.palette.parchment)
            }
            .scaleEffect(heroShake ? 1.06 : 1)
            .offset(x: heroShake ? -6 : 0)
        }
    }

    private var clashIcon: some View {
        Image(systemName: "burst.fill")
            .font(.system(size: 22))
            .foregroundStyle(Theme.palette.torch.opacity(0.7))
    }

    private func playback() async {
        let reduced = store.profile.settings.reducedMotion
        for event in report.events {
            if finished { break }
            apply(event)
            let delay: UInt64 = reduced ? 60_000_000 : delayFor(event)
            try? await Task.sleep(nanoseconds: delay)
        }
        if !finished {
            heroHealth = report.heroHealthAfter
            enemyHealth = report.heroWon ? 0 : enemyHealth
            try? await Task.sleep(nanoseconds: 350_000_000)
            complete()
        }
    }

    private func delayFor(_ event: CombatEvent) -> UInt64 {
        switch event.kind {
        case .start: return 500_000_000
        case .crit, .execute, .enemyDown, .heroDown: return 480_000_000
        case .statusApply: return 280_000_000
        case .statusTick: return 240_000_000
        default: return 340_000_000
        }
    }

    private func apply(_ event: CombatEvent) {
        caption = event.text
        withAnimation(.easeOut(duration: 0.25)) {
            heroHealth = event.heroHealth
            enemyHealth = event.enemyHealth
        }
        switch event.kind {
        case .strike, .crit, .execute:
            if event.source == .hero {
                spawnFloater(text: "-\(event.amount)", color: event.kind == .crit ? Theme.palette.torch : .white, side: .enemy, crit: event.kind == .crit)
                flashEnemy()
            } else {
                spawnFloater(text: "-\(event.amount)", color: Color(hex: "E0563B"), side: .hero, crit: event.kind == .crit)
                flashHero()
            }
            store.feedback.rigid(event.kind == .crit ? 1.0 : 0.6)
        case .statusTick:
            let target: CombatSide = event.source
            spawnFloater(text: "-\(event.amount)", color: event.status.map { Theme.statusColor($0) } ?? .white, side: target, crit: false)
        case .heal:
            spawnFloater(text: "+\(event.amount)", color: Color(hex: "5FCF80"), side: event.source, crit: false)
        case .thorns:
            spawnFloater(text: "-\(event.amount)", color: Color(hex: "D14B5E"), side: .enemy, crit: false)
        case .statusApply:
            if let status = event.status {
                spawnFloater(text: status.title, color: Theme.statusColor(status), side: event.source == .hero ? .enemy : .hero, crit: false)
            }
        case .dodge:
            spawnFloater(text: "DODGE", color: Theme.palette.mist, side: event.source, crit: false)
        case .enemyDown:
            flashEnemy()
            store.feedback.heavy()
        case .heroDown:
            flashHero()
            store.feedback.error()
        case .start:
            break
        }
    }

    private func flashEnemy() {
        enemyFlash = true
        enemyShake = true
        withAnimation(.easeOut(duration: 0.18)) { enemyFlash = false; enemyShake = false }
    }

    private func flashHero() {
        heroFlash = true
        heroShake = true
        withAnimation(.easeOut(duration: 0.18)) { heroFlash = false; heroShake = false }
    }

    private func spawnFloater(text: String, color: Color, side: CombatSide, crit: Bool) {
        floaterId += 1
        let floater = DamageFloater(id: floaterId, text: text, color: color, side: side, crit: crit)
        floaters.append(floater)
        let id = floater.id
        Task {
            try? await Task.sleep(nanoseconds: 800_000_000)
            floaters.removeAll { $0.id == id }
        }
    }

    private func skip() {
        guard !finished else { return }
        finished = true
        heroHealth = report.heroHealthAfter
        enemyHealth = report.heroWon ? 0 : enemyHealth
        complete()
    }

    private func complete() {
        guard store.phase == .combat(report) || isCombatPhase else { return }
        store.resolveCombatPresentation()
    }

    private var isCombatPhase: Bool {
        if case .combat = store.phase { return true }
        return false
    }
}

struct HealthMeter: View {
    let value: Int
    let maxValue: Int
    let tint: Color

    private var fraction: CGFloat {
        guard maxValue > 0 else { return 0 }
        return CGFloat(max(0, min(value, maxValue))) / CGFloat(maxValue)
    }

    var body: some View {
        ZStack(alignment: .leading) {
            GeometryReader { geo in
                Capsule().fill(Theme.palette.ink.opacity(0.7))
                Capsule()
                    .fill(LinearGradient(colors: [tint, tint.opacity(0.6)], startPoint: .leading, endPoint: .trailing))
                    .frame(width: max(0, geo.size.width * fraction))
                    .animation(.easeOut(duration: 0.25), value: fraction)
            }
            Text("\(max(0, value))")
                .font(.numeric(13))
                .foregroundStyle(.white)
                .shadow(color: .black, radius: 2)
                .padding(.leading, 10)
        }
        .frame(height: 18)
        .overlay(Capsule().stroke(tint.opacity(0.5), lineWidth: 1))
    }
}

private struct FloaterView: View {
    let floater: DamageFloater
    @State private var rise = false

    var body: some View {
        Text(floater.text)
            .font(.system(size: floater.crit ? 30 : 22, weight: .heavy, design: .rounded))
            .foregroundStyle(floater.color)
            .shadow(color: .black.opacity(0.7), radius: 3)
            .offset(x: floater.side == .enemy ? 40 : -40, y: (floater.side == .enemy ? -150 : 120) + (rise ? -50 : 0))
            .opacity(rise ? 0 : 1)
            .scaleEffect(rise ? 1.2 : 0.8)
            .onAppear {
                withAnimation(.easeOut(duration: 0.8)) { rise = true }
            }
    }
}
