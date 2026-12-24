// ===--- Float80+Real.swift -----------------------------------*- swift -*-===//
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

#if (arch(i386) || arch(x86_64)) && !os(Windows) && !os(Android)
    public import Numeric

    extension Float80: Real {
        @inlinable
        public static func cos(_ x: Float80) -> Float80 {
            math.cos(x)
        }

        @inlinable
        public static func sin(_ x: Float80) -> Float80 {
            math.sin(x)
        }

        @inlinable
        public static func tan(_ x: Float80) -> Float80 {
            math.tan(x)
        }

        @inlinable
        public static func acos(_ x: Float80) -> Float80 {
            math.acos(x)
        }

        @inlinable
        public static func asin(_ x: Float80) -> Float80 {
            math.asin(x)
        }

        @inlinable
        public static func atan(_ x: Float80) -> Float80 {
            math.atan(x)
        }

        @inlinable
        public static func cosh(_ x: Float80) -> Float80 {
            math.cosh(x)
        }

        @inlinable
        public static func sinh(_ x: Float80) -> Float80 {
            math.sinh(x)
        }

        @inlinable
        public static func tanh(_ x: Float80) -> Float80 {
            math.tanh(x)
        }

        @inlinable
        public static func acosh(_ x: Float80) -> Float80 {
            math.acosh(x)
        }

        @inlinable
        public static func asinh(_ x: Float80) -> Float80 {
            math.asinh(x)
        }

        @inlinable
        public static func atanh(_ x: Float80) -> Float80 {
            math.atanh(x)
        }

        @inlinable
        public static func exp(_ x: Float80) -> Float80 {
            math.exp(x)
        }

        @inlinable
        public static func expMinusOne(_ x: Float80) -> Float80 {
            math.expm1(x)
        }

        @inlinable
        public static func log(_ x: Float80) -> Float80 {
            math.log(x)
        }

        @inlinable
        public static func log(onePlus x: Float80) -> Float80 {
            math.log1p(x)
        }

        @inlinable
        public static func erf(_ x: Float80) -> Float80 {
            math.erf(x)
        }

        @inlinable
        public static func erfc(_ x: Float80) -> Float80 {
            math.erfc(x)
        }

        @inlinable
        public static func exp2(_ x: Float80) -> Float80 {
            math.exp2(x)
        }

        @inlinable
        public static func hypot(_ x: Float80, _ y: Float80) -> Float80 {
            math.hypot(x, y)
        }

        @inlinable
        public static func gamma(_ x: Float80) -> Float80 {
            math.tgamma(x)
        }

        @inlinable
        public static func log2(_ x: Float80) -> Float80 {
            math.log2(x)
        }

        @inlinable
        public static func log10(_ x: Float80) -> Float80 {
            math.log10(x)
        }

        @inlinable
        public static func pow(_ x: Float80, _ y: Float80) -> Float80 {
            guard x >= 0 else { return .nan }
            if x == 0 && y == 0 { return .nan }
            return math.pow(x, y)
        }

        @inlinable
        public static func pow(_ x: Float80, _ n: Int) -> Float80 {
            math.pow(x, Float80(n))
        }

        @inlinable
        public static func root(_ x: Float80, _ n: Int) -> Float80 {
            math.root(x, n)
        }

        @inlinable
        public static func atan2(y: Float80, x: Float80) -> Float80 {
            math.atan2(y, x)
        }

        @inlinable
        public static func logGamma(_ x: Float80) -> Float80 {
            math.lgamma(x)
        }

        @inlinable
        public static func _relaxedAdd(_ a: Float80, _ b: Float80) -> Float80 {
            Numeric.Relaxed.sum(a, b)
        }

        @inlinable
        public static func _relaxedMul(_ a: Float80, _ b: Float80) -> Float80 {
            Numeric.Relaxed.product(a, b)
        }
    }
#endif
