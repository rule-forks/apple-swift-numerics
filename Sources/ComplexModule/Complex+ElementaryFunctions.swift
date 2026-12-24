// ===--- Complex+ElementaryFunctions.swift --------------------*- swift -*-===//
//
// This source file is part of the Swift Numerics open source project
//
// Copyright (c) 2019-2025 Apple Inc. and the Swift Numerics project authors
// Licensed under Apache License v2.0 with Runtime Library Exception
//
// See https://swift.org/LICENSE.txt for license information
// See https://swift.org/CONTRIBUTORS.txt for the list of Swift project authors
//
// Changed by rule-forks from the original. The changes are in the history of this repository.
//
// ===----------------------------------------------------------------------===//

// Implementation goals, in order of priority:
//
// 1. Get the branch cuts right. We should match Kahan's /Much Ado/
//    paper for finite values.
// 2. Have good relative accuracy in the complex norm.
// 3. Preserve sign symmetries where possible.
// 4. Handle the point at infinity consistently with basic operations.
//    This means diverging from what C and C++ do for non-finite inputs.
// 5. Get good componentwise accuracy /when possible/. I don't know how
//    to do that for all of these functions off the top of my head, and
//    I don't think that other libraries have tried to do so in general,
//    so this is a research project. We should not sacrifice 1-4 for it.
//    Note that multiplication and division don't even provide good
//    componentwise relative accuracy, so it's _totally OK_ to not get
//    it for these functions too. But: it's a dynamite long-term research
//    project.
// 6. Give the best performance we can. We should care about performance,
//    but with lower precedence than the other considerations.
//
// Except where derivations are given, the expressions used here are all
// adapted from Kahan's 1986 paper "Branch Cuts for Complex Elementary
// Functions; or: Much Ado About Nothing's Sign Bit".

public import RealModule

extension Complex: ElementaryFunctions {

    @inlinable
    public static func exp(_ z: Complex) -> Complex {
        guard z.isFinite else { return z }
        guard z.x < RealType.log(.greatestFiniteMagnitude) - 1 else {
            let halfScale = RealType.exp(z.x / 2)
            let phase = Complex(RealType.cos(z.y), RealType.sin(z.y))
            return phase.multiplied(by: halfScale).multiplied(by: halfScale)
        }
        return Complex(.cos(z.y), .sin(z.y)).multiplied(by: .exp(z.x))
    }

    @inlinable
    public static func expMinusOne(_ z: Complex) -> Complex {
        guard z.isFinite else { return z }
        guard z.x < RealType.log(.greatestFiniteMagnitude) - 1 else {
            let halfScale = RealType.exp(z.x / 2)
            let phase = Complex(RealType.cos(z.y), RealType.sin(z.y))
            return phase.multiplied(by: halfScale).multiplied(by: halfScale)
        }
        return Complex(
            Relaxed.multiplyAdd(.cos(z.y), .expMinusOne(z.x), .cosMinusOne(z.y)),
            .exp(z.x) * .sin(z.y)
        )
    }

    @inlinable
    public static func cosh(_ z: Complex) -> Complex {
        guard z.isFinite else { return z }
        guard z.x.magnitude < -RealType.log(.ulpOfOne) else {
            let phase = Complex(RealType.cos(z.y), RealType.sin(z.y))
            let firstScale = RealType.exp(z.x.magnitude / 2)
            let secondScale = firstScale / 2
            return phase.multiplied(by: firstScale).multiplied(by: secondScale)
        }
        return Complex(
            RealType.cosh(z.x) * RealType.cos(z.y),
            RealType.sinh(z.x) * RealType.sin(z.y)
        )
    }

    @inlinable
    public static func sinh(_ z: Complex) -> Complex {
        guard z.isFinite else { return z }
        guard z.x.magnitude < -RealType.log(.ulpOfOne) else {
            let phase = Complex(RealType.cos(z.y), RealType.sin(z.y))
            let firstScale = RealType.exp(z.x.magnitude / 2)
            let secondScale = RealType(signOf: z.x, magnitudeOf: firstScale / 2)
            return phase.multiplied(by: firstScale).multiplied(by: secondScale)
        }
        return Complex(
            RealType.sinh(z.x) * RealType.cos(z.y),
            RealType.cosh(z.x) * RealType.sin(z.y)
        )
    }

    @inlinable
    public static func tanh(_ z: Complex) -> Complex {
        guard z.isFinite else { return z }
        guard z.x.magnitude < -RealType.log(.ulpOfOne) else {
            return Complex(
                RealType(signOf: z.x, magnitudeOf: 1),
                RealType(signOf: z.y, magnitudeOf: 0)
            )
        }
        return sinh(z) / cosh(z)
    }

