import Foundation
import AVFoundation

class AudioEcholocationManager: ObservableObject {
    
    // MARK: - Published distance
    @Published var detectedDistance: Float = 0.0
    
    // MARK: - Audio Engine
    private let engine = AVAudioEngine()
    private let playerNode = AVAudioPlayerNode()
    
    private var isSetup = false
    
    // MARK: - Audio Params
    private var sampleRate: Double = 48000
    private let chirpDuration: Double = 0.02
    private let chirpF0: Double = 2000
    private let chirpF1: Double = 8000
    
    // MARK: - Controls
    var volume: Float = 0.5 {
        didSet {
            playerNode.volume = volume
        }
    }
    
    var sensitivity: Float = 0.5
    
    private var chirpBuffer: AVAudioPCMBuffer?
    
    // MARK: - Start
    func startChirp() {
        do {
            let session = AVAudioSession.sharedInstance()
            
            try session.setCategory(.playAndRecord,
                                    mode: .measurement,
                                    options: [.defaultToSpeaker])
            try session.setActive(true)
            
            // ✅ Get REAL device sample rate
            sampleRate = session.sampleRate
            
            // ✅ Setup ONCE
            if !isSetup {
                engine.attach(playerNode)
                
                let format = AVAudioFormat(
                    standardFormatWithSampleRate: sampleRate,
                    channels: 1
                )!
                
                engine.connect(playerNode, to: engine.mainMixerNode, format: format)
                
                isSetup = true
            }
            
            engine.stop()
            engine.reset()
            
            let inputFormat = engine.inputNode.inputFormat(forBus: 0)
            
            engine.inputNode.removeTap(onBus: 0)
            engine.inputNode.installTap(onBus: 0,
                                       bufferSize: 1024,
                                       format: inputFormat) { [weak self] buffer, _ in
                self?.processMicBuffer(buffer)
            }
            
            try engine.start()
            
            chirpBuffer = generateChirpBuffer(sampleRate: inputFormat.sampleRate)
            
            if let buffer = chirpBuffer {
                playerNode.stop()
                playerNode.scheduleBuffer(buffer, at: nil, options: .loops)
                playerNode.play()
            }
            
            playerNode.volume = volume
            
        } catch {
            print("❌ Audio Engine failed: \(error)")
        }
    }
    
    // MARK: - Stop
    func stopChirp() {
        playerNode.stop()
        engine.stop()
        engine.inputNode.removeTap(onBus: 0)
        
        detectedDistance = 0.0
    }
    
    // MARK: - Chirp Generator
    private func generateChirpBuffer(sampleRate: Double) -> AVAudioPCMBuffer {
        
        let totalSamples = Int(sampleRate * chirpDuration)
        
        let format = AVAudioFormat(
            standardFormatWithSampleRate: sampleRate,
            channels: 1
        )!
        
        let buffer = AVAudioPCMBuffer(
            pcmFormat: format,
            frameCapacity: AVAudioFrameCount(totalSamples)
        )!
        
        buffer.frameLength = buffer.frameCapacity
        
        let k = (chirpF1 - chirpF0) / chirpDuration
        
        let data = buffer.floatChannelData![0]
        
        for i in 0..<totalSamples {
            let t = Double(i) / sampleRate
            let sample = sin(2.0 * Double.pi * (chirpF0 * t + 0.5 * k * t * t))
            data[i] = Float(sample) * volume
        }
        
        return buffer
    }
    
    // MARK: - Mic Processing
    private func processMicBuffer(_ buffer: AVAudioPCMBuffer) {
        
        guard let data = buffer.floatChannelData?[0] else { return }
        let length = Int(buffer.frameLength)
        
        var maxIndex = 0
        var maxValue: Float = 0
        
        let threshold: Float = 0.05 * (1.0 - sensitivity)
        
        for i in 0..<length {
            let val = abs(data[i])
            if val > maxValue && val > threshold {
                maxValue = val
                maxIndex = i
            }
        }
        
        let timeDelay = Float(maxIndex) / Float(sampleRate)
        var distance = (343.0 * timeDelay) / 2.0
        
        distance = min(distance, 5.0)
        
        DispatchQueue.main.async {
            self.detectedDistance = distance
        }
    }
}
