import Foundation
import AVFoundation
import UIKit

class AudioManager: ObservableObject {
    static let shared = AudioManager()
    
    // Engine-based pipeline for truly gapless looping
    private let engine = AVAudioEngine()
    private let playerNode = AVAudioPlayerNode()
    private var buffer: AVAudioPCMBuffer?
    private let baseVolume: Float = 0.35
    private var currentTrackName: String = "Home-screen-audio"
    
    // Optional trim to skip encoder padding/silence
    private var startOffset: Double = 0.03
    private var endOffset: Double = 0.85
    
    private var isStarted = false
    
    @Published var isMuted: Bool = false {
        didSet {
            updateVolume()
        }
    }
    
    private init() {
        configureAudioSession()
    }
    
    private func configureAudioSession() {
        do {
            try AVAudioSession.sharedInstance().setCategory(.ambient, mode: .default)
            try AVAudioSession.sharedInstance().setActive(true)
        } catch {
            print("Failed to set audio session category: \(error)")
        }
    }
    
    func playBackgroundMusic() {
        // Backwards compatibility: default to the original home screen audio
        playLoopingTrack(named: currentTrackName)
    }
    
    func playLoopingTrack(named name: String) {
        currentTrackName = name
        
        // Stop current scheduling but keep engine alive
        playerNode.stop()
        isStarted = false
        
        guard let url = getAudioURL(named: name) else {
            print("Could not find audio file '\(name)'")
            return
        }
        prepareBuffer(url: url)
        setupEngineIfNeeded()
        if engine.isRunning == false {
            do { try engine.start() } catch { print("Audio engine failed to start: \(error)") }
        }
        if let buffer { playerNode.scheduleBuffer(buffer, at: nil, options: .loops, completionHandler: nil) }
        playerNode.play()
        isStarted = true
    }
    
    private func getAudioURL(named name: String) -> URL? {
        if let bundleURL = Bundle.main.url(forResource: name, withExtension: "mp3") {
            return bundleURL
        }
        
        if let asset = NSDataAsset(name: name) {
            let tempDir = FileManager.default.temporaryDirectory
            let tempFile = tempDir.appendingPathComponent("\(name).mp3")
            
            // Delete old temp file if it exists to ensure we use the latest asset data
            if FileManager.default.fileExists(atPath: tempFile.path) {
                try? FileManager.default.removeItem(at: tempFile)
            }
            
            do {
                try asset.data.write(to: tempFile)
                return tempFile
            } catch {
                print("Failed to write temp audio file: \(error)")
            }
        }
        
        return nil
    }
    
    private func prepareBuffer(url: URL) {
        do {
            let file = try AVAudioFile(forReading: url)
            let format = file.processingFormat
            let sampleRate = format.sampleRate
            let totalFrames = AVAudioFramePosition(file.length)
            
            let startFrame = AVAudioFramePosition(max(0, startOffset * sampleRate))
            let endTrimFrames = AVAudioFramePosition(max(0, endOffset * sampleRate))
            let framesToRead = AVAudioFrameCount(max(1, totalFrames - startFrame - endTrimFrames))
            
            file.framePosition = startFrame
            if let pcm = AVAudioPCMBuffer(pcmFormat: format, frameCapacity: framesToRead) {
                try file.read(into: pcm, frameCount: framesToRead)
                self.buffer = pcm
            }
        } catch {
            print("Failed to prepare audio buffer: \(error)")
        }
    }
    
    private func setupEngineIfNeeded() {
        if engine.attachedNodes.contains(playerNode) == false {
            engine.attach(playerNode)
            engine.connect(playerNode, to: engine.mainMixerNode, format: nil)
            playerNode.volume = isMuted ? 0 : baseVolume
        }
    }
    
    func stopMusic() {
        playerNode.stop()
        engine.stop()
        isStarted = false
    }
    
    func toggleMute() {
        isMuted.toggle()
    }
    
    func configureLoopTrim(startOffset: Double = 0, endOffset: Double = 0.6) {
        self.startOffset = max(0, startOffset)
        self.endOffset = max(0, endOffset)
        // Reschedule current track using new trim values
        playLoopingTrack(named: currentTrackName)
    }
    
    private func updateVolume() {
        playerNode.volume = isMuted ? 0 : baseVolume
    }
}
