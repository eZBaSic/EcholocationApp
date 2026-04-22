import SwiftUI
import AVFoundation
import UIKit

struct SettingsView: View {
    @Binding var hapticsEnabled: Bool
    @Binding var ttsEnabled: Bool
    
    @Binding var hapticIntensity: Double
    
    let synthesizer = AVSpeechSynthesizer()
    
    // Haptics
    let impact = UIImpactFeedbackGenerator(style: .medium)
    let notification = UINotificationFeedbackGenerator()
    
    var body: some View {
        ZStack {
            
            Color.black.opacity(0.9)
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
                
                Text("SETTINGS")
                    .font(.largeTitle.bold())
                    .foregroundColor(.white)
                
                VStack(spacing: 15) {
                    Text("Haptics: \(hapticsEnabled ? "ON" : "OFF")")
                    Text("Text-to-Speech: \(ttsEnabled ? "ON" : "OFF")")
                    
                    Text("Haptic Intensity: \(Int(hapticIntensity * 100))%")
                }
                .font(.title2)
                .foregroundColor(.cyan)
                
                .multilineTextAlignment(.center)
                .padding()
            }
        }
        .navigationTitle("Settings")
    }
    
    // MARK: - Swipe Handler
    private func handleSwipe(_ value: DragGesture.Value) {
        let horizontal = value.translation.width
        let vertical = value.translation.height
        
        if abs(horizontal) > abs(vertical) {
            // Horizontal swipe (TTS)
            if horizontal > 0 {
                ttsEnabled = true
                speak("Text to speech enabled")
            } else {
                speak("Text to speech disabled")
                
                DispatchQueue.main.asyncAfter(deadline: .now() + 0.3) {
                    ttsEnabled = false
                }
            }
            
            if hapticsEnabled {
                impact.impactOccurred(intensity: 0.7)
            }
            
        } else {
            
            if vertical < 0 {
                hapticIntensity = min(1.0, hapticIntensity + 0.1)
                speak("Haptic intensity \(Int(hapticIntensity * 100)) percent")
                if hapticIntensity > 0.0 {
                    speak("Haptics Enabled")
                    hapticsEnabled = true
                }
            } else {
                hapticIntensity = max(0.0, hapticIntensity - 0.1)
                speak("Haptic intensity \(Int(hapticIntensity * 100)) percent")
                if hapticIntensity < 0.1 {
                    speak("Haptics Disabled")
                    hapticsEnabled = false
                }
            }
            
            if hapticsEnabled {
                impact.impactOccurred(intensity: CGFloat(hapticIntensity))
            }
        }
    }
    
    // MARK: - Speech
    private func speak(_ text: String) {
        guard ttsEnabled else { return }
        
        let utterance = AVSpeechUtterance(string: text)
        utterance.rate = 0.45
        synthesizer.speak(utterance)
    }
}
