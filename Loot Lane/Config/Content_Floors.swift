import SwiftUI

enum FloorContent {
    static let all: [FloorDef] = {
        var list: [FloorDef] = []
        list.append(FloorDef(index: 1, name: "Crypt Threshold", theme: "crypt", paletteId: "crypt",
                             normalEnemyIds: ["e_skeleton", "e_giant_rat", "e_zombie", "e_bat"],
                             eliteEnemyIds: ["el_bonelord"], bossId: "b_gravewarden",
                             minRooms: 7, maxRooms: 9, flavor: "Where every descent begins."))
        list.append(FloorDef(index: 2, name: "Drowned Catacombs", theme: "water", paletteId: "water",
                             normalEnemyIds: ["e_zombie", "e_bat", "e_drowned", "e_cultist"],
                             eliteEnemyIds: ["el_bonelord", "el_tidecaller"], bossId: "b_leviathan",
                             minRooms: 8, maxRooms: 10, flavor: "Black water laps at the stone."))
        list.append(FloorDef(index: 3, name: "Ember Warrens", theme: "fire", paletteId: "fire",
                             normalEnemyIds: ["e_bat", "e_drowned", "e_cultist", "e_imp", "e_golem"],
                             eliteEnemyIds: ["el_tidecaller", "el_emberknight"], bossId: "b_infernarch",
                             minRooms: 8, maxRooms: 11, flavor: "Heat shimmers off the warren walls."))
        list.append(FloorDef(index: 4, name: "Fungal Deep", theme: "poison", paletteId: "poison",
                             normalEnemyIds: ["e_imp", "e_golem", "e_spore", "e_cultist"],
                             eliteEnemyIds: ["el_emberknight", "el_myconid"], bossId: "b_rotmother",
                             minRooms: 9, maxRooms: 12, flavor: "The air itself wants you dead."))
        list.append(FloorDef(index: 5, name: "Frost Vault", theme: "frost", paletteId: "frost",
                             normalEnemyIds: ["e_golem", "e_spore", "e_wraith", "e_imp"],
                             eliteEnemyIds: ["el_myconid", "el_archon"], bossId: "b_glacierking",
                             minRooms: 9, maxRooms: 12, flavor: "Silence, cold, and ancient hoards."))
        list.append(FloorDef(index: 6, name: "Arcane Sanctum", theme: "arcane", paletteId: "arcane",
                             normalEnemyIds: ["e_wraith", "e_revenant", "e_golem", "e_spore"],
                             eliteEnemyIds: ["el_archon"], bossId: "b_archmage",
                             minRooms: 10, maxRooms: 13, flavor: "Geometry that should not exist."))
        list.append(FloorDef(index: 7, name: "Throne of Ash", theme: "throne", paletteId: "fire",
                             normalEnemyIds: ["e_revenant", "e_wraith"],
                             eliteEnemyIds: ["el_archon"], bossId: "b_ashsovereign",
                             minRooms: 10, maxRooms: 14, flavor: "The last lane. The final crown."))
        return list
    }()

    static func palette(for id: String) -> DungeonPalette {
        switch id {
        case "water": return DungeonPalette(abyss: Color(hex: "06121A"), dusk: Color(hex: "0E2230"), panel: Color(hex: "14323F"), panelEdge: Color(hex: "2A5566"), torch: Color(hex: "6BC6E8"), ember: Color(hex: "3B9AC4"), arcane: Color(hex: "5FB0C4"), parchment: Color(hex: "D6E6E8"), ink: Color(hex: "040C12"), mist: Color(hex: "5C8C9C"))
        case "fire": return DungeonPalette(abyss: Color(hex: "160806"), dusk: Color(hex: "2A0F0A"), panel: Color(hex: "3A1610"), panelEdge: Color(hex: "5E2418"), torch: Color(hex: "F2B33D"), ember: Color(hex: "E0563B"), arcane: Color(hex: "E08B3B"), parchment: Color(hex: "F0D9B0"), ink: Color(hex: "0E0402"), mist: Color(hex: "9C6C5C"))
        case "poison": return DungeonPalette(abyss: Color(hex: "0A140A"), dusk: Color(hex: "112011"), panel: Color(hex: "183018"), panelEdge: Color(hex: "2E4E2E"), torch: Color(hex: "B7E03B"), ember: Color(hex: "7ED957"), arcane: Color(hex: "5FCF80"), parchment: Color(hex: "DCEAC0"), ink: Color(hex: "060C06"), mist: Color(hex: "6C9C6C"))
        case "frost": return DungeonPalette(abyss: Color(hex: "0A1018"), dusk: Color(hex: "131E2C"), panel: Color(hex: "1C2C3E"), panelEdge: Color(hex: "344C66"), torch: Color(hex: "9BD8F0"), ember: Color(hex: "6BC6E8"), arcane: Color(hex: "8EC6F0"), parchment: Color(hex: "DCE8F0"), ink: Color(hex: "05080C"), mist: Color(hex: "6C8CAC"))
        case "arcane": return DungeonPalette(abyss: Color(hex: "100A1A"), dusk: Color(hex: "1B1230"), panel: Color(hex: "271845"), panelEdge: Color(hex: "452C6E"), torch: Color(hex: "C58BF0"), ember: Color(hex: "9B6DE0"), arcane: Color(hex: "B58BF0"), parchment: Color(hex: "E4D9F0"), ink: Color(hex: "08040E"), mist: Color(hex: "8C6CAC"))
        default: return DungeonPalette.standard
        }
    }
}
