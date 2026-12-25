import Foundation
import RealModule

// A number whose functions are the C library's, as Apple's package calls it: the reference both builds compare with.
// Both builds give it the same results, so `Complex<Library<T>>` is Apple's formulas over Apple's functions on each side.
// Only the functions in which the fork was found to differ call the C library; the others are `T`'s own, which both
// sides give alike and which the operations compare exactly.
struct Library<T: Real & BinaryFloatingPoint>: Real where T.RawSignificand: FixedWidthInteger {
    var value: T
    init(_ value: T) { self.value = value }

    private static var isHalf: Bool { T.significandBitCount == 10 }

    // For `Float16` Apple's package calls the C library for `Float` and rounds its result.
    private static func library(_ x: Self, _ float: (Float) -> Float, _ double: (Double) -> Double) -> Self? {
        if let x = x.value as? Double { return Self(T(double(x))) }
        if let x = x.value as? Float { return Self(T(float(x))) }
        if isHalf { return Self(T(float(Float(x.value)))) }
        return nil
    }

    private static func half(_ x: Self, _ float: (Float) -> Float, _ own: (T) -> T) -> Self {
        isHalf ? Self(T(float(Float(x.value)))) : Self(own(x.value))
    }

    static func cos(_ x: Self) -> Self { library(x, cosf, Foundation.cos) ?? Self(T.cos(x.value)) }
    static func sin(_ x: Self) -> Self { library(x, sinf, Foundation.sin) ?? Self(T.sin(x.value)) }
    static func exp(_ x: Self) -> Self { library(x, expf, Foundation.exp) ?? Self(T.exp(x.value)) }
    static func log(_ x: Self) -> Self { library(x, logf, Foundation.log) ?? Self(T.log(x.value)) }
    static func tan(_ x: Self) -> Self { half(x, tanf, T.tan) }
    static func acos(_ x: Self) -> Self { half(x, acosf, T.acos) }
    static func asin(_ x: Self) -> Self { Self(T.asin(x.value)) }
    static func atan(_ x: Self) -> Self { half(x, atanf, T.atan) }
    static func cosh(_ x: Self) -> Self { half(x, coshf, T.cosh) }
    static func sinh(_ x: Self) -> Self { half(x, sinhf, T.sinh) }
    static func tanh(_ x: Self) -> Self { Self(T.tanh(x.value)) }
    static func acosh(_ x: Self) -> Self { half(x, acoshf, T.acosh) }
    static func asinh(_ x: Self) -> Self { half(x, asinhf, T.asinh) }
    static func atanh(_ x: Self) -> Self { Self(T.atanh(x.value)) }
    static func expMinusOne(_ x: Self) -> Self { half(x, expm1f, T.expMinusOne) }
    static func log(onePlus x: Self) -> Self { half(x, log1pf, { T.log(onePlus: $0) }) }
    static func erf(_ x: Self) -> Self { half(x, erff, T.erf) }
    static func erfc(_ x: Self) -> Self { half(x, erfcf, T.erfc) }
    static func exp2(_ x: Self) -> Self { half(x, exp2f, T.exp2) }
    static func exp10(_ x: Self) -> Self { Self(T.exp10(x.value)) }
    static func gamma(_ x: Self) -> Self { half(x, tgammaf, T.gamma) }
    static func log2(_ x: Self) -> Self { Self(T.log2(x.value)) }
    static func log10(_ x: Self) -> Self { half(x, log10f, T.log10) }
    static func logGamma(_ x: Self) -> Self {
        half(
            x,
            { value in
                var sign: Int32 = 0
                return lgammaf_r(value, &sign)
            },
            T.logGamma
        )
    }
    // For two arguments Apple's `Float16` calls its own `Float` function and rounds, and both sides hold that one alike.
    private static func rounded(_ single: Float) -> Self { Self(T(single)) }
    static func atan2(y: Self, x: Self) -> Self {
        isHalf ? rounded(.atan2(y: Float(y.value), x: Float(x.value))) : Self(T.atan2(y: y.value, x: x.value))
    }
    static func pow(_ x: Self, _ y: Self) -> Self {
        isHalf ? rounded(.pow(Float(x.value), Float(y.value))) : Self(T.pow(x.value, y.value))
    }
    static func pow(_ x: Self, _ n: Int) -> Self {
        isHalf ? rounded(.pow(Float(x.value), n)) : Self(T.pow(x.value, n))
    }
    static func root(_ x: Self, _ n: Int) -> Self {
        isHalf ? rounded(.root(Float(x.value), n)) : Self(T.root(x.value, n))
    }
    static func hypot(_ x: Self, _ y: Self) -> Self {
        isHalf ? rounded(.hypot(Float(x.value), Float(y.value))) : Self(T.hypot(x.value, y.value))
    }
    static func _relaxedAdd(_ a: Self, _ b: Self) -> Self { Self(Relaxed.sum(a.value, b.value)) }
    static func _relaxedMul(_ a: Self, _ b: Self) -> Self { Self(Relaxed.product(a.value, b.value)) }

