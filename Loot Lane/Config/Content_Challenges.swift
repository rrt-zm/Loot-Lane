import Foundation

struct ChallengeModifierDef: Identifiable, Codable, Hashable {
    var id: String
    var name: String
    var detail: String
    var glyph: String
    var enemyScale: Double
    var soulMultiplier: Double
    var lootBonus: Double
    var startingHealthPenalty: Double
}

enum ChallengeContent {
    static let all: [ChallengeModifierDef] = {
        var list: [ChallengeModifierDef] = []
        list.append(ChallengeModifierDef(id: "ch_glass", name: "Glass Cannon", detail: "Foes hit harder, souls are richer.",
                                         glyph: "burst.fill", enemyScale: 0.25, soulMultiplier: 0.4, lootBonus: 0.1, startingHealthPenalty: 0.2))
        list.append(ChallengeModifierDef(id: "ch_swarm", name: "Endless Horde", detail: "Tougher enemies, greater spoils.",
                                         glyph: "ant.fill", enemyScale: 0.18, soulMultiplier: 0.25, lootBonus: 0.25, startingHealthPenalty: 0))
        list.append(ChallengeModifierDef(id: "ch_greed", name: "Cursed Greed", detail: "More loot, but deadlier halls.",
                                         glyph: "dollarsign.circle.fill", enemyScale: 0.15, soulMultiplier: 0.2, lootBonus: 0.5, startingHealthPenalty: 0.1))
        list.append(ChallengeModifierDef(id: "ch_ironman", name: "No Rest", detail: "Begin with no rest charges. Big rewards.",
                                         glyph: "moon.zzz.fill", enemyScale: 0.1, soulMultiplier: 0.5, lootBonus: 0.2, startingHealthPenalty: 0))
        return list
    }()

    static func modifier(_ id: String) -> ChallengeModifierDef? {
        all.first { $0.id == id }
    }
}
