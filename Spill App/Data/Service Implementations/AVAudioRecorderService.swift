import AVFoundation

actor AVAudioRecorderService: NSObject, AudioRecordingService {
    private var recorder: AVAudioRecorder?
    private(set) var currentRecordingURL: URL?
    
    var isRecording: Bool {
        recorder?.isRecording ?? false
    }
    
    func requestPermission() async -> Bool {
        await AVAudioApplication.requestRecordPermission()
    }
    
    func startRecording(to url: URL) throws {
        let session = AVAudioSession.sharedInstance()
        
        do {
            try session.setCategory(.playAndRecord, mode: .default, options: [.defaultToSpeaker])
            try session.setActive(true)
            
            let settings: [String: Any] = [
                AVFormatIDKey: Int(kAudioFormatMPEG4AAC),
                AVSampleRateKey: 44100.0,
                AVNumberOfChannelsKey: 1,
                AVEncoderAudioQualityKey: AVAudioQuality.high.rawValue
            ]
            
            let newRecorder = try AVAudioRecorder(url: url, settings: settings)
            newRecorder.record()
            
            self.recorder = newRecorder
            self.currentRecordingURL = url
        } catch {
            throw AudioRecordingError.failedToStart(error)
        }
    }
    
    func stopRecording() -> URL? {
        // Both stop(), deinit (recorder = nil), and setActive(false)
        // now run safely on the actor's background executor
        recorder?.stop()
        recorder = nil
        
        let finishedURL = currentRecordingURL
        currentRecordingURL = nil
        
        try? AVAudioSession.sharedInstance().setActive(false, options: .notifyOthersOnDeactivation)
        
        return finishedURL
    }
}
