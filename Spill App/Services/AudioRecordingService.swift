//
//  AudioRecordingService.swift
//  Spill App
//
//  Created by Ashutosh Bhatt on 19/11/26.
//

import Foundation

enum AudioRecordingError: Error, LocalizedError {
    case permissionDenied
    case failedToStart(Error)
    
    var errorDescription: String? {
        switch self {
        case .permissionDenied:
            return "Microphone access was denied."
        case .failedToStart(let error):
            return "Recording Failed: \(error.localizedDescription)"
        }
    }
}

protocol AudioRecordingService {
    var isRecording: Bool { get async }
    var currentRecordingURL: URL? { get async }
    
    func requestPermission() async -> Bool
    func startRecording(to url: URL) async throws
    func stopRecording() async -> URL?
}
