import Foundation

enum NetworkError: Error, Equatable {
    case missingAPIKey
    case invalidURL
    case invalidResponse
    case noConnection
    case timeout
    case cancelled
    case unauthorized
    case rateLimited
    /// NewsAPI's free plan only allows the first 100 results of a query.
    case maximumResultsReached
    case server(statusCode: Int, message: String?)
    case decoding
    case unknown

    init(urlError: URLError) {
        switch urlError.code {
        case .notConnectedToInternet, .networkConnectionLost, .dataNotAllowed:
            self = .noConnection
        case .timedOut:
            self = .timeout
        case .cancelled:
            self = .cancelled
        default:
            self = .unknown
        }
    }

    /// Maps NewsAPI error codes: https://newsapi.org/docs/errors
    init(statusCode: Int, apiCode: String?, message: String?) {
        switch apiCode {
        case "apiKeyMissing", "apiKeyInvalid", "apiKeyDisabled":
            self = .unauthorized
        case "rateLimited", "apiKeyExhausted":
            self = .rateLimited
        case "maximumResultsReached":
            self = .maximumResultsReached
        default:
            switch statusCode {
            case 401: self = .unauthorized
            case 429: self = .rateLimited
            default: self = .server(statusCode: statusCode, message: message)
            }
        }
    }

    var userMessage: String {
        switch self {
        case .missingAPIKey:
            "The NewsAPI key is missing. Add it to Config/Secrets.xcconfig."
        case .unauthorized:
            "Your NewsAPI key is invalid or disabled."
        case .noConnection:
            "No internet connection. Check your network and try again."
        case .timeout:
            "The request timed out. Please try again."
        case .rateLimited:
            "Too many requests. Please wait a moment and try again."
        case .maximumResultsReached:
            "You've reached the maximum number of results."
        case let .server(_, message):
            message ?? "The server returned an error. Please try again later."
        case .invalidURL, .invalidResponse, .decoding, .cancelled, .unknown:
            "Something went wrong. Please try again."
        }
    }

    static func message(for error: Error) -> String {
        (error as? NetworkError ?? .unknown).userMessage
    }
}
