//
//  VoiceNotesViewModel.swift
//  Spill App
//
//  Created by Ashutosh Bhatt on 19/11/26.
//

import Observation
import Foundation

enum RecordingAction {
    case pressing(Bool)
}

struct RecordingState {
    var isHoldingButton = false
}

@Observable
final class VoiceNotesViewModel {
    private let audioTranscriptionUseCase: AudioTranscriptionUseCase
    private let recorderService: AudioRecordingService
    
    private var shouldContinueRecording = false

    var isRecording = false
    var isTranscribing = false
    
    var transcript: String = ""
    var errorMessage: String?
    
    var savedFileURL: URL?

    init(audioTranscriptionUseCase: AudioTranscriptionUseCase, recorderService: AudioRecordingService = AVAudioRecorderService()) {
        self.audioTranscriptionUseCase = audioTranscriptionUseCase
        self.recorderService = recorderService
    }
    
    @MainActor
    func startRecording() async {
        if isRecording {
            return
        }
        shouldContinueRecording = true

        let granted = await recorderService.requestPermission()
        guard granted else {
            shouldContinueRecording = false
            isRecording = false
            errorMessage = AudioRecordingError.permissionDenied.localizedDescription
            return
        }
        guard shouldContinueRecording else { return }
        let fileURL = FileManager.default.temporaryDirectory
            .appendingPathComponent("voice_note")
            .appendingPathExtension("m4a")
        do {
            try await recorderService.startRecording(to: fileURL)
            isRecording = true
            errorMessage = nil
        } catch {
            errorMessage = error.localizedDescription
        }
    }
    
    func stopRecording() async {
        savedFileURL = await recorderService.stopRecording()
        isRecording = false
        
        await startTranscribing()
    }
    
    func startTranscribing() async {
        guard let fileURL = savedFileURL else { return }
        isTranscribing = true
        defer {
            isTranscribing = false
        }
        
        do {
            transcript = try await audioTranscriptionUseCase.execute(fileURL: fileURL)
            
        } catch TranscriptionError.error(let message) {
            errorMessage = message
        } catch {
            errorMessage = error.localizedDescription
        }
    }
}