    // The rest is `T`'s.
    static var radix: Int { T.radix }
    static var nan: Self { Self(.nan) }
    static var signalingNaN: Self { Self(.signalingNaN) }
    static var infinity: Self { Self(.infinity) }
    static var greatestFiniteMagnitude: Self { Self(.greatestFiniteMagnitude) }
    static var pi: Self { Self(.pi) }
    static var ulpOfOne: Self { Self(T.ulpOfOne) }
    static var leastNormalMagnitude: Self { Self(.leastNormalMagnitude) }
    static var leastNonzeroMagnitude: Self { Self(.leastNonzeroMagnitude) }
    init(integerLiteral value: Int) { self.value = T(value) }
    init(_ value: Int) { self.value = T(value) }
    init<Source: BinaryInteger>(_ value: Source) { self.value = T(value) }
    init?<Source: BinaryInteger>(exactly source: Source) {
        guard let value = T(exactly: source) else { return nil }
        self.value = value
    }
    init(sign: FloatingPointSign, exponent: T.Exponent, significand: Self) {
        value = T(sign: sign, exponent: exponent, significand: significand.value)
    }
    init(signOf: Self, magnitudeOf: Self) { value = T(signOf: signOf.value, magnitudeOf: magnitudeOf.value) }
    var sign: FloatingPointSign { value.sign }
    var exponent: T.Exponent { value.exponent }
    var significand: Self { Self(value.significand) }
    var magnitude: Self { Self(value.magnitude) }
    var ulp: Self { Self(value.ulp) }
    var nextUp: Self { Self(value.nextUp) }
    var isNormal: Bool { value.isNormal }
    var isFinite: Bool { value.isFinite }
    var isZero: Bool { value.isZero }
    var isSubnormal: Bool { value.isSubnormal }
    var isInfinite: Bool { value.isInfinite }
    var isNaN: Bool { value.isNaN }
    var isSignalingNaN: Bool { value.isSignalingNaN }
    var isCanonical: Bool { value.isCanonical }
    func isEqual(to other: Self) -> Bool { value.isEqual(to: other.value) }
    func isLess(than other: Self) -> Bool { value.isLess(than: other.value) }
    func isLessThanOrEqualTo(_ other: Self) -> Bool { value.isLessThanOrEqualTo(other.value) }
    func isTotallyOrdered(belowOrEqualTo other: Self) -> Bool { value.isTotallyOrdered(belowOrEqualTo: other.value) }
    mutating func formRemainder(dividingBy other: Self) { value.formRemainder(dividingBy: other.value) }
    mutating func formTruncatingRemainder(dividingBy other: Self) { value.formTruncatingRemainder(dividingBy: other.value) }
    mutating func formSquareRoot() { value.formSquareRoot() }
    mutating func addProduct(_ a: Self, _ b: Self) { value.addProduct(a.value, b.value) }
    mutating func round(_ rule: FloatingPointRoundingRule) { value.round(rule) }
    mutating func negate() { value.negate() }
    static func + (a: Self, b: Self) -> Self { Self(a.value + b.value) }
    static func - (a: Self, b: Self) -> Self { Self(a.value - b.value) }
    static func * (a: Self, b: Self) -> Self { Self(a.value * b.value) }
    static func / (a: Self, b: Self) -> Self { Self(a.value / b.value) }
    static func += (a: inout Self, b: Self) { a.value += b.value }
    static func -= (a: inout Self, b: Self) { a.value -= b.value }
    static func *= (a: inout Self, b: Self) { a.value *= b.value }
    static func /= (a: inout Self, b: Self) { a.value /= b.value }
    func distance(to other: Self) -> Self { Self(other.value - value) }
    func advanced(by amount: Self) -> Self { Self(value + amount.value) }
}
