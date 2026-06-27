import Foundation

enum ClassContent {
    static let all: [ClassDef] = {
        var list: [ClassDef] = []
        list.append(ClassDef(id: "c_knight", name: "Ironclad Knight",
                             flavor: "A wall of steel who outlasts the dungeon's worst.",
                             baseStats: StatBlock(maxHealth: 96, attack: 11, armor: 5, critChance: 0.04, critMultiplier: 1.5, speed: 4),
                             startingWeaponId: "w_oak_club", startingRelicIds: ["r_iron_heart"],
                             startingSkillIds: ["s_toughen"], startingPotionIds: ["p_heal"],
                             restCharges: 3, unlockCost: 0, glyph: "shield.fill", accentHex: "C9A24B", signatureSchool: .physical))
        list.append(ClassDef(id: "c_rogue", name: "Shadow Rogue",
                             flavor: "Swift, precise, and gone before the body falls.",
                             baseStats: StatBlock(maxHealth: 72, attack: 12, armor: 1, critChance: 0.14, critMultiplier: 1.7, speed: 8),
                             startingWeaponId: "w_hunting_bow", startingRelicIds: ["r_whetstone"],
                             startingSkillIds: ["s_keen_eye"], startingPotionIds: ["p_heal"],
                             restCharges: 3, unlockCost: 0, glyph: "eye.fill", accentHex: "7ED957", signatureSchool: .physical))
        list.append(ClassDef(id: "c_pyromancer", name: "Pyromancer",
                             flavor: "Wreaths the lane in cleansing flame.",
                             baseStats: StatBlock(maxHealth: 76, attack: 12, armor: 2, critChance: 0.06, critMultiplier: 1.6, speed: 6),
                             startingWeaponId: "w_torch_brand", startingRelicIds: ["r_ember_seal"],
                             startingSkillIds: ["s_pyromancy"], startingPotionIds: ["p_heal"],
                             restCharges: 3, unlockCost: 60, glyph: "flame.fill", accentHex: "E0563B", signatureSchool: .fire))
        list.append(ClassDef(id: "c_plaguebringer", name: "Plaguebringer",
                             flavor: "Patience and poison rot all who stand.",
                             baseStats: StatBlock(maxHealth: 80, attack: 10, armor: 2, critChance: 0.05, critMultiplier: 1.5, speed: 6),
                             startingWeaponId: "w_serpent_fang", startingRelicIds: ["r_venom_gland"],
                             startingSkillIds: ["s_toxicology"], startingPotionIds: ["p_heal"],
                             restCharges: 3, unlockCost: 90, glyph: "drop.fill", accentHex: "7ED957", signatureSchool: .poison))
        list.append(ClassDef(id: "c_frostward", name: "Frostward Sentinel",
                             flavor: "Freezes foes and weathers the storm.",
                             baseStats: StatBlock(maxHealth: 90, attack: 11, armor: 4, critChance: 0.05, critMultiplier: 1.5, speed: 5),
                             startingWeaponId: "w_frost_dirk", startingRelicIds: ["r_frost_lens"],
                             startingSkillIds: ["s_glacial_armor"], startingPotionIds: ["p_heal"],
                             restCharges: 3, unlockCost: 120, glyph: "snowflake", accentHex: "6BC6E8", signatureSchool: .frost))
        list.append(ClassDef(id: "c_bloodletter", name: "Bloodletter",
                             flavor: "Every wound dealt mends their own.",
                             baseStats: StatBlock(maxHealth: 78, attack: 13, armor: 2, critChance: 0.08, critMultiplier: 1.6, speed: 6),
                             startingWeaponId: "w_vampiric_sabre", startingRelicIds: ["r_leech_band"],
                             startingSkillIds: ["s_vampirism"], startingPotionIds: ["p_heal"],
                             restCharges: 3, unlockCost: 160, glyph: "drop.triangle.fill", accentHex: "D14B5E", signatureSchool: .arcane))
        return list
    }()
}
