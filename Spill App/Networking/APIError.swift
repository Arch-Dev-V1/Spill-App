//
//  APIError.swift
//  Spill App
//
//  Created by Ashutosh Bhatt on 25/11/26.
//

import Foundation

enum APIError: LocalizedError {
    case transport(URLError)
    case invalidResponse
    case httpError(statusCode: Int, body: Data)
    case decoding
}

enum CommonErrorMapper: LocalizedError {
    case networkUnavailable
    case requestTimedOut
    case rateLimited
    case serviceUnavailable
    case badRequest
    case badURL
    case unknown
    
    var errorDescription: String? {
        switch self {
            
        case .networkUnavailable:
            return "Network Unavailable"
        case .requestTimedOut:
            return "Request Timed Out"
        case .rateLimited:
            return "Rate Limited"
        case .serviceUnavailable:
            return "Service Unavailable"
        case .badRequest:
            return "Bad Request"
        case .badURL:
            return "Bad URL"
        case .unknown:
            return "Unknown error"
        }
    }
    static func map(error: APIError) -> CommonErrorMapper {
        switch error {
        case .transport(let uRLError):
            
            switch uRLError.code {
            case .notConnectedToInternet,
                    .networkConnectionLost,
                    .cannotConnectToHost,
                    .cannotFindHost,
                    .dnsLookupFailed:
                return .networkUnavailable
                
            case .badURL:
                return .badURL
                
            case .timedOut:
                return .requestTimedOut
            default:
                return .unknown
                
            }
        case .httpError(let statusCode, let body):
            switch statusCode {
            case 429:
                return .rateLimited
            case 500..<600:
                return .serviceUnavailable
            case 400:
                return .badRequest
            default:
                return .unknown
            }
        default:
            return .unknown
        }
    }
}
