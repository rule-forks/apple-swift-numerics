// ===--- Complex.swift ----------------------------------------*- swift -*-===//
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

@frozen
public struct Complex<RealType> where RealType: Real {

    @usableFromInline @inline(__always)
    internal var x: RealType

    @usableFromInline @inline(__always)
    internal var y: RealType

    @_transparent
    public init(_ real: RealType, _ imaginary: RealType) {
        x = real
        y = imaginary
    }
}

extension Complex: Sendable where RealType: Sendable {}

extension Complex {
    public var real: RealType {
        @_transparent
        get { isFinite ? x : .nan }

        @_transparent
        set { x = newValue }
    }

    public var imaginary: RealType {
        @_transparent
        get { isFinite ? y : .nan }

        @_transparent
        set { y = newValue }
    }

    public var rawStorage: (x: RealType, y: RealType) {
        @_transparent
        get { (x, y) }
        @_transparent
        set { (x, y) = newValue }
    }

    @available(*, deprecated, message: "Use rawStorage")
    @_transparent
    public var _rawX: RealType { x }

    @available(*, deprecated, message: "Use rawStorage")
    @_transparent
    public var _rawY: RealType { y }
}

extension Complex {
    @_transparent
    public static var i: Complex {
        Complex(0, 1)
    }

    @_transparent
    public static var infinity: Complex {
        Complex(.infinity, 0)
    }

    @_transparent
    public var isFinite: Bool {
        x.isFinite && y.isFinite
    }

    @_transparent
    public var isNormal: Bool {
        isFinite && (x.isNormal || y.isNormal)
    }

    @_transparent
    public var isSubnormal: Bool {
        isFinite && !isNormal && !isZero
    }

    @_transparent
    public var isZero: Bool {
        x == 0 && y == 0
    }

    @_transparent
    public var canonicalized: Self {
        if isZero { return .zero }
        if isFinite { return self.multiplied(by: 1) }
        return .infinity
    }
}

extension Complex {
    @inlinable
    public init(_ real: RealType) {
        self.init(real, 0)
    }

    @inlinable
    public init(imaginary: RealType) {
        self.init(0, imaginary)
    }
}

extension Complex where RealType: BinaryFloatingPoint {
    @inlinable
    public init<Other: BinaryFloatingPoint>(_ other: Complex<Other>) {
        self.init(RealType(other.x), RealType(other.y))
    }

    @inlinable
    public init?<Other: BinaryFloatingPoint>(exactly other: Complex<Other>) {
        guard let x = RealType(exactly: other.x),
            let y = RealType(exactly: other.y)
        else { return nil }
        self.init(x, y)
    }
}
