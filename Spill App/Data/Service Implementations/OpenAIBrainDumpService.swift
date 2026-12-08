//
//  OpenAIBrainDumService.swift
//  Spill App
//
//  Created by Ashutosh Bhatt on 20/11/26.
//

import Foundation
struct BrainDumpServiceEndpoint: Endpoint {
    
    typealias Response = ResponsesAPIResult
    
    typealias RequestBody = ResponsesRequest
    let requestBody: RequestBody?

    let method: HTTPMethod = .post
    
    let path: Path = .responses
    
    let headers: [String : String]
    
    let queryParameters: [String : String]
    
    
}
final class OpenAIBrainDumpService: BrainDumpServiceRepository {
    private let apiKey: String = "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"
    private let apiClient: APIClient
    
    init(apiClient: APIClient) {
        self.apiClient = apiClient
    }

    func organize(from text: String) async throws -> [OrganizerItems] {
        let currentDate = ISO8601DateFormatter().string(from: Date.now)
        
        let payload = ResponsesRequest(model: "gpt-6-luna", reasoning: .init(effort: "low"), instructions: Self.systemInstructions, input: "Current date: \(currentDate)\n\nBrain dump:\n\n\(text)", text: .init(format: .brainDumpSchema), maxOutputTokens: 2000, store: false)

        let headers = [
            "Authorization": "Bearer \(apiKey)",
            "Content-Type": "application/json"
        ]
        
        let endpoint = BrainDumpServiceEndpoint(requestBody: payload, headers: headers, queryParameters: [:])
        do {
            let result = try await apiClient.executeRequest(endpoint)
            guard let jsonText = result.output
                .flatMap({ $0.content ?? [] })
                .first(where: { $0.type == "output_text" })?.text,
                  let jsonData = jsonText.data(using: .utf8) else {
                throw BrainDumpAIError.emptyOutput
            }
            
            let organizedWrapper = try JSONDecoder().decode(BrainDumpResponseWrapper.self, from: jsonData)
            let items = organizedWrapper.items.compactMap { item in
                item.toDTO()
            }
            return items
            
        } catch let error as APIError {
            switch error {
            case .transport(_):
                let error = CommonErrorMapper.map(error: error)
                throw BrainDumpAIError.error(message: error.errorDescription ?? "Please try later")
                
            case .invalidResponse, .decoding:
                throw BrainDumpAIError.error(message: "Invalid response")
                
            case .httpError(_, let body):
                let errorDetail = try JSONDecoder().decode(OpenAITranscriptionErrorResponse.self, from: body)
                
                if !errorDetail.error.message.isEmpty {
                    throw BrainDumpAIError.error(message: errorDetail.error.message)
                }
                let err = CommonErrorMapper.map(error: error)
                throw BrainDumpAIError.error(message: err.errorDescription ?? "Please try later")

            }
        }
    }
    
    private static let systemInstructions = """
        You are the AI organizer for a personal productivity app.
        The user provides a messy brain dump, which may contain multiple thoughts, actions, ideas, and reminders.
        Extract every useful item and organize it.

        Categories:
        - task: Something the user needs to do.
        - reminder: Something the user wants to remember.
        - event: Something scheduled at a particular time.
        - shopping: Something the user needs to buy.
        - idea: A creative idea or potential project.
        - note: Useful information without an immediate action.
        - follow_up: Contacting someone or following up.

        Rules:
        - Separate different items into individual entries.
        - Preserve the user's original meaning.
        - Do not invent information, dates, or times.
        - If a date is relative, use the provided current date.
        - If the date is ambiguous, leave it null.
        - Keep titles short and clear.
        - Keep notes concise.
        - Infer priority conservatively.
        - Do not create actual reminders or calendar events.
        - Return only information extracted from the brain dump.
        """
}

