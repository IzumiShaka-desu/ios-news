import Foundation

/// Composition root: shared services that routers pass down when they build the next module.
struct AppDependencies {
    let apiClient: APIClientProtocol

    static func live() -> AppDependencies {
        let apiKey = Bundle.main.object(forInfoDictionaryKey: "NewsAPIKey") as? String ?? ""
        return AppDependencies(apiClient: APIClient(apiKey: apiKey))
    }
}
