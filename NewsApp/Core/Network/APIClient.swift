import Foundation

protocol APIClientProtocol {
    func send<T: Decodable>(_ endpoint: NewsEndpoint) async throws -> T
}

final class APIClient: APIClientProtocol {
    private let baseURL = "https://newsapi.org"
    private let apiKey: String
    private let session: URLSession
    private let decoder = JSONDecoder()

    init(apiKey: String, session: URLSession = .shared) {
        self.apiKey = apiKey
        self.session = session
    }

    func send<T: Decodable>(_ endpoint: NewsEndpoint) async throws -> T {
        guard !apiKey.isEmpty else { throw NetworkError.missingAPIKey }

        var components = URLComponents(string: baseURL + endpoint.path)
        components?.queryItems = endpoint.queryItems
        guard let url = components?.url else { throw NetworkError.invalidURL }

        var request = URLRequest(url: url)
        // Send the key in a header, not the query string, so it doesn't end up in logs.
        request.setValue(apiKey, forHTTPHeaderField: "X-Api-Key")

        let (data, response) = try await perform(request)

        guard let http = response as? HTTPURLResponse else { throw NetworkError.invalidResponse }
        guard (200..<300).contains(http.statusCode) else {
            let apiError = try? decoder.decode(NewsAPIErrorResponse.self, from: data)
            throw NetworkError(statusCode: http.statusCode, apiCode: apiError?.code, message: apiError?.message)
        }

        do {
            return try decoder.decode(T.self, from: data)
        } catch {
            throw NetworkError.decoding
        }
    }

    private func perform(_ request: URLRequest) async throws -> (Data, URLResponse) {
        do {
            return try await session.data(for: request)
        } catch let error as URLError {
            throw NetworkError(urlError: error)
        } catch is CancellationError {
            throw NetworkError.cancelled
        }
    }
}
