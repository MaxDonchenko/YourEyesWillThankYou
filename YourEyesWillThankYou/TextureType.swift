import Foundation

enum TextureType: Int, CaseIterable {
    case paper = 0
    case burlap = 1
    case filmGrain = 2

    var name: String {
        switch self {
        case .paper: return "Paper"
        case .burlap: return "Burlap"
        case .filmGrain: return "Film Grain"
        }
    }
}
