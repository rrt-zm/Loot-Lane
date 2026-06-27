import SwiftUI

struct RewardDraftView: View {
    @Environment(GameStore.self) private var store
    let title: String
    let options: [RewardOption]
    let allowSkip: Bool
    @State private var appear = false

    var body: some View {
        ZStack {
            Rectangle().fill(Theme.palette.ink.opacity(0.84)).ignoresSafeArea()
            VStack(spacing: 18) {
                Spacer()
                VStack(spacing: 6) {
                    Image(systemName: "shippingbox.fill").font(.system(size: 30)).foregroundStyle(Theme.palette.torch)
                    Text(title).font(.display(22)).foregroundStyle(Theme.palette.parchment)
                    Text("Pick one to claim").font(.body(13)).foregroundStyle(Theme.palette.mist)
                }
                VStack(spacing: 12) {
                    ForEach(Array(options.enumerated()), id: \.element.id) { index, option in
                        RewardCard(option: option)
                            .opacity(appear ? 1 : 0)
                            .offset(y: appear ? 0 : 30)
                            .animation(.spring(response: 0.4, dampingFraction: 0.7).delay(Double(index) * 0.08), value: appear)
                            .onTapGesture { store.pickReward(option) }
                    }
                }
                .padding(.horizontal, 20)
                if allowSkip {
                    Button("Leave it behind") { store.skipReward() }
                        .font(.heading(14))
                        .foregroundStyle(Theme.palette.mist)
                        .padding(.top, 4)
                }
                Spacer()
            }
        }
        .onAppear { appear = true }
    }
}

struct RewardCard: View {
    let option: RewardOption

    var body: some View {
        let accent = Color(hex: option.accentHex)
        HStack(spacing: 14) {
            ZStack {
                RoundedRectangle(cornerRadius: 14, style: .continuous)
                    .fill(accent.opacity(0.16))
                    .frame(width: 56, height: 56)
                Image(systemName: option.glyph)
                    .font(.system(size: 26, weight: .bold))
                    .foregroundStyle(accent)
            }
            VStack(alignment: .leading, spacing: 4) {
                HStack(spacing: 8) {
                    Text(option.title).font(.heading(16)).foregroundStyle(Theme.palette.parchment).lineLimit(1)
                    if option.kind != .gold && option.kind != .heal {
                        RarityBadge(rarity: option.rarity)
                    }
                }
                Text(option.subtitle)
                    .font(.body(12))
                    .foregroundStyle(Theme.palette.mist)
                    .lineLimit(2)
                effectLine
            }
            Spacer(minLength: 0)
            Image(systemName: "chevron.right").foregroundStyle(accent)
        }
        .padding(14)
        .background(
            RoundedRectangle(cornerRadius: 18, style: .continuous)
                .fill(Theme.palette.panel)
                .overlay(RoundedRectangle(cornerRadius: 18, style: .continuous).stroke(accent.opacity(0.6), lineWidth: 1.4))
                .shadow(color: accent.opacity(0.2), radius: 10, y: 4)
        )
        .pressableScale()
    }

    @ViewBuilder
    private var effectLine: some View {
        if let text = ItemSummary.effectText(for: option) {
            Text(text)
                .font(.system(size: 11, weight: .bold, design: .rounded))
                .foregroundStyle(Color(hex: option.accentHex))
        }
    }
}

struct SkillDraftView: View {
    @Environment(GameStore.self) private var store
    let skills: [SkillDef]
    @State private var appear = false

    var body: some View {
        ZStack {
            Rectangle().fill(Theme.palette.ink.opacity(0.85)).ignoresSafeArea()
            VStack(spacing: 18) {
                Spacer()
                VStack(spacing: 6) {
                    Image(systemName: "arrow.up.circle.fill").font(.system(size: 32)).foregroundStyle(Theme.palette.arcane)
                    Text("Level Up!").font(.display(24)).foregroundStyle(Theme.palette.parchment)
                    Text("Draft a new skill").font(.body(13)).foregroundStyle(Theme.palette.mist)
                }
                VStack(spacing: 12) {
                    ForEach(Array(skills.enumerated()), id: \.element.id) { index, skill in
                        SkillCard(skill: skill)
                            .opacity(appear ? 1 : 0)
                            .offset(y: appear ? 0 : 30)
                            .animation(.spring(response: 0.4, dampingFraction: 0.7).delay(Double(index) * 0.08), value: appear)
                            .onTapGesture { store.pickSkill(skill) }
                    }
                }
                .padding(.horizontal, 20)
                Spacer()
            }
        }
        .onAppear { appear = true }
    }
}

struct SkillCard: View {
    let skill: SkillDef

    var body: some View {
        let accent = Theme.schoolColor(skill.school)
        HStack(spacing: 14) {
            GlyphMedallion(glyph: "sparkles", tint: accent, size: 52)
            VStack(alignment: .leading, spacing: 4) {
                Text(skill.name).font(.heading(16)).foregroundStyle(Theme.palette.parchment)
                Text(skill.flavor).font(.body(12)).foregroundStyle(Theme.palette.mist).lineLimit(2)
                Text(ItemSummary.modifierText(skill.modifiers))
                    .font(.system(size: 11, weight: .bold, design: .rounded))
                    .foregroundStyle(accent)
            }
            Spacer(minLength: 0)
        }
        .padding(14)
        .background(
            RoundedRectangle(cornerRadius: 18, style: .continuous)
                .fill(Theme.palette.panel)
                .overlay(RoundedRectangle(cornerRadius: 18, style: .continuous).stroke(accent.opacity(0.6), lineWidth: 1.4))
        )
        .pressableScale()
    }
}
