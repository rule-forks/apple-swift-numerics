import ComplexModule
import RealModule

Same(
    make: Input.init,
    show: \.text,
    causes: [],
    operations: [
        ("sine", { $0.real(.sine) }),
        ("cosine, and cosine minus one", { $0.real(.cosine) }),
        ("exponential", { $0.real(.exponential) }),
        ("logarithm", { $0.real(.logarithm) }),
        ("other trigonometry", { $0.real(.trigonometry) }),
        ("hyperbolic", { $0.real(.hyperbolic) }),
        ("error and gamma", { $0.real(.special) }),
        ("powers and roots", { $0.real(.powers) }),
        ("augmented, relaxed and tolerance", { $0.real(.arithmetic) }),
        ("complex exponential and logarithm", { $0.complex(.logarithm) }),
        ("complex hyperbolic and trigonometry", { $0.complex(.hyperbolic) }),
        ("complex inverses", { $0.complex(.inverse) }),
        ("complex powers and roots", { $0.complex(.powers) }),
        ("complex arithmetic and polar", { $0.complex(.arithmetic) }),
    ]
).run()
