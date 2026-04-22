import Foundation

enum FFT {

    // MARK: - FFT

    static func fft(_ x: [Complex]) -> [Complex] {
        let N = x.count

        // base case
        if N == 1 { return x }

        // radix-2 check
        guard N % 2 == 0 else {
            fatalError("N is not a power of 2")
        }

        // even indices
        var even = [Complex](repeating: Complex(0, 0), count: N / 2)
        for k in 0..<N/2 {
            even[k] = x[2 * k]
        }
        let q = fft(even)

        // odd indices (reuse array like Java)
        var odd = even
        for k in 0..<N/2 {
            odd[k] = x[2 * k + 1]
        }
        let r = fft(odd)

        // combine
        var y = [Complex](repeating: Complex(0, 0), count: N)
        for k in 0..<N/2 {
            let kth = -2.0 * Double.pi * Double(k) / Double(N)
            let wk = Complex(cos(kth), sin(kth))
            y[k] = q[k].plus(wk.times(r[k]))
            y[k + N/2] = q[k].minus(wk.times(r[k]))
        }

        return y
    }

    // MARK: - IFFT

    static func ifft(_ x: [Complex]) -> [Complex] {
        let N = x.count

        // conjugate
        var y = x.map { $0.conjugate() }

        // forward FFT
        y = fft(y)

        // conjugate again
        y = y.map { $0.conjugate() }

        // scale
        return y.map { $0.times(1.0 / Double(N)) }
    }

    // MARK: - Circular convolution

    static func cconvolve(_ x: [Complex], _ y: [Complex]) -> [Complex] {
        guard x.count == y.count else {
            fatalError("Dimensions don't agree")
        }

        let a = fft(x)
        let b = fft(y)

        let c = zip(a, b).map { $0.times($1) }
        return ifft(c)
    }

    // MARK: - Linear convolution

    static func convolve(_ x: [Complex], _ y: [Complex]) -> [Complex] {
        let zero = Complex(0, 0)

        let a = x + Array(repeating: zero, count: x.count)
        let b = y + Array(repeating: zero, count: y.count)

        return cconvolve(a, b)
    }

    // MARK: - FFT shift

    static func fftShift(_ x: [Complex]) -> [Complex] {
        let N = x.count
        let mid = N / 2
        return (0..<N).map { x[($0 + mid) % N] }
    }
}