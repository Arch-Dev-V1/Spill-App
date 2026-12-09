import SwiftUI

enum AppRoute: Hashable {
    case organizedItemsView(transcript: String)
}
@Observable
final class AppRouter {
    var path: [AppRoute] = []

    func push(_ route: AppRoute) {
        path.append(route)
    }

    func pop() {
        guard !path.isEmpty else { return }
        path.removeLast()
    }

    func popToRoot() {
        path.removeAll()
    }
}

struct ContentView: View {
    @State var viewModel: VoiceNotesViewModel
    @Environment(\.appContainer) private var container
    
    @State private var isHoldingButton = false
    @State private var errorMessage: String?
    @State private var router = AppRouter()
    
    var body: some View {
        NavigationStack (path: $router.path) {
            VStack(spacing: 30) {
                
                Spacer()
                
                Text("BrainDump")
                    .font(.largeTitle)
                    .bold()
                    .accessibilityIdentifier("brainDumpTitle")
                
                Text(
                    isHoldingButton
                    ? "Listening to your thoughts..."
                    : "Press and hold to speak"
                )
                .font(.title3)
                .foregroundStyle(.secondary)
                .accessibilityIdentifier("recordingInstruction")
                // Recording Button
                ZStack {
                    
                    Circle()
                        .fill(
                            isHoldingButton
                            ? Color.red.opacity(0.15)
                            : Color.blue.opacity(0.12)
                        )
                        .frame(width: 180, height: 180)
                    
                    Circle()
                        .fill(isHoldingButton ? .red : .blue)
                        .frame(width: 130, height: 130)
                        .scaleEffect(isHoldingButton ? 0.92 : 1.0)
                    
                    Image(systemName: isHoldingButton ? "waveform" : "mic.fill")
                        .font(.system(size: 42))
                        .foregroundStyle(.white)
                }
                .animation(.easeInOut(duration: 0.15), value: isHoldingButton)
                
                // Press and hold to record
                .onLongPressGesture(
                    minimumDuration: 0,
                    maximumDistance: 50,
                    pressing: { pressing in
                        
                        isHoldingButton = pressing
                        
                        if pressing {
                            errorMessage = nil
                            
                            Task {
                                await viewModel.startRecording()
                            }
                            
                        } else {
                            Task {
                                await viewModel.stopRecording()
                            }
                            
                        }
                    },
                    perform: {}
                )
                .accessibilityElement()
                .accessibilityLabel(
                    isHoldingButton ? "Recording button" : "Hold to record"
                )
                .accessibilityHint("Press and hold to record your voice")
                .accessibilityIdentifier("recordingButton")
                
                Text(isHoldingButton ? "Release to stop" : "Hold to record")
                    .font(.headline)
                    .foregroundStyle(isHoldingButton ? .red : .blue)
                
                if viewModel.isRecording {
                    Label("Recording", systemImage: "record.circle.fill")
                        .foregroundStyle(.red)
                        .accessibilityIdentifier("recordingStatus")
                }
                
                if let recordingURL = viewModel.savedFileURL,
                   !viewModel.isRecording {
                    
                    VStack(spacing: 6) {
                        Text("Recording saved. Transcribing now...")
                            .font(.headline)
                        
                        Text(recordingURL.lastPathComponent)
                            .font(.caption)
                            .foregroundStyle(.secondary)
                            .accessibilityIdentifier("recording-path")
                    }
                }
                if let message = viewModel.errorMessage {
                    Text(message)
                        .foregroundStyle(.red)
                        .multilineTextAlignment(.center)
                }
                
                Spacer()
                
                Spacer()
            }
            .padding()
            .navigationDestination(for: AppRoute.self) { type in
                switch type {
                case .organizedItemsView(let transcript):
                    OrganizedItemsView(viewModel: (container?.makeOrganizeItemsViewModel())!, transcript: transcript)
                    
                }
            }
        }
        .onChange(of: viewModel.transcript) { oldValue, newValue in
            guard !newValue.isEmpty else { return }
            router.push(.organizedItemsView(transcript: newValue))
        }
    }
}

//#Preview {
//    ContentView(viewModel: Voice)
//}
