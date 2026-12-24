// ===--- Complex+AlgebraicField.swift -------------------------*- swift -*-===//
//
// This source file is part of the Swift Numerics open source project
//
// Copyright (c) 2019-2025 Apple Inc. and the Swift Numerics project authors
// Licensed under Apache License v2.0 with Runtime Library Exception
//
// See https://swift.org/LICENSE.txt for license information
//
// Changed by rule-forks from the original. The changes are in the history of this repository.
//
// ===----------------------------------------------------------------------===//

public import RealModule

extension Complex: AlgebraicField {
    @_transparent
    public static var one: Complex {
        Complex(1, 0)
    }

    @_transparent
    public var conjugate: Complex {
        Complex(x, -y)
    }

    @_transparent
    public static func /= (z: inout Complex, w: Complex) {
        z = z / w
    }

    @_transparent
    public static func / (z: Complex, w: Complex) -> Complex {
        let lenSq = w.lengthSquared
        guard lenSq.isNormal else { return rescaledDivide(z, w) }
        return z * w.conjugate.divided(by: lenSq)
    }

    @usableFromInline @_alwaysEmitIntoClient @inline(never)
    internal static func rescaledDivide(_ z: Complex, _ w: Complex) -> Complex {
        if w.isZero { return .infinity }
        if !w.isFinite { return .zero }
        if w.magnitude < .leastNormalMagnitude {
            let s = 1 / (RealType(RealType.radix) * .leastNormalMagnitude)
            let wʹ = w.multiplied(by: s)
            let zʹ = z.multiplied(by: s)
            return zʹ / wʹ
        }
        let s = RealType(
            sign: .plus,
            exponent: -3 * w.magnitude.exponent / 4,
            significand: 1
        )
        let wʹ = w.multiplied(by: s)
        let zʹ = z.multiplied(by: s)
        return zʹ * wʹ.conjugate.divided(by: wʹ.lengthSquared)
    }

    @inlinable
    public var normalized: Complex? {
        if length.isNormal {
            return self.divided(by: length)
        }
        if isZero || !isFinite {
            return nil
        }
        return self.divided(by: magnitude).normalized
    }

    @inlinable
    public var reciprocal: Complex? {
        let recip = 1 / self
        if recip.isNormal || isZero || !isFinite {
            return recip
        }
        return nil
    }

    @_transparent
    public static func _relaxedAdd(_ a: Self, _ b: Self) -> Self {
        Complex(Relaxed.sum(a.x, b.x), Relaxed.sum(a.y, b.y))
    }

    @_transparent
    public static func _relaxedMul(_ a: Self, _ b: Self) -> Self {
        Complex(
            Relaxed.sum(Relaxed.product(a.x, b.x), -Relaxed.product(a.y, b.y)),
            Relaxed.sum(Relaxed.product(a.x, b.y), Relaxed.product(a.y, b.x))
        )
    }
}
