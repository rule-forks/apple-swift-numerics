// ===--- Polar.swift ------------------------------------------*- swift -*-===//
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

extension Complex {
    @_transparent
    public var length: RealType {
        let naive = lengthSquared
        guard naive.isNormal else { return carefulLength }
        return .sqrt(naive)
    }

    @usableFromInline
    internal var carefulLength: RealType {
        guard isFinite else { return .infinity }
        return .hypot(x, y)
    }

    @_transparent
    public var lengthSquared: RealType {
        x * x + y * y
    }

    @inlinable
    public var phase: RealType {
        guard isFinite && !isZero else { return .nan }
        return .atan2(y: y, x: x)
    }

    public var polar: (length: RealType, phase: RealType) {
        (length, phase)
    }

    @inlinable
    public init(length: RealType, phase: RealType) {
        if phase.isFinite {
            self = Complex(.cos(phase), .sin(phase)).multiplied(by: length)
        } else {
            precondition(
                length.isZero || length.isInfinite,
                "Either phase must be finite, or length must be zero or infinite."
            )
            self = Complex(length)
        }
    }
}
