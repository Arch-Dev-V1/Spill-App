//
//  Endpoint.swift
//  Spill App
//
//  Created by Ashutosh Bhatt on 25/11/26.
//
import Foundation

enum HTTPMethod: String {
    case get = "GET"
    case post = "POST"
}

enum Path {
    case transcription
    case responses
}

extension Path {
    var path: String {
        switch self {
        case .transcription:
            return "/audio/transcriptions"
        case .responses:
            return "/responses"
        }
    }
}
protocol Endpoint {
    associatedtype Response: Decodable
    associatedtype RequestBody: Encodable
    
    var method: HTTPMethod { get }
    var path: Path { get }
    var headers: [String: String] { get }
    var requestBody: RequestBody? { get }
    var queryParameters: [String: String] { get }
    
    func createURLRequest(baseURLString: String) throws -> URLRequest
}

extension Endpoint {
    func createURLRequest(baseURLString: String) throws -> URLRequest {
        guard var baseURL = URL(string: baseURLString) else {
            throw URLError(.badURL)
        }
        baseURL = baseURL.appendingPathComponent(path.path)
        
        guard var urlComponents = URLComponents(url: baseURL, resolvingAgainstBaseURL: true) else { throw URLError(.badURL) }
        
        if !queryParameters.isEmpty {
            urlComponents.queryItems = queryParameters.map({ (key: String, value: String) in
                URLQueryItem(name: key, value: value)
            })
        }
        
        guard let url = urlComponents.url else { throw URLError(.badURL) }
        
        var request = URLRequest(url: url)
        request.httpMethod = method.rawValue
        
        headers.forEach {
            request.setValue($0.value, forHTTPHeaderField: $0.key)
        }
        if let body = requestBody {
            let contentType = headers["Content-Type"]
            
            if let multipart = body as? MultipartFormData {
                request.httpBody = multipart.finalize()
            }
            else if contentType == "application/x-www-form-urlencoded" {
                
            } else {
                request.httpBody = try JSONEncoder().encode(body)
            }
        }
        return request
    }
}
