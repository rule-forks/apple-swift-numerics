// ===--- Float16+Real.swift -----------------------------------*- swift -*-===//
//
// This source file is part of the Swift Numerics open source project
//
// Copyright (c) 2020 Apple Inc. and the Swift Numerics project authors
// Licensed under Apache License v2.0 with Runtime Library Exception
//
// See https://swift.org/LICENSE.txt for license information
//
// Changed by rule-forks from the original. The changes are in the history of this repository.
//
// ===----------------------------------------------------------------------===//

#if !((os(macOS) || targetEnvironment(macCatalyst)) && arch(x86_64))
    public import Numeric

    @available(macOS 11.0, iOS 14.0, tvOS 14.0, watchOS 7.0, *)
    extension Float16: Real {
        @inlinable
        public static func cos(_ x: Float16) -> Float16 {
            math.cos(x)
        }

        @inlinable
        public static func sin(_ x: Float16) -> Float16 {
            math.sin(x)
        }

        @inlinable
        public static func tan(_ x: Float16) -> Float16 {
            math.tan(x)
        }

        @inlinable
        public static func acos(_ x: Float16) -> Float16 {
            math.acos(x)
        }

        @inlinable
        public static func asin(_ x: Float16) -> Float16 {
            math.asin(x)
        }

        @inlinable
        public static func atan(_ x: Float16) -> Float16 {
            math.atan(x)
        }

        @inlinable
        public static func cosh(_ x: Float16) -> Float16 {
            math.cosh(x)
        }

        @inlinable
        public static func sinh(_ x: Float16) -> Float16 {
            math.sinh(x)
        }

        @inlinable
        public static func tanh(_ x: Float16) -> Float16 {
            math.tanh(x)
        }

        @inlinable
        public static func acosh(_ x: Float16) -> Float16 {
            math.acosh(x)
        }

        @inlinable
        public static func asinh(_ x: Float16) -> Float16 {
            math.asinh(x)
        }

        @inlinable
        public static func atanh(_ x: Float16) -> Float16 {
            math.atanh(x)
        }

        @inlinable
        public static func exp(_ x: Float16) -> Float16 {
            math.exp(x)
        }

        @inlinable
        public static func expMinusOne(_ x: Float16) -> Float16 {
            math.expm1(x)
        }

        @inlinable
        public static func log(_ x: Float16) -> Float16 {
            math.log(x)
        }

        @inlinable
        public static func log(onePlus x: Float16) -> Float16 {
            math.log1p(x)
        }

        @inlinable
        public static func erf(_ x: Float16) -> Float16 {
            math.erf(x)
        }

        @inlinable
        public static func erfc(_ x: Float16) -> Float16 {
            math.erfc(x)
        }

        @inlinable
        public static func exp2(_ x: Float16) -> Float16 {
            math.exp2(x)
        }

        @inlinable
        public static func exp10(_ x: Float16) -> Float16 {
            math.exp10(x)
        }

        @inlinable
        public static func hypot(_ x: Float16, _ y: Float16) -> Float16 {
            math.hypot(x, y)
        }

        @inlinable
        public static func gamma(_ x: Float16) -> Float16 {
            math.tgamma(x)
        }

        @inlinable
        public static func log2(_ x: Float16) -> Float16 {
            math.log2(x)
        }

        @inlinable
        public static func log10(_ x: Float16) -> Float16 {
            math.log10(x)
        }

        @inlinable
        public static func pow(_ x: Float16, _ y: Float16) -> Float16 {
            guard x >= 0 else { return .nan }
            if x == 0 && y == 0 { return .nan }
            return math.pow(x, y)
        }

        @inlinable
        public static func pow(_ x: Float16, _ n: Int) -> Float16 {
            let clamped = min(max(n, -0x10000), 0x10000) | (n & 1)
            return Float16(Double.math.pow(Double(x), Double(clamped)))
        }

        @inlinable
        public static func root(_ x: Float16, _ n: Int) -> Float16 {
            math.root(x, n)
        }

        @inlinable
        public static func atan2(y: Float16, x: Float16) -> Float16 {
            math.atan2(y, x)
        }

        #if !os(Windows)
            @inlinable
            public static func logGamma(_ x: Float16) -> Float16 {
                math.lgamma(x)
            }
        #endif

        @inlinable
        public static func _relaxedAdd(_ a: Float16, _ b: Float16) -> Float16 {
            Numeric.Relaxed.sum(a, b)
        }

        @inlinable
        public static func _relaxedMul(_ a: Float16, _ b: Float16) -> Float16 {
            Numeric.Relaxed.product(a, b)
        }
    }

#endif
