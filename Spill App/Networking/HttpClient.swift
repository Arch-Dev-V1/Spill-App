//
//  HttpClient.swift
//  Spill App
//
//  Created by Ashutosh Bhatt on 25/11/26.
//

import Foundation

protocol APIClient {
    var api_key: String { get }
    func executeRequest<E: Endpoint>(_ endpoint: E) async throws -> E.Response
}

extension APIClient {
    var api_key: String {
        guard let key = Bundle.main.object(forInfoDictionaryKey: "OPENAI_API_KEY") as? String,
              !key.isEmpty else {
            fatalError("Missing OPENAI_API_KEY in Secrets.xcconfig")
        }
        return key
    }
}

struct HttpClient: APIClient {
    private let baseURLString: String
    private let session: URLSession
    
    init(baseURLString: String = "https://api.openai.com/v1", session: URLSession = .shared) {
        self.baseURLString = baseURLString
        self.session = session
    }
    
    func executeRequest<E: Endpoint>(_ endpoint: E) async throws -> E.Response {
        do {
            let request = try endpoint.createURLRequest(baseURLString: baseURLString)
            let (data, response) = try await session.data(for: request)
            
            guard let response = response as? HTTPURLResponse else {
                throw APIError.invalidResponse
            }
            guard (200..<300).contains(response.statusCode) else {
                throw APIError.httpError(statusCode: response.statusCode, body: data)
            }
            do {
                return try JSONDecoder().decode(E.Response.self, from: data)
            } catch {
                throw APIError.decoding
            }
        } catch let error as URLError {
            throw APIError.transport(error)
        }
    }
}

//"error": {
//    "message": "Could not parse multipart form",
//    "type": "invalid_request_error",
//    "param": null,
//    "code": null
//}
