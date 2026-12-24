// ===--- AugmentedArithmetic.swift ----------------------------*- swift -*-===//
//
// This source file is part of the Swift Numerics open source project
//
// Copyright (c) 2020-2025 Apple Inc. and the Swift Numerics project authors
// Licensed under Apache License v2.0 with Runtime Library Exception
//
// See https://swift.org/LICENSE.txt for license information
//
// Changed by rule-forks from the original. The changes are in the history of this repository.
//
// ===----------------------------------------------------------------------===//

public import Numeric

public enum Augmented {}

extension Augmented {
    @inlinable
    public static func product<T: FloatingPoint>(
        _ a: T,
        _ b: T
    ) -> (head: T, tail: T) {
        Numeric.Augmented.product(a, b)
    }

    @inlinable
    public static func sum<T: FloatingPoint>(
        large a: T,
        small b: T
    ) -> (head: T, tail: T) {
        Numeric.Augmented.sum(large: a, small: b)
    }

    @inlinable
    public static func sum<T: FloatingPoint>(
        _ a: T,
        _ b: T
    ) -> (head: T, tail: T) {
        Numeric.Augmented.sum(a, b)
    }
}
