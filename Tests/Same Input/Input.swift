import RealModule

// One input is four values and a whole number for each floating-point type. The values cover the whole range, zero and
// its neighbours, multiples of pi, very large, subnormal, infinite and not a number.
struct Values<T: Real & BinaryFloatingPoint> where T.RawSignificand: FixedWidthInteger {
    let x, y, z, w: T
    let n: Int

    init(_ random: inout Random) {
        x = Self.value(&random)
        y = Self.value(&random)
        z = Self.value(&random)
        w = Self.value(&random)
        switch random.next() % 6 {
        case 0: n = Int(truncatingIfNeeded: random.next())
        case 1: n = random.pick([Int.min, Int.max, 0, 1, -1, 2, 3, (1 << 53) + 1, (1 << 24) + 1])
        default: n = random.number(-20...20)
        }
    }

    var text: String { "\(T.self) x=\(x) y=\(y) z=\(z) w=\(w) n=\(n)" }

    private static func value(_ random: inout Random) -> T {
        let sign: FloatingPointSign = random.next() & 1 == 0 ? .plus : .minus
        func make(_ exponent: UInt64, _ significand: UInt64) -> T {
            let mask = (T.RawSignificand(1) << T.significandBitCount) &- 1
            let bits = T.RawSignificand(truncatingIfNeeded: significand) & mask
            return T(sign: sign, exponentBitPattern: T.RawExponent(exponent), significandBitPattern: bits)
        }
        let exponents = UInt64(1) << T.exponentBitCount - 1
        let bias = exponents / 2
        let signed: T = sign == .plus ? 1 : -1
        switch random.next() % 12 {
        case 0, 1: return make(random.next() % exponents, random.next())
        case 2: return make(bias - random.next() % min(bias, 40), random.next())
        case 3, 4: return signed * T(random.next() % 1_000_000) / 20_000
        case 5:
            var x = signed * T.pi / 2 * T(random.next() % (random.next() & 1 == 0 ? 12 : 4000))
            for _ in 0..<(random.next() % 4) { x = random.next() & 1 == 0 ? x.nextUp : x.nextDown }
            return x
        case 6: return make(min(exponents - 1, bias + random.next() % bias), random.next())
        case 7: return make(0, random.next())
        case 8:
            let edge: T = random.pick([0, .infinity, .nan, 1, .leastNonzeroMagnitude, .leastNormalMagnitude, .greatestFiniteMagnitude, 2, 0.5])
            return sign == .plus ? edge : -edge
        case 9: return signed * (1 + signed * T(random.next() % 4096) * T.ulpOfOne)
        case 10: return signed * T(random.next() % 200) / (random.next() & 1 == 0 ? 1 : 2)
        default: return signed * T(random.next() % 1_000_000) / 1_000_000
        }
    }
}

struct Input {
    let half: Values<Float16>
    let single: Values<Float>
    let double: Values<Double>
    #if arch(x86_64) && os(Linux)
        let extended: Values<Float80>
    #endif

    init(_ random: inout Random) {
        half = Values(&random)
        single = Values(&random)
        double = Values(&random)
        // Last, so that a system without Float80 makes the same three before it.
        #if arch(x86_64) && os(Linux)
            extended = Values(&random)
        #endif
    }

    var text: String {
        var lines = [half.text, single.text, double.text]
        #if arch(x86_64) && os(Linux)
            lines.append(extended.text)
        #endif
        return lines.joined(separator: "\n")
    }

    func real(_ group: Group) -> String {
        var results = [group.results(half), group.results(single), group.results(double)]
        #if arch(x86_64) && os(Linux)
            results.append(group.results(extended))
        #endif
        return results.joined(separator: "\n")
    }

    func complex(_ group: ComplexGroup) -> String {
        var results = [group.results(half), group.results(single), group.results(double)]
        #if arch(x86_64) && os(Linux)
            results.append(group.results(extended))
        #endif
        return results.joined(separator: "\n")
    }
}
