import Foundation

enum DSP {

    // MARK: - Hanning Window

    static func hanningWindow(
        signalIn: [Double],
        pos: Int,
        size: Int
    ) -> [Double] {
        return Hanning.window(
            signal: signalIn,
            pos: pos,
            size: size
        )
    }

    // MARK: - Linear Chirp

    static func linearChirp(
        phase: Double,
        f0: Double,
        f1: Double,
        t1: Double,
        samplingFreq: Double
    ) -> [Float] {
        let result = Chirp.linear(
            phase: phase,
            lowerFreq: f0,
            higherFreq: f1,
            duration: t1,
            samplingFreq: samplingFreq
        )
        return result.map { Float($0) }
    }


    // MARK: - Convert Double → Int16 PCM

    static func convertToInt16(_ signalIn: [Double]) -> [Int16] {
        var pcm = [Int16](repeating: 0, count: signalIn.count)

        for i in 0..<signalIn.count {
            let clipped = max(-1.0, min(1.0, signalIn[i]))
            pcm[i] = Int16(clipped * 32767.0)
        }

        return pcm
    }

    // MARK: - Pad Signal

    static func padSignal(
        _ signal: [Double],
        length: Int,
        position: Int
    ) -> [Double] {
        var newSignal = [Double](repeating: 0.0, count: length)

        for i in 0..<signal.count {
            let dst = i + position
            if dst < length {
                newSignal[dst] = signal[i]
            }
        }
        return newSignal
    }
}
