//
//  OpenAITranscriptionService.swift
//  Spill App
//
//  Created by Ashutosh Bhatt on 20/11/26.
//

import Foundation

struct TranscriptionServiceEndpoint: Endpoint {    
    let requestBody: RequestBody?
    
    typealias Response = TranscriptionResponse
    
    typealias RequestBody = MultipartFormData
    
    let method: HTTPMethod
    
    let path: Path
    
    let headers: [String : String]
    
    let queryParameters: [String : String]
}

final class OpenAITranscriptionService: AudioTranscriptionServiceRepository {
    private let apiKey: String = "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"
    private let apiClient: APIClient
    
    init(apiClient: APIClient) {
        self.apiClient = apiClient
    }
    
    func transcribe(fileURL: URL) async throws -> String {
        guard let audioData = try? Data(contentsOf: fileURL) else {
            throw TranscriptionError.fileReadFailed
        }
        
        var multipartFormRequestData = MultipartFormData()
        multipartFormRequestData.addTextField(named: "model", value: "gpt-transcribe")
        multipartFormRequestData.addFileField(
            named: "file",
            fileName: fileURL.lastPathComponent,
            mimeType: "audio/m4a",
            data: audioData
        )
        let headers = [
            "Authorization":"Bearer \(apiKey)",
            "Content-Type": multipartFormRequestData.contentType
        ]

        let endpoint = TranscriptionServiceEndpoint(requestBody: multipartFormRequestData, method: HTTPMethod.post, path: .transcription, headers: headers, queryParameters: [:])
        
        do {
            let result = try await self.apiClient.executeRequest(endpoint)
            return result.text
            
        } catch let error as APIError {
            switch error {
            case .transport(_):
                let error = CommonErrorMapper.map(error: error)
                throw TranscriptionError.error(message: error.errorDescription ?? "Please try later")
                
            case .invalidResponse, .decoding:
                throw TranscriptionError.error(message: "Transcription failed")
                
            case .httpError(_, let body):
                let errorDetail = try JSONDecoder().decode(OpenAITranscriptionErrorResponse.self, from: body)
                
                if !errorDetail.error.message.isEmpty {
                    throw TranscriptionError.error(message: errorDetail.error.message)
                }
                let err = CommonErrorMapper.map(error: error)
                throw TranscriptionError.error(message: err.errorDescription ?? "Please try later")

            }
        }
    }
    
    private func createMultipartBody(
        boundary: String,
        model: String,
        fileName: String,
        mimeType: String,
        fileData: Data
    ) -> Data {
        var body = Data()
        let lineBreak = "\r\n"
        
        //Model Field
        body.append("--\(boundary)\(lineBreak)")
        body.append("Content-Disposition: form-data;name=\"model\"\(lineBreak)\(lineBreak)")
        body.append("\(model)\(lineBreak)")
        
        // Audio File Field
        body.append("--\(boundary)\(lineBreak)")
        body.append("Content-Disposition: form-data; name=\"file\"; filename=\"\(fileName)\"\(lineBreak)")
        body.append("Content-Type: \(mimeType)\(lineBreak)\(lineBreak)")
        body.append(fileData)
        body.append(lineBreak)
        
        // 3. Closing boundary
        body.append("--\(boundary)--\(lineBreak)")
        return body
    }
}

extension Data {
    mutating func append(_ string: String) {
        if let data = string.data(using: .utf8) {
            append(data)
        }
    }
}
