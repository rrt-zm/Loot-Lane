import SwiftUI

extension Color {
    init(hex: String) {
        let trimmed = hex.trimmingCharacters(in: CharacterSet.alphanumerics.inverted)
        var value: UInt64 = 0
        Scanner(string: trimmed).scanHexInt64(&value)
        let r, g, b, a: Double
        switch trimmed.count {
        case 8:
            r = Double((value >> 24) & 0xFF) / 255
            g = Double((value >> 16) & 0xFF) / 255
            b = Double((value >> 8) & 0xFF) / 255
            a = Double(value & 0xFF) / 255
        case 6:
            r = Double((value >> 16) & 0xFF) / 255
            g = Double((value >> 8) & 0xFF) / 255
            b = Double(value & 0xFF) / 255
            a = 1
        default:
            r = 1; g = 1; b = 1; a = 1
        }
        self.init(.sRGB, red: r, green: g, blue: b, opacity: a)
    }
}

struct DungeonPalette {
    var abyss: Color
    var dusk: Color
    var panel: Color
    var panelEdge: Color
    var torch: Color
    var ember: Color
    var arcane: Color
    var parchment: Color
    var ink: Color
    var mist: Color

    static let standard = DungeonPalette(
        abyss: Color(hex: "0B0814"),
        dusk: Color(hex: "171127"),
        panel: Color(hex: "211733"),
        panelEdge: Color(hex: "3C2A57"),
        torch: Color(hex: "F2B33D"),
        ember: Color(hex: "E0563B"),
        arcane: Color(hex: "9B6DE0"),
        parchment: Color(hex: "EAD9B0"),
        ink: Color(hex: "0A0712"),
        mist: Color(hex: "5C7C9C")
    )

    static let lighter = DungeonPalette(
        abyss: Color(hex: "2A2440"),
        dusk: Color(hex: "352C4F"),
        panel: Color(hex: "423763"),
        panelEdge: Color(hex: "5C4A82"),
        torch: Color(hex: "FFC74D"),
        ember: Color(hex: "F2785C"),
        arcane: Color(hex: "B58BF0"),
        parchment: Color(hex: "F4E8C8"),
        ink: Color(hex: "1A1428"),
        mist: Color(hex: "7E9BB8")
    )
}

enum Theme {
    static var palette: DungeonPalette = .standard

    static func rarityColor(_ rarity: Rarity) -> Color {
        switch rarity {
        case .common: return Color(hex: "9AA4B2")
        case .uncommon: return Color(hex: "5FCF80")
        case .rare: return Color(hex: "4FA8E0")
        case .epic: return Color(hex: "B06DE6")
        case .legendary: return Color(hex: "F2B33D")
        }
    }

    static func schoolColor(_ school: DamageSchool) -> Color {
        switch school {
        case .physical: return Color(hex: "D9C28A")
        case .fire: return Color(hex: "E0563B")
        case .poison: return Color(hex: "7ED957")
        case .frost: return Color(hex: "6BC6E8")
        case .arcane: return Color(hex: "B06DE6")
        }
    }

    static func statusColor(_ kind: StatusKind) -> Color {
        switch kind {
        case .burn: return Color(hex: "E0563B")
        case .poison: return Color(hex: "7ED957")
        case .freeze: return Color(hex: "6BC6E8")
        case .bleed: return Color(hex: "D14B5E")
        case .shieldUp: return Color(hex: "F2B33D")
        case .enrage: return Color(hex: "F2785C")
        case .regen: return Color(hex: "5FCF80")
        case .weaken: return Color(hex: "9B6DE0")
        }
    }

    static func roomColor(_ kind: RoomKind) -> Color {
        switch kind {
        case .combat: return Color(hex: "C76B5A")
        case .elite: return Color(hex: "E0883B")
        case .fork: return Color(hex: "6BA8E0")
        case .treasure: return Color(hex: "F2B33D")
        case .shrine: return Color(hex: "9B6DE0")
        case .shop: return Color(hex: "5FCF80")
        case .rest: return Color(hex: "6FC8B0")
        case .trap: return Color(hex: "D14B5E")
        case .boss: return Color(hex: "E03B5B")
        }
    }

    static func toneColor(_ tone: LogTone) -> Color {
        switch tone {
        case .neutral: return palette.parchment.opacity(0.85)
        case .good: return Color(hex: "7ED957")
        case .bad: return Color(hex: "E0563B")
        case .loot: return Color(hex: "F2B33D")
        case .danger: return Color(hex: "E03B5B")
        }
    }
}

enum Metrics {
    static let cardCorner: CGFloat = 22
    static let panelCorner: CGFloat = 18
    static let chipCorner: CGFloat = 12
    static let hairline: CGFloat = 1
    static let pagePadding: CGFloat = 20
}

extension Font {
    static func display(_ size: CGFloat) -> Font { .system(size: size, weight: .heavy, design: .serif) }
    static func heading(_ size: CGFloat) -> Font { .system(size: size, weight: .bold, design: .serif) }
    static func body(_ size: CGFloat) -> Font { .system(size: size, weight: .regular, design: .rounded) }
    static func numeric(_ size: CGFloat) -> Font { .system(size: size, weight: .heavy, design: .rounded).monospacedDigit() }
}
