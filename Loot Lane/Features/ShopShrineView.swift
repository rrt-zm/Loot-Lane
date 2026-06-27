import SwiftUI

struct ShopView: View {
    @Environment(GameStore.self) private var store
    let offers: [ShopOffer]

    var body: some View {
        ZStack {
            Rectangle().fill(Theme.palette.ink.opacity(0.86)).ignoresSafeArea()
            VStack(spacing: 16) {
                Spacer()
                VStack(spacing: 6) {
                    Image(systemName: "cart.fill").font(.system(size: 30)).foregroundStyle(Color(hex: "5FCF80"))
                    Text("Wandering Merchant").font(.display(22)).foregroundStyle(Theme.palette.parchment)
                    IconChip(glyph: "dollarsign.circle.fill", text: "\(store.run?.gold ?? 0) gold", tint: Theme.palette.torch)
                }
                if offers.isEmpty {
                    Text("\"Sold out, traveler. Safe travels.\"")
                        .font(.body(14)).foregroundStyle(Theme.palette.mist)
                        .padding(.vertical, 20)
                } else {
                    VStack(spacing: 10) {
                        ForEach(offers) { offer in
                            ShopRow(offer: offer, gold: store.run?.gold ?? 0) { store.buy(offer) }
                        }
                    }
                    .padding(.horizontal, 20)
                }
                Button("Leave the Shop") { store.leaveShop() }
                    .buttonStyle(RuneButtonStyle(fill: Theme.palette.torch, textColor: Theme.palette.ink))
                    .padding(.horizontal, 30)
                    .padding(.top, 6)
                Spacer()
            }
        }
    }
}

struct ShopRow: View {
    let offer: ShopOffer
    let gold: Int
    let onBuy: () -> Void

    private var affordable: Bool { gold >= offer.price }

    var body: some View {
        let accent = offer.kind == .relic ? Theme.rarityColor(offer.rarity) : Theme.palette.parchment
        HStack(spacing: 12) {
            ZStack {
                RoundedRectangle(cornerRadius: 12, style: .continuous).fill(accent.opacity(0.16)).frame(width: 48, height: 48)
                Image(systemName: offer.glyph).font(.system(size: 22, weight: .bold)).foregroundStyle(accent)
            }
            VStack(alignment: .leading, spacing: 3) {
                HStack(spacing: 6) {
                    Text(offer.title).font(.heading(14)).foregroundStyle(Theme.palette.parchment).lineLimit(1)
                    if offer.kind != .heal { RarityBadge(rarity: offer.rarity) }
                }
                Text(offer.subtitle).font(.body(11)).foregroundStyle(Theme.palette.mist).lineLimit(1)
            }
            Spacer(minLength: 0)
            Button(action: onBuy) {
                HStack(spacing: 4) {
                    Image(systemName: "dollarsign.circle.fill").font(.system(size: 12))
                    Text("\(offer.price)").font(.numeric(14))
                }
                .foregroundStyle(affordable ? Theme.palette.ink : Theme.palette.mist)
                .padding(.horizontal, 12).padding(.vertical, 8)
                .background(Capsule().fill(affordable ? Theme.palette.torch : Theme.palette.panelEdge))
            }
            .buttonStyle(.plain)
            .disabled(!affordable)
        }
        .padding(12)
        .background(
            RoundedRectangle(cornerRadius: 16, style: .continuous)
                .fill(Theme.palette.panel)
                .overlay(RoundedRectangle(cornerRadius: 16, style: .continuous).stroke(Theme.palette.panelEdge, lineWidth: 1))
        )
    }
}

struct ShrineView: View {
    @Environment(GameStore.self) private var store
    let room: RoomInstance
    @State private var glow = false

    var body: some View {
        ZStack {
            Rectangle().fill(Theme.palette.ink.opacity(0.88)).ignoresSafeArea()
            VStack(spacing: 22) {
                Spacer()
                ZStack {
                    Circle()
                        .fill(RadialGradient(colors: [Theme.palette.arcane.opacity(glow ? 0.6 : 0.3), .clear], center: .center, startRadius: 4, endRadius: 120))
                        .frame(width: 220, height: 220)
                        .animation(.easeInOut(duration: 1.8).repeatForever(autoreverses: true), value: glow)
                    Image(systemName: "flame.circle.fill")
                        .font(.system(size: 70, weight: .bold))
                        .foregroundStyle(Theme.palette.arcane)
                }
                Text("Shrine").font(.display(24)).foregroundStyle(Theme.palette.parchment)
                Text(room.shrineTitle.isEmpty ? "An ancient shrine offers a bargain." : room.shrineTitle)
                    .font(.body(15))
                    .foregroundStyle(Theme.palette.mist)
                    .multilineTextAlignment(.center)
                    .padding(.horizontal, 36)
                VStack(spacing: 12) {
                    Button {
                        store.resolveShrine(accept: true)
                    } label: {
                        Label("Accept the Offering", systemImage: "hand.raised.fill")
                    }
                    .buttonStyle(RuneButtonStyle(fill: Theme.palette.arcane))

                    Button {
                        store.resolveShrine(accept: false)
                    } label: {
                        Text("Refuse and Pass")
                    }
                    .buttonStyle(RuneButtonStyle(fill: Theme.palette.panel, textColor: Theme.palette.parchment, prominent: false))
                }
                .padding(.horizontal, 30)
                Spacer()
            }
        }
        .onAppear { glow = true }
    }
}
