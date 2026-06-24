import Foundation
import Combine

/// Абстракция HTTP-клиента поверх Combine.
protocol HTTPClient {
    func get<T: Decodable>(_ url: URL, as type: T.Type) -> AnyPublisher<T, APIError>
}

final class URLSessionHTTPClient: HTTPClient {
    private let session: URLSession
    private let decoder: JSONDecoder

    init(session: URLSession = .shared) {
        self.session = session
        let decoder = JSONDecoder()
        decoder.dateDecodingStrategy = .iso8601
        self.decoder = decoder
    }

    func get<T: Decodable>(_ url: URL, as type: T.Type) -> AnyPublisher<T, APIError> {
        var request = URLRequest(url: url)
        request.httpMethod = "GET"
        request.setValue(APIConfig.authorization, forHTTPHeaderField: "Authorization")

        return session.dataTaskPublisher(for: request)
            .tryMap { data, response -> Data in
                guard let http = response as? HTTPURLResponse else { throw APIError.unknown }
                switch http.statusCode {
                case 200...299:
                    return data
                case 401:
                    throw APIError.unauthorized
                default:
                    throw APIError.server(statusCode: http.statusCode)
                }
            }
            .decode(type: T.self, decoder: decoder)
            .mapError(Self.mapError)
            .receive(on: DispatchQueue.main)
            .eraseToAnyPublisher()
    }

    // nonisolated: чистая функция, вызывается из фонового Combine-замыкания (не на main).
    private nonisolated static func mapError(_ error: Error) -> APIError {
        switch error {
        case let apiError as APIError:
            return apiError
        case is DecodingError:
            return .decoding
        case let urlError as URLError:
            switch urlError.code {
            case .notConnectedToInternet, .networkConnectionLost, .timedOut, .cannotConnectToHost:
                return .offline
            default:
                return .unknown
            }
        default:
            return .unknown
        }
    }
}
