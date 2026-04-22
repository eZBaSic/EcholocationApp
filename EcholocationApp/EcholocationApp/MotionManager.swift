import Foundation
import CoreMotion

class MotionManager: ObservableObject {
    private let motionManager = CMMotionManager()
    
    var onShake: (() -> Void)?
    
    init() {
        startMonitoring()
    }
    
    private func startMonitoring() {
        guard motionManager.isAccelerometerAvailable else { return }
        
        motionManager.accelerometerUpdateInterval = 0.2
        
        motionManager.startAccelerometerUpdates(to: .main) { data, error in
            guard let data = data else { return }
            
            let x = data.acceleration.x
            let y = data.acceleration.y
            let z = data.acceleration.z
            
            let threshold = 2.5
            
            if abs(x) > threshold || abs(y) > threshold || abs(z) > threshold {
                self.onShake?()
            }
        }
    }
    
    deinit {
        motionManager.stopAccelerometerUpdates()
    }
}
