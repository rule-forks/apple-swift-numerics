import RealModule

// The functions of `Real`, `ElementaryFunctions`, `Augmented` and `Relaxed`. A function that both sides give alike is
// written exactly. One where the fork has its own last digit is written against the C library with the steps it may be
// away: one for sine, cosine, exponential and logarithm, three for `cosMinusOne` (the README), and for `Float16`, where
// the fork's result is the nearer one to the exact value, one (`cosMinusOne` two).
enum Group {
    case sine, cosine, exponential, logarithm, trigonometry, hyperbolic, special, powers, arithmetic

    func results<T: Real & BinaryFloatingPoint>(_ values: Values<T>) -> String where T.RawSignificand: FixedWidthInteger {
        let (x, y, z, n) = (values.x, values.y, values.z, values.n)
        let reference = Library(x)
        let isHalf = T.significandBitCount == 10
        let isExtended = T.significandBitCount > 52
        let own = isExtended ? 0 : 1
        let half = isHalf ? 1 : 0
        func close(_ result: T, _ expected: Library<T>, _ steps: Int) -> String { near(result, expected.value, steps) }
        switch self {
        case .sine:
            return close(T.sin(x), Library.sin(reference), own)
        case .cosine:
            return [
                close(T.cos(x), Library.cos(reference), own),
                close(T.cosMinusOne(x), Library.cosMinusOne(reference), isExtended ? 0 : isHalf ? 2 : 3),
            ].joined(separator: " ")
        case .exponential:
            return [
                close(T.exp(x), Library.exp(reference), own),
                close(T.expMinusOne(x), Library.expMinusOne(reference), half),
                close(T.exp2(x), Library.exp2(reference), half),
                bits(T.exp10(x)),
            ].joined(separator: " ")
        case .logarithm:
            return [
                close(T.log(x), Library.log(reference), own),
                close(T.log(onePlus: x), Library.log(onePlus: reference), half),
                close(T.log10(x), Library.log10(reference), half),
                bits(T.log2(x)),
            ].joined(separator: " ")
        case .trigonometry:
            return [
                close(T.tan(x), Library.tan(reference), half),
                bits(T.asin(x)),
                close(T.acos(x), Library.acos(reference), half),
                close(T.atan(x), Library.atan(reference), half),
                close(T.atan2(y: x, x: y), Library.atan2(y: reference, x: Library(y)), half),
            ].joined(separator: " ")
        case .hyperbolic:
            return [
                close(T.sinh(x), Library.sinh(reference), half),
                close(T.cosh(x), Library.cosh(reference), half),
                bits(T.tanh(x)),
                close(T.asinh(x), Library.asinh(reference), half),
                close(T.acosh(x), Library.acosh(reference), half),
                bits(T.atanh(x)),
            ].joined(separator: " ")
        case .special:
            var results = [
                close(T.erf(x), Library.erf(reference), half),
                close(T.erfc(x), Library.erfc(reference), half),
                close(T.gamma(x), Library.gamma(reference), half),
            ]
            #if !os(Windows)
                results.append(close(T.logGamma(x), Library.logGamma(reference), half))
                results.append("\(T.signGamma(x))")
            #endif
            return results.joined(separator: " ")
        case .powers:
            return [
                bits(T.sqrt(x)),
                close(T.pow(x, y), Library.pow(reference, Library(y)), half),
                close(T.pow(x, n), Library.pow(reference, n), half),
                close(T.root(x, n), Library.root(reference, n), half),
                close(T.hypot(x, y), Library.hypot(reference, Library(y)), half),
                x.reciprocal.map(bits) ?? "nil",
            ].joined(separator: " ")
        case .arithmetic:
            let (large, small) = x.magnitude >= y.magnitude ? (x, y) : (y, x)
            let pairs = [Augmented.product(x, y), Augmented.sum(x, y), Augmented.sum(large: large, small: small)]
            var results = pairs.flatMap { [bits($0.head), bits($0.tail)] }
            results += [bits(Relaxed.sum(x, y)), bits(Relaxed.product(x, y)), bits(Relaxed.multiplyAdd(x, y, z))]
            results += [
                "\(x.isApproximatelyEqual(to: y))",
                "\(x.isApproximatelyEqual(to: y, absoluteTolerance: 0.5))",
            ]
            return results.joined(separator: " ")
        }
    }
}
