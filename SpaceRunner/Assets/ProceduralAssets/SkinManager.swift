import SceneKit
import UIKit

// MARK: - Skin Rarity

enum SkinRarity: String, Codable, CaseIterable {
    case common
    case rare
    case epic
    case legendary
}

// MARK: - CodableColor

/// A simple Codable wrapper for UIColor using RGBA components.
struct CodableColor: Codable, Equatable {
    let red: CGFloat
    let green: CGFloat
    let blue: CGFloat
    let alpha: CGFloat

    init(_ color: UIColor) {
        var r: CGFloat = 0; var g: CGFloat = 0; var b: CGFloat = 0; var a: CGFloat = 0
        color.getRed(&r, green: &g, blue: &b, alpha: &a)
        self.red = r
        self.green = g
        self.blue = b
        self.alpha = a
    }

    init(red: CGFloat, green: CGFloat, blue: CGFloat, alpha: CGFloat = 1.0) {
        self.red = red
        self.green = green
        self.blue = blue
        self.alpha = alpha
    }

    var uiColor: UIColor {
        return UIColor(red: red, green: green, blue: blue, alpha: alpha)
    }
}

// MARK: - SkinDefinition

struct SkinDefinition: Identifiable, Codable {
    let id: String
    let name: String
    let description: String
    let primaryColor: CodableColor
    let accentColor: CodableColor
    let price: Int           // Price in coins (0 = free)
    let premiumPrice: Int    // Price in gems (0 = not available for gems)
    let isVIPExclusive: Bool
    let rarity: SkinRarity
}

// MARK: - SkinManager

/// Singleton that manages character skins, their definitions, and color lookups.
final class SkinManager {

    static let shared = SkinManager()

    // MARK: - Predefined Skins

    let allSkins: [SkinDefinition] = [
        SkinDefinition(
            id: "default",
            name: "Astronaut",
            description: "Standard issue space suit with cyan accents.",
            primaryColor: CodableColor(red: 0.0, green: 0.85, blue: 1.0),
            accentColor: CodableColor(red: 0.0, green: 0.6, blue: 0.8),
            price: 0,
            premiumPrice: 0,
            isVIPExclusive: false,
            rarity: .common
        ),
        SkinDefinition(
            id: "fire",
            name: "Inferno",
            description: "Blazing orange and red suit. Feel the heat.",
            primaryColor: CodableColor(red: 1.0, green: 0.4, blue: 0.0),
            accentColor: CodableColor(red: 1.0, green: 0.15, blue: 0.0),
            price: 500,
            premiumPrice: 0,
            isVIPExclusive: false,
            rarity: .common
        ),
        SkinDefinition(
            id: "toxic",
            name: "Toxic",
            description: "Radioactive green. Handle with care.",
            primaryColor: CodableColor(red: 0.0, green: 1.0, blue: 0.3),
            accentColor: CodableColor(red: 0.2, green: 0.8, blue: 0.0),
            price: 750,
            premiumPrice: 0,
            isVIPExclusive: false,
            rarity: .common
        ),
        SkinDefinition(
            id: "phantom",
            name: "Phantom",
            description: "Semi-transparent purple ghost suit. Now you see me...",
            primaryColor: CodableColor(red: 0.6, green: 0.0, blue: 0.9),
            accentColor: CodableColor(red: 0.4, green: 0.0, blue: 0.7),
            price: 0,
            premiumPrice: 5,
            isVIPExclusive: false,
            rarity: .rare
        ),
        SkinDefinition(
            id: "gold",
            name: "Gold Standard",
            description: "Pure metallic gold. A true champion's suit.",
            primaryColor: CodableColor(red: 1.0, green: 0.84, blue: 0.0),
            accentColor: CodableColor(red: 0.85, green: 0.65, blue: 0.0),
            price: 2000,
            premiumPrice: 0,
            isVIPExclusive: false,
            rarity: .epic
        ),
        SkinDefinition(
            id: "neon_pink",
            name: "Neon Pink",
            description: "Hot pink neon glow. Light up the corridor.",
            primaryColor: CodableColor(red: 1.0, green: 0.0, blue: 0.6),
            accentColor: CodableColor(red: 1.0, green: 0.2, blue: 0.8),
            price: 0,
            premiumPrice: 10,
            isVIPExclusive: false,
            rarity: .epic
        ),
        SkinDefinition(
            id: "crystal",
            name: "Crystal",
            description: "Legendary VIP crystalline suit with prismatic reflections.",
            primaryColor: CodableColor(red: 0.9, green: 0.95, blue: 1.0),
            accentColor: CodableColor(red: 0.7, green: 0.85, blue: 1.0),
            price: 0,
            premiumPrice: 0,
            isVIPExclusive: true,
            rarity: .legendary
        ),
        SkinDefinition(
            id: "shadow",
            name: "Shadow",
            description: "Dark as the void between stars.",
            primaryColor: CodableColor(red: 0.2, green: 0.2, blue: 0.25),
            accentColor: CodableColor(red: 0.1, green: 0.1, blue: 0.15),
            price: 1500,
            premiumPrice: 0,
            isVIPExclusive: false,
            rarity: .rare
        )
    ]

    private init() {}

    // MARK: - Color Lookup

    /// Returns the primary and accent UIColors for the given skin id.
    /// Falls back to the default skin if id is not found.
    func colorForSkin(id: String) -> (primary: UIColor, accent: UIColor) {
        guard let skin = allSkins.first(where: { $0.id == id }) else {
            let def = allSkins[0]
            return (def.primaryColor.uiColor, def.accentColor.uiColor)
        }
        return (skin.primaryColor.uiColor, skin.accentColor.uiColor)
    }

    /// Returns the SkinDefinition for a given id, or nil if not found.
    func skin(forId id: String) -> SkinDefinition? {
        return allSkins.first { $0.id == id }
    }

    // MARK: - Preview Builder

    /// Builds a character node with the given skin for shop/preview display.
    /// The character is slightly rotated for a 3/4 view.
    func buildSkinPreview(id: String) -> SCNNode {
        let character = CharacterBuilder().buildCharacter(skinId: id)
        character.name = "skinPreview_\(id)"

        // Slight rotation for display
        character.eulerAngles = SCNVector3(0, Float.pi * 0.15, 0)

        return character
    }

    // MARK: - Utility

    /// Returns skins filtered by rarity.
    func skins(ofRarity rarity: SkinRarity) -> [SkinDefinition] {
        return allSkins.filter { $0.rarity == rarity }
    }

    /// Returns skins available for coin purchase.
    func skinsForCoinPurchase() -> [SkinDefinition] {
        return allSkins.filter { $0.price > 0 }
    }

    /// Returns skins available for gem purchase.
    func skinsForGemPurchase() -> [SkinDefinition] {
        return allSkins.filter { $0.premiumPrice > 0 }
    }

    /// Returns VIP-exclusive skins.
    func vipExclusiveSkins() -> [SkinDefinition] {
        return allSkins.filter { $0.isVIPExclusive }
    }
}
