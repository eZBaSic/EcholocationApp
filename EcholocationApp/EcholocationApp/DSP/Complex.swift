import Foundation

struct Complex {
    var re: Double
    var im: Double

    init(_ re: Double, _ im: Double) {
        self.re = re
        self.im = im
    }

    func plus(_ b: Complex) -> Complex {
        Complex(re + b.re, im + b.im)
    }

    func minus(_ b: Complex) -> Complex {
        Complex(re - b.re, im - b.im)
    }

    func times(_ b: Complex) -> Complex {
        Complex(
            re * b.re - im * b.im,
            re * b.im + im * b.re
        )
    }

    func times(_ scalar: Double) -> Complex {
        Complex(re * scalar, im * scalar)
    }

    func conjugate() -> Complex {
        Complex(re, -im)
    }
}
