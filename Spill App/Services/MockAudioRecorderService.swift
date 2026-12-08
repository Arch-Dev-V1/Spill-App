//
//  MockAudioRecorderService.swift
//  Spill App
//
//  Created by Ashutosh Bhatt on 19/11/26.
//
import Foundation
final class MockAudioRecorderService: AudioRecordingService {
    var isRecording: Bool {
        true
    }
    
    var currentRecordingURL: URL?
    
    func requestPermission() async -> Bool {
        true
    }
    
    func startRecording(to url: URL) throws {
        if let sampleURL = getBundledAudioURL(fileName: "voice_note") {
            print("Bundled audio URL: \(sampleURL)")
            currentRecordingURL = sampleURL
        } else {
            print("File not found in app bundle.")
        }
    }
    
    func stopRecording() -> URL? {
        currentRecordingURL
    }
    
    func getBundledAudioURL(fileName: String) -> URL? {
        return Bundle.main.url(forResource: fileName, withExtension: "m4a")
    }
}
