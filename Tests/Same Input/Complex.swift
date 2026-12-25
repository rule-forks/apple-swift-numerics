import ComplexModule
import RealModule

// `Complex` is Apple's code on both sides, over the real functions. Its results are written against the same code over
// the C library (`Complex<Library<T>>`): that reference is equal on both sides only if the two hold the same formulas.
// A formula over a function with another last digit can carry it further: up to 5 last digits of the larger part were
// seen, so 8 are allowed. A power is `exp(w * log(z))`, and a root `exp(log(z) / n)`: each multiplies an error of the
// logarithm by the size of what stands in the exponential, so its bound grows with that. Arithmetic and square root are compared exactly.
enum ComplexGroup {
    case logarithm, hyperbolic, inverse, powers, arithmetic

    func results<T: Real & BinaryFloatingPoint>(_ values: Values<T>) -> String where T.RawSignificand: FixedWidthInteger {
        typealias C = Complex<T>
        typealias R = Complex<Library<T>>
        let z = C(values.x, values.y)
        let w = C(values.z, values.w)
        let r = R(Library(values.x), Library(values.y))
        let s = R(Library(values.z), Library(values.w))
        let n = values.n
        let steps: Double = 8
        func close(_ result: C, _ reference: R) -> String {
            T.significandBitCount > 52 ? text(result) : near(result, reference, steps)
        }
        switch self {
        case .logarithm:
            return [
                close(C.exp(z), R.exp(r)),
                close(C.expMinusOne(z), R.expMinusOne(r)),
                close(C.log(z), R.log(r)),
                close(C.log(onePlus: z), R.log(onePlus: r)),
            ].joined(separator: " | ")
        case .hyperbolic:
            return [
                close(C.cosh(z), R.cosh(r)),
                close(C.sinh(z), R.sinh(r)),
                close(C.tanh(z), R.tanh(r)),
                close(C.cos(z), R.cos(r)),
                close(C.sin(z), R.sin(r)),
                close(C.tan(z), R.tan(r)),
            ].joined(separator: " | ")
        case .inverse:
            return [
                close(C.acos(z), R.acos(r)),
                close(C.asin(z), R.asin(r)),
                close(C.atan(z), R.atan(r)),
                close(C.acosh(z), R.acosh(r)),
                close(C.asinh(z), R.asinh(r)),
                close(C.atanh(z), R.atanh(r)),
            ].joined(separator: " | ")
        case .powers:
            // At least `|log(z)|`: the size of the logarithm of the length, and the angle, which is at most pi.
            let length = Double(z.magnitude)
            let size = (length > 0 && length.isFinite ? abs(Double.log(length)) : 750) + 3.15
            let exponent = Double(w.rawStorage.x.magnitude) + Double(w.rawStorage.y.magnitude)
            func power(_ result: C, _ reference: R, _ factor: Double) -> String {
                T.significandBitCount > 52 ? text(result) : near(result, reference, steps * (1 + factor * size))
            }
            return [
                power(C.pow(z, w), R.pow(r, s), exponent),
                power(C.pow(z, n), R.pow(r, n), Double(n).magnitude),
                power(C.root(z, n), R.root(r, n), 1 / Swift.max(1, Double(n).magnitude)),
                text(C.sqrt(z)),
            ].joined(separator: " | ")
        case .arithmetic:
            // Lengths are `hypot`, which has its own last digit for `Float16` alone.
            let half = T.significandBitCount == 10 ? 1 : 0
            let normalized: String
            switch (z.normalized, r.normalized) {
            case (.some(let own), .some(let reference)):
                normalized = half == 0 ? text(own) : near(own, reference, 2)
            default: normalized = "\(z.normalized == nil) \(r.normalized == nil)"
            }
            var results = [
                text(z + w), text(z - w), text(z * w), text(z / w),
                z.reciprocal.map(text) ?? "nil", normalized,
                text(Relaxed.sum(z, w)), text(Relaxed.product(z, w)),
                "\(z == w) \(z.isFinite) \(z.isZero) \(z.isSubnormal) \(z.description) \(z.debugDescription)",
                near(z.length, r.length.value, half), bits(z.lengthSquared), bits(z.magnitude),
            ]
            results += [
                near(z.phase, Library.atan2(y: Library(values.y), x: Library(values.x)).value, half),
                near(z.polar.length, r.length.value, half),
            ]
            let (length, phase) = (values.x.magnitude, values.y)
            if length.isFinite && phase.isFinite {
                results.append(close(C(length: length, phase: phase), R(length: Library(length), phase: Library(phase))))
            }
            return results.joined(separator: " | ")
        }
    }
}
