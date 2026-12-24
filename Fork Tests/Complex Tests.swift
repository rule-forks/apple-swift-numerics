import ComplexModule
import RealModule
import Testing

@Suite
struct `Complex Tests` {
    @Test
    func `Every value that is not finite is the one point at infinity`() {
        #expect(Complex<Double>(.nan, 1) == Complex<Double>.infinity)
        #expect(Complex<Double>(1, .infinity) == Complex<Double>(.nan, .nan))
        #expect(Complex<Double>(.nan, 1).description == "inf")
        #expect(Set([Complex<Double>(.nan, 1), .infinity]).count == 1)
    }

    @Test
    func `A division by zero is infinity and one by infinity is zero`() {
        #expect(Complex<Double>(1, 2) / 0 == .infinity)
        #expect(Complex<Double>(1, 2) / .infinity == 0)
    }
}
