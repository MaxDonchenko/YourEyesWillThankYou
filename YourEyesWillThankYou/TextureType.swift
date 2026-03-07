import Foundation

enum TextureType: Int, CaseIterable {
    case paper = 0
    case burlap = 1
    case filmGrain = 2
    case space = 3
    case eyelash = 4

    var name: String {
        switch self {
        case .paper: return "Paper"
        case .burlap: return "Burlap"
        case .filmGrain: return "Film Grain"
        case .space: return "Space"
        case .eyelash: return "Eyelash"
        }
    }
}

enum Intensity: Int, CaseIterable {
    case light = 0
    case medium = 1
    case heavy = 2

    var name: String {
        switch self {
        case .light: return "Light"
        case .medium: return "Medium"
        case .heavy: return "Heavy"
        }
    }

    var alphaMultiplier: Double {
        switch self {
        case .light: return 1.0
        case .medium: return 2.0
        case .heavy: return 3.5
        }
    }
}
