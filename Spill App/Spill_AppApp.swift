//
//  Spill_AppApp.swift
//  Spill App
//
//  Created by Ashutosh Bhatt on 19/11/26.
//

import SwiftUI

@main
struct Spill_AppApp: App {
    private let container = AppContainer(apiClient: HttpClient())
    
    var body: some Scene {
        WindowGroup {
            ContentView(viewModel: container.makeVoiceNotesViewModel())
                .environment(\.appContainer, container)
        }
    }
}

final class AppContainer {
    let isUITesting = ProcessInfo.processInfo.arguments
        .contains("-ui-testing")
    
    private let apiClient: APIClient
    
    private lazy var transcriptionRepository: AudioTranscriptionServiceRepository = {
        OpenAITranscriptionService(apiClient: apiClient)
    }()
    private lazy var brainDumpServiceRepository: BrainDumpServiceRepository = {
        OpenAIBrainDumpService(apiClient: apiClient)
    }()
    
    init(apiClient: APIClient) {
        self.apiClient = apiClient
    }
    
    @MainActor
    func makeVoiceNotesViewModel() -> VoiceNotesViewModel {
        let transcriptionUseCase: AudioTranscriptionUseCase
        var recordingService: AudioRecordingService
        
        #if DEBUG
        
        recordingService = MockAudioRecorderService()
        #else
        recordingService = AVAudioRecorderService()

#endif
        
        if isUITesting {
            transcriptionUseCase = MockAudioTranscriptionUseCase()
            
        } else {
            transcriptionUseCase = OpenAIAudioTranscriptionUseCase(repository: transcriptionRepository)
        }
        return VoiceNotesViewModel(audioTranscriptionUseCase: transcriptionUseCase, recorderService: recordingService)
    }
    
    func makeOrganizeItemsViewModel() -> OrganizedItemsViewModel {
        let organizeItemsUseCase = OpenAIOrganizeItemsUseCase(repository: brainDumpServiceRepository)
        return OrganizedItemsViewModel(organizeItemsUseCase: organizeItemsUseCase)
    }
}

extension EnvironmentValues {
    @Entry var appContainer: AppContainer?
}
