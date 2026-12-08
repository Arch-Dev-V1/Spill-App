//
//  TranscriptionServiceTests.swift
//  Spill App
//
//  Created by Ashutosh Bhatt on 26/11/26.
//
import Foundation
import Testing
@testable import SpillApp

@MainActor
struct TranscriptionServiceTests {
    var audioURL: URL?
    
    init() {
        audioURL = getBundledAudioURL(fileName: "voice_note")!
    }
    @Test
    func urlRequestIsCorrect() {
        guard let audioData = try? Data(contentsOf: audioURL!) else {
            return
        }
        let apiKey = "API-KEY"
        let urlRequest = MockURLRequestCreator()
        
        let boundary = "Boundary-\(UUID().uuidString)"

        let headers = [
            "Authorization":"Bearer \(apiKey)",
            "Content-Type": "multipart/form-data;boundary=\(boundary)"
        ]
        
        var multipartFormRequestData = MultipartFormData()
        multipartFormRequestData.addTextField(named: "model", value: "gpt-transcribe")
        multipartFormRequestData.addFileField(
            named: "file",
            fileName: "voice_note",
            mimeType: "audio/m4a",
            data: audioData
        )
        let endpoint = TranscriptionServiceEndpoint(requestBody: multipartFormRequestData, method: HTTPMethod.post, path: .transcription, headers: headers, queryParameters: [:])

        do {
            let request = try urlRequest.createRequest(endpoint: endpoint)
            
            if let body = request.httpBody,
               let str = String(data: body, encoding: .utf8)
            {
                #expect(
                    str.contains("Content-Disposition: form-data; name=file; filename=voice_note")
                )
                #expect(
                    str.contains("Content-Disposition: form-data; name=model") &&
                    str.contains("gpt-transcribe")
                )
            }
        } catch {
            
        }
    }
    
    @Test
    func testTranscriptionComing_correct_url_provided() async throws {
        let client = HttpClient()
        let service = OpenAITranscriptionService(apiClient: client)
        let result = try await service.transcribe(fileURL: audioURL!)
        
        #expect(!result.isEmpty, "\(result)")
    }
    
    @Test
    func errorIsThrownWhenIncorrectURLIsGiven() async {
        guard let audioURL = URL(string: "kdkd") else { return  }
        let client = HttpClient()
        let service = OpenAITranscriptionService(apiClient: client)
        
        await #expect(throws: TranscriptionError.fileReadFailed) {
            try await service.transcribe(fileURL: audioURL)
        }
    }
    
    func getBundledAudioURL(fileName: String) -> URL? {
        return Bundle.main.url(forResource: fileName, withExtension: "m4a")
    }
}

struct MockURLRequestCreator {
    private let baseURLString: String = "https://api.openai.com/v1"
    
    func createRequest(endpoint: any SpillApp.Endpoint) throws -> URLRequest {
        guard var baseURL = URL(string: baseURLString) else {
            throw URLError(.badURL)
        }
        baseURL = baseURL.appendingPathComponent(endpoint.path.path)
        
        guard var urlComponents = URLComponents(url: baseURL, resolvingAgainstBaseURL: true) else { throw URLError(.badURL) }
        
        if !endpoint.queryParameters.isEmpty {
            urlComponents.queryItems = endpoint.queryParameters.map({ (key: String, value: String) in
                URLQueryItem(name: key, value: value)
            })
        }
        
        guard let url = urlComponents.url else { throw URLError(.badURL) }
        
        var request = URLRequest(url: url)
        request.httpMethod = endpoint.method.rawValue
        
        endpoint.headers.forEach {
            request.setValue($0.value, forHTTPHeaderField: $0.key)
        }
        if let body = endpoint.requestBody {
            let contentType = endpoint.headers["Content-Type"]
            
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
