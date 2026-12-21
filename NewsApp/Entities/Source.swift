import Foundation

struct Source: Decodable, Identifiable, Hashable, Sendable {
    let id: String
    let name: String
    let description: String?
    let url: String?
    let category: String?
    let language: String?
    let country: String?
}
