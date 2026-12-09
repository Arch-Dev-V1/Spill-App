//
//  MockAudioTranscriptionUseCase.swift
//  SpillApp
//
//  Created by Ashutosh Bhatt on 09/12/26.
//

import Foundation
struct MockAudioTranscriptionUseCase: AudioTranscriptionUseCase {
    func execute(fileURL: URL) async throws -> String {
        "This is a mock transcription for UI testing."
    }
}
