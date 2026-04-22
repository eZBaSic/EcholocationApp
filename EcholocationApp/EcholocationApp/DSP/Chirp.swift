import Foundation

enum Chirp {
    static func linear(
        phase: Double,
        lowerFreq: Double,
        higherFreq: Double,
        duration: Double,
        samplingFreq: Double
    ) -> [Double] {

        let k = (higherFreq-lowerFreq) / duration
        let samples = Int(ceil(duration*samplingFreq)) + 1
        var chirp = [Double](repeating: 0, count: samples)

        let inc = 1.0/samplingFreq
        var count = 0
        var t = 0.0

        while t <= duration && count < samples {
            chirp[count] = sin(
                phase + 2.0 * .pi *
                (lowerFreq * duration * (k/2.0) * t * t)
            )
            t += inc
            count += 1
        }

        return chirp
    }
}

