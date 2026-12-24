internal import Foundation
internal import Synchronization

/// Answers requests instead of the real network.
final class URLProtocolStub: URLProtocol {

    typealias Handler = @Sendable (URLRequest) throws -> (URLResponse, Data)

    private static let handler = Mutex<Handler?>(nil)

    static func makeSession(handler newHandler: @escaping Handler) -> URLSession {
        handler.withLock { $0 = newHandler }
        let configuration = URLSessionConfiguration.ephemeral
        configuration.protocolClasses = [URLProtocolStub.self]
        return URLSession(configuration: configuration)
    }

    override class func canInit(with request: URLRequest) -> Bool { true }
    override class func canonicalRequest(for request: URLRequest) -> URLRequest { request }

    override func startLoading() {
        do {
            guard let handler = Self.handler.withLock({ $0 }) else { throw URLError(.unknown) }
            let (response, data) = try handler(request)
            client?.urlProtocol(self, didReceive: response, cacheStoragePolicy: .notAllowed)
            client?.urlProtocol(self, didLoad: data)
            client?.urlProtocolDidFinishLoading(self)
        } catch {
            client?.urlProtocol(self, didFailWithError: error)
        }
    }

    override func stopLoading() {}
}
