//
//  TranscriptionServiceRepository.swift
//  Spill App
//
//  Created by Ashutosh Bhatt on 26/11/26.
//
import Foundation
enum TranscriptionError: Error, Equatable {
    case invalidResponse
    case error(message: String)
    case fileReadFailed
}
protocol AudioTranscriptionServiceRepository: Sendable {
    func transcribe(fileURL: URL) async throws -> String
}
