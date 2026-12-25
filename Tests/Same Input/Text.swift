import ComplexModule
import RealModule

// A value as its bits, so that signs of zero and each last digit are compared.
func bits<T: BinaryFloatingPoint>(_ x: T) -> String {
    x.isNaN ? "nan" : "\(x.sign == .minus ? "-" : "+")\(x.exponentBitPattern):\(x.significandBitPattern)"
}

// A result that lies within `steps` last digits of the reference is written as the reference, so both sides read alike.
// A zero also has to keep its sign. Any other result is written as it is, and differs.
func near<T: BinaryFloatingPoint>(_ result: T, _ reference: T, _ steps: Int) -> String {
    var (low, high) = (reference, reference)
    for _ in 0..<steps { (low, high) = (low.nextDown, high.nextUp) }
    let zeros = result == 0 && reference == 0 && result.sign != reference.sign
    let within = result.isNaN ? reference.isNaN : result >= low && result <= high && !zeros
    return within ? "~\(bits(reference))" : bits(result)
}

// A complex result is judged by its size, as a whole: within `steps` last digits of its larger part. Every value that is
// not finite is one point.
func near<T: Real & BinaryFloatingPoint>(_ result: Complex<T>, _ reference: Complex<Library<T>>, _ steps: Double) -> String
where T.RawSignificand: FixedWidthInteger {
    let parts = (reference.rawStorage.x.value, reference.rawStorage.y.value)
    let written = "~\(bits(parts.0)) \(bits(parts.1))"
    guard result.isFinite, reference.isFinite else {
        return result.isFinite == reference.isFinite ? "~point" : text(result)
    }
    let allowed = Double(max(parts.0.magnitude, parts.1.magnitude).ulp) * steps
    let distance = max(
        Double((result.rawStorage.x - parts.0).magnitude),
        Double((result.rawStorage.y - parts.1).magnitude)
    )
    return distance <= allowed || !allowed.isFinite ? written : text(result)
}

func text<T: Real & BinaryFloatingPoint>(_ z: Complex<T>) -> String {
    "\(bits(z.rawStorage.x)) \(bits(z.rawStorage.y))"
}
