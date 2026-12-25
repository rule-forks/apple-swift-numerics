# swift-numerics

Building this package gives a work under the AGPL 3.0 (`LICENSE`) or under rule.codes' commercial licence, sold at https://rule.codes.

A fork of `apple/swift-numerics`. Not affiliated with `apple`.

The API of Apple's [swift-numerics](https://github.com/apple/swift-numerics) 1.1.1, over rule.codes' [numeric](https://github.com/rule-codes/numeric).

Code that is written against Apple's library builds against this one when its manifest changes the lines below. The modules are still `Numerics`, `RealModule` and `ComplexModule`, and Apple's own tests pass against it, unchanged.

| Apple's name | What gives it here |
|---|---|
| The functions of `Real` and `ElementaryFunctions` on `Float`, `Double`, `Float16` and `Float80`, such as `Double.sin` and `Double.gamma` | `Numeric.Math` of rule.codes' numeric. Its sine, cosine, exponential and logarithm for `Float` and `Double` are its own; the others are the C library's. A result can differ from Apple's in the last bit |
| `Augmented` | `Numeric.Augmented`. When the caller of `sum(large:small:)` gives the smaller value first, which Apple's documentation leaves open, the tail here is still the exact error |
| `Relaxed`, for the four types | `Numeric.Relaxed` |
| The protocols `Real`, `RealFunctions`, `ElementaryFunctions` and `AlgebraicField`, with their default implementations; what `pow` gives for a negative base, for zero to the power zero and for a whole exponent | Apple's code: they are the shape its users conform to |
| `isApproximatelyEqual` | Apple's code: it takes the larger of the two tolerances, where rule.codes' tolerance adds them |
| `Complex` and its functions | Apple's code, over the names above. It works for each `Real` type, and it takes every value that is not finite as one point at infinity; rule.codes' complex number is over binary types and keeps infinity and NaN apart |

```swift
// Apple's package
.package(url: "https://github.com/apple/swift-numerics", from: "1.1.1")
.product(name: "Numerics", package: "swift-numerics")

// This fork
.package(url: "https://github.com/rule-forks/swift-numerics", branch: "main")
.product(name: "Numerics", package: "swift-numerics")
```

On Apple platforms the manifest also declares at least version 27 for each platform it builds for, because this package does:

```swift
platforms: [.macOS("27.0"), .iOS("27.0")]
```

SwiftPM names a package by the last part of its URL, which is the same for this fork and for Apple's package, so the `package:` names stay and only the URL changes. Where another dependency still takes `https://github.com/apple/swift-numerics`, the root package also sets a mirror, and SwiftPM fetches this fork in its place. SwiftPM reads the address with `.git` at its end as another one, so there is a line for each form:

```sh
swift package config set-mirror --original https://github.com/apple/swift-numerics --mirror https://github.com/rule-forks/swift-numerics
swift package config set-mirror --original https://github.com/apple/swift-numerics.git --mirror https://github.com/rule-forks/swift-numerics
```

A dependency that names a version of the upstream then takes this fork's `main` as well, because the root package names that branch. A scratch package on Linux with Swift 6.4.4 that also takes Apple's swift-algorithms 1.2.1 proved these lines on 25 December 2026: with both mirrors it builds and runs. Without them it builds with this fork as well, but SwiftPM warns that two addresses give one package name and that a later version will refuse this.

On Apple platforms a mirror helps only where the package that takes the original declares version 27 too: SwiftPM refuses a package that depends on one with a higher minimum version than its own. Most libraries declare a lower one, and such a library needs a fork of its own before it can stand beside this one there. Linux has no such limit.

Name the branch `main`: there are no version tags until rule.codes' packages have theirs. It builds with Swift 6.4 for Linux and for macOS, iOS, tvOS, watchOS and visionOS 27.

The fork's own tests, in `Fork Tests`, cover what Apple's tests do not reach: the parity of very large whole exponents, powers of negative bases, the poles of gamma, and complex values that are not finite. They pass against Apple's 1.1.1 too.

`Tests/Same Input` gives Apple's package and this one the same values, made from a seed, and compares each result of `RealModule` and `ComplexModule`, signs of zero included; `rule codes fork input` runs it. It allows the differences below and no other.

No rule.codes package depends on this one.

## What differs from swift-numerics

- behaviour `ElementaryFunctions`: a result for `Float` or `Double` can differ from Apple's by one unit in the last place, and `cosMinusOne`, which squares a sine, by three. Sine, cosine, exponential and logarithm are rule.codes' own here; Apple's package calls the C library, whose last digits also differ between systems.
- behaviour `Float16`: a result of a function of `Real` for `Float16` can differ from Apple's by one unit in the last place, and `cosMinusOne` by two. Apple's package computes in `Float` and rounds; here the function is computed in `Double`, and wherever the two were found to differ it gave the value nearer to the exact one. `cosMinusOne` is Apple's formula over the sine, so there either side can be the nearer one.
- behaviour `Complex`: the formulas are Apple's, over the functions above, so a result can differ where one of those differs: up to 5 units in the last place of its larger part, and more for a power or a root, as far as the logarithm in it is large. Neither side is always the nearer one.

## License

This package's own code is under AGPL 3.0 only, in `LICENSE`. rule.codes sells a commercial licence for it at https://rule.codes. The names, documentation, tests and the code marked above as Apple's are Apple's and the Swift Numerics project authors', under the Apache 2.0 licence with Runtime Library Exception in `LICENSE-APACHE`. Each file that comes from the upstream keeps its header, and a changed one says so.
