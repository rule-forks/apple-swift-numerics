// ===--- Double+Real.swift ------------------------------------*- swift -*-===//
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

public import Numeric

extension Double: Real {
    @inlinable
    public static func cos(_ x: Double) -> Double {
        math.cos(x)
    }

    @inlinable
    public static func sin(_ x: Double) -> Double {
        math.sin(x)
    }

    @inlinable
    public static func tan(_ x: Double) -> Double {
        math.tan(x)
    }

    @inlinable
    public static func acos(_ x: Double) -> Double {
        math.acos(x)
    }

    @inlinable
    public static func asin(_ x: Double) -> Double {
        math.asin(x)
    }

    @inlinable
    public static func atan(_ x: Double) -> Double {
        math.atan(x)
    }

    @inlinable
    public static func cosh(_ x: Double) -> Double {
        math.cosh(x)
    }

    @inlinable
    public static func sinh(_ x: Double) -> Double {
        math.sinh(x)
    }

    @inlinable
    public static func tanh(_ x: Double) -> Double {
        math.tanh(x)
    }

    @inlinable
    public static func acosh(_ x: Double) -> Double {
        math.acosh(x)
    }

    @inlinable
    public static func asinh(_ x: Double) -> Double {
        math.asinh(x)
    }

    @inlinable
    public static func atanh(_ x: Double) -> Double {
        math.atanh(x)
    }

    @inlinable
    public static func exp(_ x: Double) -> Double {
        math.exp(x)
    }

    @inlinable
    public static func expMinusOne(_ x: Double) -> Double {
        math.expm1(x)
    }

    @inlinable
    public static func log(_ x: Double) -> Double {
        math.log(x)
    }

    @inlinable
    public static func log(onePlus x: Double) -> Double {
        math.log1p(x)
    }

    @inlinable
    public static func erf(_ x: Double) -> Double {
        math.erf(x)
    }

    @inlinable
    public static func erfc(_ x: Double) -> Double {
        math.erfc(x)
    }

    @inlinable
    public static func exp2(_ x: Double) -> Double {
        math.exp2(x)
    }

    #if os(macOS) || os(iOS) || os(tvOS) || os(watchOS)
        @inlinable
        public static func exp10(_ x: Double) -> Double {
            math.exp10(x)
        }
    #endif

    @inlinable
    public static func hypot(_ x: Double, _ y: Double) -> Double {
        math.hypot(x, y)
    }

    @inlinable
    public static func gamma(_ x: Double) -> Double {
        math.tgamma(x)
    }

    @inlinable
    public static func log2(_ x: Double) -> Double {
        math.log2(x)
    }

    @inlinable
    public static func log10(_ x: Double) -> Double {
        math.log10(x)
    }

    @inlinable
    public static func pow(_ x: Double, _ y: Double) -> Double {
        guard x >= 0 else { return .nan }
        if x == 0 && y == 0 { return .nan }
        return math.pow(x, y)
    }

    @inlinable
    public static func pow(_ x: Double, _ n: Int) -> Double {
        if let y = Double(exactly: n) { return math.pow(x, y) }
        let mask = Int(truncatingIfNeeded: UInt32.max)
        let round = n < 0 ? mask : 0
        let high = (n &+ round) & ~mask
        let low = n &- high
        return math.pow(x, Double(low)) * math.pow(x, Double(high))
    }

    @inlinable
    public static func root(_ x: Double, _ n: Int) -> Double {
        math.root(x, n)
    }

    @inlinable
    public static func atan2(y: Double, x: Double) -> Double {
        math.atan2(y, x)
    }

    #if !os(Windows)
        @inlinable
        public static func logGamma(_ x: Double) -> Double {
            math.lgamma(x)
        }
    #endif

    @inlinable
    public static func _relaxedAdd(_ a: Double, _ b: Double) -> Double {
        Numeric.Relaxed.sum(a, b)
    }

    @inlinable
    public static func _relaxedMul(_ a: Double, _ b: Double) -> Double {
        Numeric.Relaxed.product(a, b)
    }
}