    @inlinable
    public static func cos(_ z: Complex) -> Complex {
        return cosh(Complex(-z.y, z.x))
    }

    @inlinable
    public static func sin(_ z: Complex) -> Complex {
        let w = sinh(Complex(-z.y, z.x))
        return Complex(w.y, -w.x)
    }

    @inlinable
    public static func tan(_ z: Complex) -> Complex {
        let w = tanh(Complex(-z.y, z.x))
        return Complex(w.y, -w.x)
    }

    @inlinable
    public static func log(_ z: Complex) -> Complex {
        guard z.isFinite && !z.isZero else { return .infinity }
        let θ = z.phase
        let u = max(z.x.magnitude, z.y.magnitude)
        let v = min(z.x.magnitude, z.y.magnitude)
        if u >= 1 || u >= Relaxed.multiplyAdd(u, u, v * v) {
            let r = v / u
            return Complex(.log(u) + .log(onePlus: r * r) / 2, θ)
        }
        let (a, b) = Augmented.product(u, u)
        let (c, d) = Augmented.product(v, v)
        var (s, e) = Augmented.sum(large: -1, small: a)
        s = (s + c) + e + b + d
        return Complex(.log(onePlus: s) / 2, θ)
    }

    @inlinable
    public static func log(onePlus z: Complex) -> Complex {
        guard 2 * z.x.magnitude < 1 && z.y.magnitude < 1 else { return log(1 + z) }
        let θ = (1 + z).phase
        let xp2 = Augmented.sum(large: 2, small: z.x)
        let a = Augmented.product(z.x, xp2.head)
        let y² = Augmented.product(z.y, z.y)
        let s = (a.head + y².head + a.tail + y².tail).addingProduct(z.x, xp2.tail)
        return Complex(.log(onePlus: s) / 2, θ)
    }

    @inlinable
    public static func acos(_ z: Complex) -> Complex {
        Complex(
            2 * RealType.atan2(y: sqrt(1 - z).real, x: sqrt(1 + z).real),
            RealType.asinh((sqrt(1 + z).conjugate * sqrt(1 - z)).imaginary)
        )
    }

    @inlinable
    public static func asin(_ z: Complex) -> Complex {
        Complex(
            RealType.atan2(y: z.x, x: (sqrt(1 - z) * sqrt(1 + z)).real),
            RealType.asinh((sqrt(1 - z).conjugate * sqrt(1 + z)).imaginary)
        )
    }

    @inlinable
    public static func atan(_ z: Complex) -> Complex {
        let w = atanh(Complex(-z.y, z.x))
        return Complex(w.y, -w.x)
    }

    @inlinable
    public static func acosh(_ z: Complex) -> Complex {
        Complex(
            RealType.asinh((sqrt(z - 1).conjugate * sqrt(z + 1)).real),
            2 * RealType.atan2(y: sqrt(z - 1).imaginary, x: sqrt(z + 1).real)
        )
    }

    @inlinable
    public static func asinh(_ z: Complex) -> Complex {
        let w = asin(Complex(-z.y, z.x))
        return Complex(w.y, -w.x)
    }

    @inlinable
    public static func atanh(_ z: Complex) -> Complex {
        (log(onePlus: z) - log(onePlus: -z)) / 2
    }

    @inlinable
    public static func pow(_ z: Complex, _ w: Complex) -> Complex {
        if z.isZero { return w.real > 0 ? zero : infinity }
        return exp(w * log(z))
    }

    @inlinable
    public static func pow(_ z: Complex, _ n: Int) -> Complex {
        if z.isZero { return n < 0 ? infinity : n == 0 ? one : zero }
        return exp(log(z).multiplied(by: RealType(n)))
    }

    @inlinable
    public static func sqrt(_ z: Complex) -> Complex {
        let lengthSquared = z.lengthSquared
        if lengthSquared.isNormal {
            let norm = RealType.sqrt(lengthSquared)
            let u = RealType.sqrt((norm + abs(z.x)) / 2)
            let v: RealType = z.y / (2 * u)
            return z.x.sign == .plus
                ? Complex(u, v)
                : Complex(abs(v), RealType(signOf: z.y, magnitudeOf: u))
        }
        if z.isZero { return Complex(0, z.y) }
        if !z.isFinite { return z }
        let scale = RealType.maximum(abs(z.x), abs(z.y))
        return Complex.sqrt(z.divided(by: scale)).multiplied(by: .sqrt(scale))
    }

    @inlinable
    public static func root(_ z: Complex, _ n: Int) -> Complex {
        if z.isZero { return .zero }
        return exp(log(z).divided(by: RealType(n)))
    }
}
