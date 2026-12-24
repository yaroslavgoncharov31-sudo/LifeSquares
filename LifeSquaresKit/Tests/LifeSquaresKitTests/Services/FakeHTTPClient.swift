internal import Synchronization
@testable internal import LifeSquaresKit

final class FakeHTTPClient: HTTPClient {
    private let responses: [String: Result<[HolidayDTO], any Error>]
    private let paths = Mutex<[String]>([])

    var requestedPaths: [String] { paths.withLock { $0 } }

    init(_ responses: [String: Result<[HolidayDTO], any Error>] = [:]) {
        self.responses = responses
    }

    func send<Response>(_ request: Request<Response>) async throws -> Response {
        paths.withLock { $0.append(request.path) }
        guard let result = responses[request.path] else { throw NetworkError.badStatus(404) }
        return try result.get() as! Response
    }
}
