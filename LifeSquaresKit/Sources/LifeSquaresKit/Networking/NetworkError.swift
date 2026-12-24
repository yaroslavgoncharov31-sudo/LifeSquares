import Foundation

public enum NetworkError: Error {
    case invalidURL
    case transport(URLError)
    case invalidResponse
    case badStatus(Int)
    case decoding(any Error)
}
