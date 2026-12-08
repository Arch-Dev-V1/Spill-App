//
//  AudioTranscriptionUseCase.swift
//  Spill App
//
//  Created by Ashutosh Bhatt on 26/11/26.
//

import Foundation

protocol AudioTranscriptionUseCase {
    func execute(fileURL: URL)async throws -> String
}

struct OpenAIAudioTranscriptionUseCase: AudioTranscriptionUseCase {
    private let repository: AudioTranscriptionServiceRepository
    
    init(repository: AudioTranscriptionServiceRepository) {
        self.repository = repository
    }
    
    func execute(fileURL: URL) async throws -> String {
        return try await repository.transcribe(fileURL: fileURL)
    }
}
