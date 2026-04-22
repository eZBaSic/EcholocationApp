import Foundation

enum Hanning {
    static func window(
        signal: [Double],
        pos: Int,
        size: Int
    ) -> [Double] {
        var out = [Double](repeating: 0, count: signal.count)
        for i in 0...(size){
            let j = i - pos // j = index into Hann window
            let cosine = cos(2.0 * .pi * Double(j) / Double(size))
            out[i] = Double(signal[i] * 0.5 * (1.0 - cosine))
        }

        return out
    }
}

