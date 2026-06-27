import Foundation

enum RelicContent {
    static let all: [RelicDef] = {
        var list: [RelicDef] = []
        list.append(RelicDef(id: "r_ember_seal", name: "Ember Seal", rarity: .uncommon, synergyTag: "fire",
                             flavor: "Burns linger a heartbeat longer.",
                             modifiers: Modifiers(statusPotency: [StatusKind.burn.rawValue: 1], statusDamageBonus: 0.15,
                                                  schoolAffinity: [DamageSchool.fire.rawValue: 0.1])))
        list.append(RelicDef(id: "r_venom_gland", name: "Venom Gland", rarity: .uncommon, synergyTag: "poison",
                             flavor: "Poison spreads where it lands.",
                             modifiers: Modifiers(onHitStatuses: [StatusApplication(kind: .poison, stacks: 1)],
                                                  statusPotency: [StatusKind.poison.rawValue: 1])))
        list.append(RelicDef(id: "r_iron_heart", name: "Iron Heart", rarity: .uncommon, synergyTag: "armor",
                             flavor: "A core of unyielding ore.",
                             modifiers: Modifiers(flatStats: StatBlock(maxHealth: 16, attack: 0, armor: 3, critChance: 0, critMultiplier: 0, speed: 0))))
        list.append(RelicDef(id: "r_whetstone", name: "Bloodied Whetstone", rarity: .uncommon, synergyTag: "crit",
                             flavor: "Sharper edges, deeper wounds.",
                             modifiers: Modifiers(flatStats: StatBlock(maxHealth: 0, attack: 2, armor: 0, critChance: 0.08, critMultiplier: 0.15, speed: 0))))
        list.append(RelicDef(id: "r_leech_band", name: "Leechroot Band", rarity: .rare, synergyTag: "lifesteal",
                             flavor: "It feeds when you feed.",
                             modifiers: Modifiers(lifestealPercent: 0.15)))
        list.append(RelicDef(id: "r_thorn_mantle", name: "Thornweave Mantle", rarity: .rare, synergyTag: "armor",
                             flavor: "Strike it and bleed for it.",
                             modifiers: Modifiers(flatStats: StatBlock(maxHealth: 10, attack: 0, armor: 2, critChance: 0, critMultiplier: 0, speed: 0),
                                                  thornsPercent: 0.3)))
        list.append(RelicDef(id: "r_frost_lens", name: "Frostglass Lens", rarity: .rare, synergyTag: "frost",
                             flavor: "Cold clarity slows the foe.",
                             modifiers: Modifiers(onHitStatuses: [StatusApplication(kind: .freeze, stacks: 1)],
                                                  statusPotency: [StatusKind.freeze.rawValue: 1],
                                                  schoolAffinity: [DamageSchool.frost.rawValue: 0.12])))
        list.append(RelicDef(id: "r_pyre_idol", name: "Pyre Idol", rarity: .rare, synergyTag: "fire",
                             flavor: "It hungers for kindling.",
                             modifiers: Modifiers(onHitStatuses: [StatusApplication(kind: .burn, stacks: 2)],
                                                  statusDamageBonus: 0.2)))
        list.append(RelicDef(id: "r_assassin_mark", name: "Assassin's Mark", rarity: .rare, synergyTag: "crit",
                             flavor: "Find the gap. End it.",
                             modifiers: Modifiers(flatStats: StatBlock(maxHealth: 0, attack: 0, armor: 0, critChance: 0.12, critMultiplier: 0.25, speed: 1),
                                                  executeThreshold: 0.12)))
        list.append(RelicDef(id: "r_giant_sigil", name: "Sigil of the Giant", rarity: .epic, synergyTag: "armor",
                             flavor: "Stand like a mountain.",
                             modifiers: Modifiers(flatStats: StatBlock(maxHealth: 30, attack: 3, armor: 5, critChance: 0, critMultiplier: 0, speed: -1),
                                                  damageReductionPercent: 0.1)))
        list.append(RelicDef(id: "r_serpent_crown", name: "Serpent Crown", rarity: .epic, synergyTag: "poison",
                             flavor: "All venom answers to you.",
                             modifiers: Modifiers(onHitStatuses: [StatusApplication(kind: .poison, stacks: 2)],
                                                  statusPotency: [StatusKind.poison.rawValue: 2],
                                                  statusDamageBonus: 0.3)))
        list.append(RelicDef(id: "r_phoenix_feather", name: "Phoenix Feather", rarity: .epic, synergyTag: "fire",
                             flavor: "From ashes, vigor.",
                             modifiers: Modifiers(flatStats: StatBlock(maxHealth: 12, attack: 4, armor: 0, critChance: 0, critMultiplier: 0, speed: 0),
                                                  onKillHeal: 5, schoolAffinity: [DamageSchool.fire.rawValue: 0.18])))
        list.append(RelicDef(id: "r_duelist_glove", name: "Duelist's Glove", rarity: .epic, synergyTag: "speed",
                             flavor: "First, fast, and final.",
                             modifiers: Modifiers(flatStats: StatBlock(maxHealth: 0, attack: 4, armor: 0, critChance: 0.06, critMultiplier: 0.1, speed: 4),
                                                  extraStrikes: 1)))
        list.append(RelicDef(id: "r_vampire_lord", name: "Heart of the Vampire Lord", rarity: .legendary, synergyTag: "lifesteal",
                             flavor: "Death is merely a meal.",
                             modifiers: Modifiers(flatStats: StatBlock(maxHealth: 18, attack: 5, armor: 1, critChance: 0.05, critMultiplier: 0.1, speed: 1),
                                                  lifestealPercent: 0.3, onKillHeal: 8)))
        list.append(RelicDef(id: "r_world_tree", name: "Seed of the World Tree", rarity: .legendary, synergyTag: "regen",
                             flavor: "Life persists, always.",
                             modifiers: Modifiers(flatStats: StatBlock(maxHealth: 40, attack: 2, armor: 3, critChance: 0, critMultiplier: 0, speed: 0),
                                                  selfBuffsAtStart: [StatusApplication(kind: .regen, stacks: 3)],
                                                  damageReductionPercent: 0.08)))
        list.append(RelicDef(id: "r_midas_coin", name: "Midas Coin", rarity: .rare, synergyTag: "gold",
                             flavor: "Everything you touch glitters.",
                             modifiers: Modifiers(goldFind: 0.4)))
        list.append(RelicDef(id: "r_berserker_totem", name: "Berserker Totem", rarity: .epic, synergyTag: "rage",
                             flavor: "Pain only sharpens the rage.",
                             modifiers: Modifiers(flatStats: StatBlock(maxHealth: 0, attack: 8, armor: -1, critChance: 0.04, critMultiplier: 0.2, speed: 1),
                                                  selfBuffsAtStart: [StatusApplication(kind: .enrage, stacks: 2)])))
        list.append(RelicDef(id: "r_warding_charm", name: "Warding Charm", rarity: .uncommon, synergyTag: "evasion",
                             flavor: "A whisper of misdirection.",
                             modifiers: Modifiers(dodgeChance: 0.1)))
        return list
    }()
}
