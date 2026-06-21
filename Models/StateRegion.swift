import Foundation

struct NormalizedPoint: Codable, Hashable {
    let x: Double
    let y: Double
}

struct StateRegion: Codable, Identifiable, Hashable {
    let id: String
    let name: String
    let mapAnchor: NormalizedPoint
}
