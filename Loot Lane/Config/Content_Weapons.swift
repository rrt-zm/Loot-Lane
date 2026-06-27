import Foundation

enum WeaponContent {
    static let all: [WeaponDef] = {
        var list: [WeaponDef] = []
        list.append(WeaponDef(id: "w_rusted_blade", name: "Rusted Shortblade", rarity: .common, school: .physical,
                              flavor: "Chipped, but it bites.",
                              modifiers: Modifiers(flatStats: StatBlock(maxHealth: 0, attack: 5, armor: 0, critChance: 0.03, critMultiplier: 0, speed: 1))))
        list.append(WeaponDef(id: "w_oak_club", name: "Oaken Club", rarity: .common, school: .physical,
                              flavor: "Heavy, honest, and slow.",
                              modifiers: Modifiers(flatStats: StatBlock(maxHealth: 6, attack: 6, armor: 1, critChance: 0, critMultiplier: 0, speed: -1))))
        list.append(WeaponDef(id: "w_hunting_bow", name: "Hunting Bow", rarity: .common, school: .physical,
                              flavor: "Quick draws from the tree line.",
                              modifiers: Modifiers(flatStats: StatBlock(maxHealth: 0, attack: 4, armor: 0, critChance: 0.08, critMultiplier: 0.1, speed: 2))))
        list.append(WeaponDef(id: "w_torch_brand", name: "Torch Brand", rarity: .uncommon, school: .fire,
                              flavor: "A wrapped branch, ever-burning.",
                              modifiers: Modifiers(flatStats: StatBlock(maxHealth: 0, attack: 6, armor: 0, critChance: 0.04, critMultiplier: 0, speed: 0),
                                                   onHitStatuses: [StatusApplication(kind: .burn, stacks: 2)])))
        list.append(WeaponDef(id: "w_serpent_fang", name: "Serpent Fang", rarity: .uncommon, school: .poison,
                              flavor: "Drips with distilled venom.",
                              modifiers: Modifiers(flatStats: StatBlock(maxHealth: 0, attack: 5, armor: 0, critChance: 0.06, critMultiplier: 0, speed: 2),
                                                   onHitStatuses: [StatusApplication(kind: .poison, stacks: 3)])))
        list.append(WeaponDef(id: "w_frost_dirk", name: "Frostbite Dirk", rarity: .uncommon, school: .frost,
                              flavor: "The hilt never warms.",
                              modifiers: Modifiers(flatStats: StatBlock(maxHealth: 0, attack: 6, armor: 1, critChance: 0.05, critMultiplier: 0, speed: 1),
                                                   onHitStatuses: [StatusApplication(kind: .freeze, stacks: 1)])))
        list.append(WeaponDef(id: "w_warhammer", name: "Bulwark Hammer", rarity: .uncommon, school: .physical,
                              flavor: "Built for those who hold the line.",
                              modifiers: Modifiers(flatStats: StatBlock(maxHealth: 14, attack: 7, armor: 3, critChance: 0, critMultiplier: 0, speed: -1))))
        list.append(WeaponDef(id: "w_twin_daggers", name: "Twin Whispers", rarity: .rare, school: .physical,
                              flavor: "Two strikes for every breath.",
                              modifiers: Modifiers(flatStats: StatBlock(maxHealth: 0, attack: 5, armor: 0, critChance: 0.12, critMultiplier: 0.2, speed: 3),
                                                   extraStrikes: 1)))
        list.append(WeaponDef(id: "w_emberstaff", name: "Emberheart Staff", rarity: .rare, school: .fire,
                              flavor: "Coals smolder within the wood.",
                              modifiers: Modifiers(flatStats: StatBlock(maxHealth: 0, attack: 9, armor: 0, critChance: 0.05, critMultiplier: 0, speed: 0),
                                                   onHitStatuses: [StatusApplication(kind: .burn, stacks: 3)],
                                                   statusPotency: [StatusKind.burn.rawValue: 1])))
        list.append(WeaponDef(id: "w_plague_censer", name: "Plague Censer", rarity: .rare, school: .poison,
                              flavor: "A swinging fume of rot.",
                              modifiers: Modifiers(flatStats: StatBlock(maxHealth: 0, attack: 7, armor: 0, critChance: 0.04, critMultiplier: 0, speed: 1),
                                                   onHitStatuses: [StatusApplication(kind: .poison, stacks: 4)],
                                                   statusPotency: [StatusKind.poison.rawValue: 2])))
        list.append(WeaponDef(id: "w_glacial_maul", name: "Glacial Maul", rarity: .rare, school: .frost,
                              flavor: "Each blow numbs the soul.",
                              modifiers: Modifiers(flatStats: StatBlock(maxHealth: 8, attack: 10, armor: 2, critChance: 0.03, critMultiplier: 0, speed: -1),
                                                   onHitStatuses: [StatusApplication(kind: .freeze, stacks: 2)])))
        list.append(WeaponDef(id: "w_vampiric_sabre", name: "Vampiric Sabre", rarity: .rare, school: .physical,
                              flavor: "It drinks what it spills.",
                              modifiers: Modifiers(flatStats: StatBlock(maxHealth: 0, attack: 8, armor: 0, critChance: 0.08, critMultiplier: 0.15, speed: 1),
                                                   lifestealPercent: 0.22)))
        list.append(WeaponDef(id: "w_arcane_scepter", name: "Arcane Scepter", rarity: .epic, school: .arcane,
                              flavor: "Reality bends around its tip.",
                              modifiers: Modifiers(flatStats: StatBlock(maxHealth: 0, attack: 11, armor: 0, critChance: 0.14, critMultiplier: 0.3, speed: 1),
                                                   onCritStatuses: [StatusApplication(kind: .weaken, stacks: 2)],
                                                   schoolAffinity: [DamageSchool.arcane.rawValue: 0.25])))
        list.append(WeaponDef(id: "w_executioner", name: "Executioner's Edge", rarity: .epic, school: .physical,
                              flavor: "Mercy is a foreign word.",
                              modifiers: Modifiers(flatStats: StatBlock(maxHealth: 6, attack: 12, armor: 1, critChance: 0.1, critMultiplier: 0.4, speed: 0),
                                                   executeThreshold: 0.2)))
        list.append(WeaponDef(id: "w_inferno_glaive", name: "Inferno Glaive", rarity: .epic, school: .fire,
                              flavor: "A crescent of living flame.",
                              modifiers: Modifiers(flatStats: StatBlock(maxHealth: 0, attack: 12, armor: 0, critChance: 0.07, critMultiplier: 0.1, speed: 1),
                                                   onHitStatuses: [StatusApplication(kind: .burn, stacks: 4)],
                                                   statusPotency: [StatusKind.burn.rawValue: 2],
                                                   statusDamageBonus: 0.3)))
        list.append(WeaponDef(id: "w_soulrender", name: "Soulrender", rarity: .legendary, school: .arcane,
                              flavor: "Forged from a hundred fallen heroes.",
                              modifiers: Modifiers(flatStats: StatBlock(maxHealth: 12, attack: 14, armor: 2, critChance: 0.16, critMultiplier: 0.5, speed: 2),
                                                   onHitStatuses: [StatusApplication(kind: .bleed, stacks: 3)],
                                                   lifestealPercent: 0.18, extraStrikes: 1, onKillHeal: 6)))
        list.append(WeaponDef(id: "w_world_ender", name: "Worldember Greatsword", rarity: .legendary, school: .fire,
                              flavor: "It remembers the first fire.",
                              modifiers: Modifiers(flatStats: StatBlock(maxHealth: 20, attack: 16, armor: 3, critChance: 0.1, critMultiplier: 0.4, speed: 0),
                                                   onHitStatuses: [StatusApplication(kind: .burn, stacks: 5)],
                                                   statusPotency: [StatusKind.burn.rawValue: 3],
                                                   statusDamageBonus: 0.4)))
        return list
    }()
}
