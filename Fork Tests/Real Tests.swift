import RealModule
import Testing

@Suite
struct `Real Tests` {
    @Test
    func `A whole exponent keeps its parity beyond what the type holds exactly`() {
        #expect(Float.pow(-1, 16_777_217) == -1)
        #expect(Double.pow(-1, .max) == -1)
        #expect(Double.pow(-1, .max - 1) == 1)
        #expect(Double.pow(2, .min) == 0)
        #expect(Double.pow(-2, .max) == -.infinity)
    }

    @Test
    func `A power with a real exponent has no value for a negative base`() {
        #expect(Double.pow(-2, 2 as Double).isNaN)
        #expect(Double.pow(0, 0 as Double).isNaN)
        #expect(Double.pow(-2, 2) == 4)
    }

    // `signGamma`, like the original's, is not available on Windows.
    #if !os(Windows)
        @Test
        func `The sign of gamma is plus at its poles`() {
            #expect(Double.signGamma(-2) == .plus)
            #expect(Double.signGamma(-0.5) == .minus)
            #expect(Double.signGamma(-1.5) == .plus)
        }
    #endif

    #if !((os(macOS) || targetEnvironment(macCatalyst)) && arch(x86_64))
        @Test
        func `Float16 follows the same rules as the wider types`() {
            #expect(Float16.pow(-1, .max) == -1)
            #expect(Float16.pow(-2, .max) == -.infinity)
            #expect(Float16.pow(-2, 2 as Float16).isNaN)
            #expect(Float16.hypot(.infinity, .nan) == .infinity)
            #expect(Float16.root(-8, 3) == -2)
        }
    #endif

    @Test
    func `The tail of a sum is what the head lost`() {
        let (head, tail) = Augmented.sum(large: 1, small: 0x1p-60)
        #expect(head == 1)
        #expect(tail == 0x1p-60)
    }
}
