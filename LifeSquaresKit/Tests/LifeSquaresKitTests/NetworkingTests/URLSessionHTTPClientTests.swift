import Testing
internal import LifeSquaresKit
internal import Foundation

// Serialized because URLProtocolStub keeps one handler for all tests.
@Suite(.serialized)
struct URLSessionHTTPClientTests {

    private struct Item: Codable, Equatable {
        let name: String
    }

    private let baseURL = URL(string: "https://example.test/api/v3")!
    private let request = Request<[Item]>(path: "items/PL")

    private func makeClient(status: Int = 200, body: String = "[]") -> URLSessionHTTPClient {
        let session = URLProtocolStub.makeSession { request in
            let response = HTTPURLResponse(url: request.url!, statusCode: status, httpVersion: nil, headerFields: nil)!
            return (response, Data(body.utf8))
        }
        return URLSessionHTTPClient(baseURL: baseURL, session: session)
    }

    private func makeClient(failingWith code: URLError.Code) -> URLSessionHTTPClient {
        let session = URLProtocolStub.makeSession { _ in throw URLError(code) }
        return URLSessionHTTPClient(baseURL: baseURL, session: session)
    }

    @Test func success_returnsDecodedResponse() async throws {
        let client = makeClient(body: #"[{"name":"New Year"}]"#)
        #expect(try await client.send(request) == [Item(name: "New Year")])
    }

    @Test func url_isBuiltFromBasePathAndQuery() async throws {
        let session = URLProtocolStub.makeSession { request in
            let response = HTTPURLResponse(url: request.url!, statusCode: 200, httpVersion: nil, headerFields: nil)!
            let body = try JSONEncoder().encode(Item(name: request.url!.absoluteString))
            return (response, body)
        }
        let client = URLSessionHTTPClient(baseURL: baseURL, session: session)
        let request = Request<Item>(path: "items/PL", query: [URLQueryItem(name: "year", value: "2026")])

        let result = try await client.send(request)
        #expect(result.name == "https://example.test/api/v3/items/PL?year=2026")
    }

    @Test(arguments: [404, 500]) func badStatus_throwsStatusCode(status: Int) async {
        let client = makeClient(status: status)
        await #expect {
            try await client.send(request)
        } throws: { error in
            guard case NetworkError.badStatus(status) = error else { return false }
            return true
        }
    }

    @Test func brokenJSON_throwsDecoding() async {
        let client = makeClient(body: "not a json")
        await #expect {
            try await client.send(request)
        } throws: { error in
            guard case NetworkError.decoding = error else { return false }
            return true
        }
    }

    @Test func noConnection_throwsTransport() async {
        let client = makeClient(failingWith: .notConnectedToInternet)
        await #expect {
            try await client.send(request)
        } throws: { error in
            guard case NetworkError.transport(let urlError) = error else { return false }
            return urlError.code == .notConnectedToInternet
        }
    }

    @Test func cancelledRequest_throwsCancellationError() async {
        let client = makeClient(failingWith: .cancelled)
        await #expect(throws: CancellationError.self) {
            try await client.send(request)
        }
    }
}
