// ===--- Float+Real.swift -------------------------------------*- swift -*-===//
//
// This source file is part of the Swift Numerics open source project
//
// Copyright (c) 2019 Apple Inc. and the Swift Numerics project authors
// Licensed under Apache License v2.0 with Runtime Library Exception
//
// See https://swift.org/LICENSE.txt for license information
//
// Changed by rule-forks from the original. The changes are in the history of this repository.
//
// ===----------------------------------------------------------------------===//

public import Numeric

extension Float: Real {
    @inlinable
    public static func cos(_ x: Float) -> Float {
        math.cos(x)
    }

    @inlinable
    public static func sin(_ x: Float) -> Float {
        math.sin(x)
    }

    @inlinable
    public static func tan(_ x: Float) -> Float {
        math.tan(x)
    }

    @inlinable
    public static func acos(_ x: Float) -> Float {
        math.acos(x)
    }

    @inlinable
    public static func asin(_ x: Float) -> Float {
        math.asin(x)
    }

    @inlinable
    public static func atan(_ x: Float) -> Float {
        math.atan(x)
    }

    @inlinable
    public static func cosh(_ x: Float) -> Float {
        math.cosh(x)
    }

    @inlinable
    public static func sinh(_ x: Float) -> Float {
        math.sinh(x)
    }

    @inlinable
    public static func tanh(_ x: Float) -> Float {
        math.tanh(x)
    }

    @inlinable
    public static func acosh(_ x: Float) -> Float {
        math.acosh(x)
    }

    @inlinable
    public static func asinh(_ x: Float) -> Float {
        math.asinh(x)
    }

    @inlinable
    public static func atanh(_ x: Float) -> Float {
        math.atanh(x)
    }

    @inlinable
    public static func exp(_ x: Float) -> Float {
        math.exp(x)
    }

    @inlinable
    public static func expMinusOne(_ x: Float) -> Float {
        math.expm1(x)
    }

    @inlinable
    public static func log(_ x: Float) -> Float {
        math.log(x)
    }

    @inlinable
    public static func log(onePlus x: Float) -> Float {
        math.log1p(x)
    }

    @inlinable
    public static func erf(_ x: Float) -> Float {
        math.erf(x)
    }

    @inlinable
    public static func erfc(_ x: Float) -> Float {
        math.erfc(x)
    }

    @inlinable
    public static func exp2(_ x: Float) -> Float {
        math.exp2(x)
    }

    #if os(macOS) || os(iOS) || os(tvOS) || os(watchOS)
        @inlinable
        public static func exp10(_ x: Float) -> Float {
            math.exp10(x)
        }
    #endif

    @inlinable
    public static func hypot(_ x: Float, _ y: Float) -> Float {
        math.hypot(x, y)
    }

    @inlinable
    public static func gamma(_ x: Float) -> Float {
        math.tgamma(x)
    }

    @inlinable
    public static func log2(_ x: Float) -> Float {
        math.log2(x)
    }

    @inlinable
    public static func log10(_ x: Float) -> Float {
        math.log10(x)
    }

    @inlinable
    public static func pow(_ x: Float, _ y: Float) -> Float {
        guard x >= 0 else { return .nan }
        if x == 0 && y == 0 { return .nan }
        return math.pow(x, y)
    }

    @inlinable
    public static func pow(_ x: Float, _ n: Int) -> Float {
        if let y = Float(exactly: n) {
            return math.pow(x, y)
        }
        let mask = Int(truncatingIfNeeded: 0xffffff)
        let round = n < 0 ? mask : 0
        let high = (n &+ round) & ~mask
        let low = n &- high
        return math.pow(x, Float(low)) * math.pow(x, Float(high))
    }

    @inlinable
    public static func root(_ x: Float, _ n: Int) -> Float {
        math.root(x, n)
    }

    @inlinable
    public static func atan2(y: Float, x: Float) -> Float {
        math.atan2(y, x)
    }

    #if !os(Windows)
        @inlinable
        public static func logGamma(_ x: Float) -> Float {
            math.lgamma(x)
        }
    #endif

    @inlinable
    public static func _relaxedAdd(_ a: Float, _ b: Float) -> Float {
        Numeric.Relaxed.sum(a, b)
    }

    @inlinable
    public static func _relaxedMul(_ a: Float, _ b: Float) -> Float {
        Numeric.Relaxed.product(a, b)
    }
}
