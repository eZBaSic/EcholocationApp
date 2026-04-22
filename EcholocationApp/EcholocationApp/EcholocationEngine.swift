//
//  EcholocationEngine.swift
//  EcholocationApp
//
//  Created by Ezekiel James Diloy on 2/19/26.
//

import Foundation

enum EcholocationEngine {
    
    static let sampleRate = 48000.0
    static let speedOfSound = 343.0 // m/s
    
    // MARK: - Smoothing State
    static var lastDistance: Double = 0
    static var distanceHistory: [Double] = []
    
    // MARK: - Generate Chirp
    static func generateChirp() -> [Double] {
        return Chirp.linear(
            phase: 0,
            lowerFreq: 18000,
            higherFreq: 22000,
            duration: 0.02,
            samplingFreq: sampleRate
        )
    }
    
    // MARK: - Correlate (Matched Filter)
    static func correlate(recorded: [Double], chirp: [Double]) -> [Double] {
        let N = nextPowerOfTwo(recorded.count + chirp.count)
        let paddedRecorded = DSP.padSignal(recorded, length: N, position: 0)
        let paddedChirp = DSP.padSignal(Array(chirp.reversed()), length: N, position: 0)
        let x = paddedRecorded.map { Complex($0, 0) }
        let y = paddedChirp.map { Complex($0, 0) }
        let result = FFT.convolve(x, y)
        return result.map { $0.re }
    }
    
    // MARK: - Peak Detection
    static func detectPeak(_ signal: [Double]) -> Int {
        let minDelay = Int(0.003 * sampleRate)
        let maxDelay = Int(0.02 * sampleRate)
        let upperBound = min(maxDelay, signal.count)
        guard minDelay < upperBound else { return minDelay }
        
        let searchRange = signal[minDelay..<upperBound]
        let maxVal = searchRange.max() ?? 0
        let threshold = maxVal * 0.4
        
        for (i, value) in searchRange.enumerated() {
            if value >= threshold {
                return i + minDelay
            }
        }
        return minDelay
    }
    
    // MARK: - Distance Calculation
    static func distanceFromPeak(_ peakIndex: Int) -> Double {
        let timeDelay = Double(peakIndex) / sampleRate
        let distance = (timeDelay * speedOfSound) / 2.0
        return min(distance, 5.0)
    }
    
    // MARK: - Spike-Resistant Smoothing (Dynamic Outlier Filter)
    static func smoothDistance(_ newDistance: Double) -> Double {
        distanceHistory.append(newDistance)
        if distanceHistory.count > 15 { distanceHistory.removeFirst() } 
        
        let mean = distanceHistory.reduce(0, +) / Double(distanceHistory.count)
        let variance = distanceHistory.reduce(0) { $0 + pow($1 - mean, 2) } / Double(distanceHistory.count)
        let std = sqrt(variance)
        
        let filteredDistance: Double
        if abs(newDistance - mean) > 2 * std {
            filteredDistance = lastDistance
        } else {
            filteredDistance = newDistance
        }
        
        let alpha = 0.15
        lastDistance = alpha * filteredDistance + (1 - alpha) * lastDistance
        return lastDistance
    }
    
    // MARK: - Full Pipeline
    static func process(recorded: [Double], chirp: [Double]) -> Double {
        let correlation = correlate(recorded: recorded, chirp: chirp)
        let peakIndex = detectPeak(correlation)
        let rawDistance = distanceFromPeak(peakIndex)
        let smoothed = smoothDistance(rawDistance)
        return min(smoothed, 5.0)
    }
    
    // MARK: - Utility
    static func nextPowerOfTwo(_ n: Int) -> Int {
        var power = 1
        while power < n { power <<= 1 }
        return power
    }
}
