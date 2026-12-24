// ===--- Complex+Hashable.swift -------------------------------*- swift -*-===//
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

extension Complex: Hashable {
    @_transparent
    public static func == (a: Complex, b: Complex) -> Bool {
        guard a.isFinite || b.isFinite else { return true }
        return a.x == b.x && a.y == b.y
    }

    @_transparent
    public func hash(into hasher: inout Hasher) {
        if isFinite {
            hasher.combine(x)
            hasher.combine(y)
        } else {
            hasher.combine(RealType.infinity)
        }
    }
}
