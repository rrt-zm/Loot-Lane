import Foundation

enum PotionContent {
    static let all: [PotionDef] = chunkA + chunkB

    private static let chunkA: [PotionDef] = [
        PotionDef(id: "p_heal", name: PotionKind.heal.title, rarity: .common, kind: .heal, magnitude: 28,
                  flavor: "A bitter red that knits the flesh."),
        PotionDef(id: "p_greater_heal", name: PotionKind.greaterHeal.title, rarity: .rare, kind: .greaterHeal, magnitude: 60,
                  flavor: "Distilled from the moon-lily."),
        PotionDef(id: "p_cleanse", name: PotionKind.cleanse.title, rarity: .uncommon, kind: .cleanse, magnitude: 0,
                  flavor: "Washes the wounds and the curses."),
        PotionDef(id: "p_rage", name: PotionKind.rage.title, rarity: .uncommon, kind: .rage, magnitude: 3,
                  flavor: "Drink deep and forget fear."),
        PotionDef(id: "p_ironskin", name: PotionKind.ironskin.title, rarity: .uncommon, kind: .ironskin, magnitude: 3,
                  flavor: "Skin like tempered plate.")
    ]

    private static let chunkB: [PotionDef] = [
        PotionDef(id: "p_swiftness", name: PotionKind.swiftness.title, rarity: .uncommon, kind: .swiftness, magnitude: 4,
                  flavor: "The world slows to a crawl."),
        PotionDef(id: "p_fortune", name: PotionKind.fortune.title, rarity: .rare, kind: .fortune, magnitude: 40,
                  flavor: "Coins seem to find your purse."),
        PotionDef(id: "p_ember", name: PotionKind.emberFlask.title, rarity: .rare, kind: .emberFlask, magnitude: 4,
                  flavor: "Hurl it and watch them roast."),
        PotionDef(id: "p_venom", name: PotionKind.venomFlask.title, rarity: .rare, kind: .venomFlask, magnitude: 5,
                  flavor: "A glass full of writhing death.")
    ]
}
