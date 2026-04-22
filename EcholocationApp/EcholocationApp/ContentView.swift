import SwiftUI
import UIKit
import AVFoundation
import CoreMotion

struct ContentView: View {
    @State private var isDetecting = false
    @State private var volume: Double = 0.5
    @State private var sensitivity: Double = 0.5
    @State private var feedbackText: String? = nil
    @State private var showFeedback = false
    
    @State private var showSettings = false
    
    @StateObject private var audioManager = AudioEcholocationManager()
    @StateObject private var motionManager = MotionManager()
    
    @EnvironmentObject var database: Database
    @State private var startTime: Date? = nil
    
    let impact = UIImpactFeedbackGenerator(style: .medium)
    let notification = UINotificationFeedbackGenerator()
    @State private var hapticTimer: Timer?
    
    let speechSynth = AVSpeechSynthesizer()
    
    @State private var hapticsEnabled = true
    @State private var ttsEnabled = true
    
    @AppStorage("hasLaunchedBefore") private var hasLaunchedBefore = false
    
    @State private var lastDetectedDistance: Float = 0.0
    
    @State private var hapticIntensity: Double = 0.5

    var body: some View {
        NavigationStack {
            ZStack {
                
                LinearGradient(
                    gradient: Gradient(colors: [
                        Color(red: 0.08, green: 0.1, blue: 0.25),
                        Color(red: 0.1, green: 0.2, blue: 0.35)
                    ]),
                    startPoint: .top,
                    endPoint: .bottom
                )
                .ignoresSafeArea()
                .gesture(
                    DragGesture(minimumDistance: 20)
                        .onEnded { value in
                            handleSwipe(value)
                            if hapticsEnabled {
                                notification.notificationOccurred(.success)
                            }
                        }
                )
                
                VStack(spacing: 30) {
                    Spacer()
                    
                    if isDetecting {
                        Text("🟢 DETECTING...")
                            .font(.system(size: 36, weight: .heavy, design: .rounded))
                            .foregroundColor(.green)
                            .shadow(color: .green.opacity(0.8), radius: 20)
                    }
                    
                    if isDetecting {
                        Text("Distance: \(audioManager.detectedDistance, specifier: "%.2f") m")
                            .font(.title2)
                            .foregroundColor(.yellow)
                    }
                    
                    if let text = feedbackText, showFeedback {
                        Text(text)
                            .font(.system(size: 28, weight: .bold, design: .rounded))
                            .foregroundColor(.white)
                            .padding()
                            .background(Color.black.opacity(0.5))
                            .cornerRadius(10)
                    }
                    
                    Image("echometer_logo")
                        .resizable()
                        .scaledToFit()
                        .frame(width: 200, height: 200)
                        .background(Color(red: 0.08, green: 0.15, blue: 0.25))
                        .cornerRadius(25)
                        .shadow(color: .cyan.opacity(0.8), radius: isDetecting ? 20 : 10)
                        .scaleEffect(isDetecting ? 1.1 : 1.0)
                        .animation(.spring(response: 0.3, dampingFraction: 0.6), value: isDetecting)
                        .simultaneousGesture(
                            DragGesture(minimumDistance: 0)
                                .onChanged { _ in
                                    if !isDetecting { startDetection() }
                                }
                                .onEnded { _ in stopDetection() }
                        )
                    
                    Text("Echometer")
                        .font(.system(size: 34, weight: .semibold))
                        .foregroundColor(.cyan)
                    
                    VStack(spacing: 4) {
                        Text("Hold to Scan")
                        Text("Swipe Up/Down to Adjust Volume")
                        Text("Swipe Left/Right to Adjust Sensitivity")
                    }
                    .foregroundColor(.cyan.opacity(0.9))
                    
                    Spacer()
                }
                .padding()
            }
            
            // MARK: - SETTINGS NAVIGATION
            .navigationDestination(isPresented: $showSettings) {
                SettingsView(
                    hapticsEnabled: $hapticsEnabled,
                    ttsEnabled: $ttsEnabled,
                    hapticIntensity: $hapticIntensity
                )
                .onAppear {
                    speak("Settings opened. You can adjust haptics and text to speech. Swipe Up or Down to Activate or Deactivate Haptics, and Swipe left or right to Activate or Deactivate Text to speech. If you wish to return to the echolocation screen, shake the device again")
                }
            }
            
            // MARK: - SHAKING + LAUNCH TTS
            .onAppear {
                motionManager.onShake = {
                    
                    if showSettings {
                        showSettings = false
                        speak("Returning to main screen")
                    } else {
                        showSettings = true
                        speak("Settings opened")
                    }
                }
                
                DispatchQueue.main.asyncAfter(deadline: .now() + 2.0) {
                    speak("""
                    Welcome to Echometer.
                    
                    Gesture guide:
                    Hold the screen to scan.
                    Swipe up or down to change volume.
                    Swipe left or right to change sensitivity.
                    Shake your phone to open settings.
                    """)
                }
            }
        }
    }
    
    // MARK: - Swipe
    func handleSwipe(_ value: DragGesture.Value) {
        let horizontal = value.translation.width
        let vertical = value.translation.height
        
        withAnimation {
            if abs(horizontal) > abs(vertical) {
                if horizontal > 0 {
                    sensitivity = min(sensitivity + 0.1, 1.0)
                } else {
                    sensitivity = max(sensitivity - 0.1, 0.0)
                }
                
                audioManager.sensitivity = Float(sensitivity)
                feedback("🎚 Sensitivity: \(Int(sensitivity * 100))%")
                speak("Sensitivity \(Int(sensitivity * 100)) percent")
                
            } else {
                if vertical < 0 {
                    volume = min(volume + 0.1, 1.0)
                } else {
                    volume = max(volume - 0.1, 0.0)
                }
                
                audioManager.volume = Float(volume)
                feedback("🔊 Volume: \(Int(volume * 100))%")
                speak("Volume \(Int(volume * 100)) percent")
            }
        }
    }
    
    // MARK: - Detection
    func startDetection() {
        isDetecting = true
        startTime = Date()
        audioManager.startChirp()
        
        hapticTimer = Timer.scheduledTimer(withTimeInterval: 0.1, repeats: true) { _ in
            let distance = audioManager.detectedDistance
            
            lastDetectedDistance = distance
            
            let intensity = max(0.1, min(1.0, 1.0 - Double(distance)))
            
            if hapticsEnabled {
                let finalIntensity = intensity * hapticIntensity   // ✅ ADDED
                impact.impactOccurred(intensity: CGFloat(finalIntensity))
            }
        }
    }
    
    func stopDetection() {
        isDetecting = false
        feedback("🟠 IDLE")
        
        hapticTimer?.invalidate()
        audioManager.stopChirp()
        
        if let start = startTime {
            database.insertEvent(start: start, end: Date())
        }
        
        // optional but recommended (unchanged behavior otherwise)
        speak("Distance \(String(format: "%.2f", lastDetectedDistance)) meters")
    }
    
    // MARK: - Feedback
    func feedback(_ text: String) {
        feedbackText = text
        showFeedback = true
        
        DispatchQueue.main.asyncAfter(deadline: .now() + 1.2) {
            showFeedback = false
        }
    }
    
    // MARK: - Speech
    func speak(_ text: String) {
        guard ttsEnabled else { return }
        
        speechSynth.stopSpeaking(at: .immediate)
        
        let utterance = AVSpeechUtterance(string: text)
        utterance.rate = 0.5
        utterance.voice = AVSpeechSynthesisVoice(language: "en-US")
        
        speechSynth.speak(utterance)
    }
}
