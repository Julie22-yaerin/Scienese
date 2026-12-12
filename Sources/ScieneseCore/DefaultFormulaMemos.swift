import Foundation

public enum DefaultFormulaMemos {
    public static let all: [FormulaMemo] = [
        // MARK: - High School Chemistry
        FormulaMemo(
            trigger: "PV",
            formula: "PV = nRT",
            title: "Ideal Gas Law",
            subject: .chemistry,
            notes: "Pressure × Volume = moles × R × Temperature (K)",
            isBuiltIn: true
        ),
        FormulaMemo(
            trigger: "P1V1",
            formula: "P₁V₁ / T₁ = P₂V₂ / T₂",
            title: "Combined Gas Law",
            subject: .chemistry,
            notes: "Relates pressure, volume, and Kelvin temperature",
            isBuiltIn: true
        ),
        FormulaMemo(
            trigger: "C1V1",
            formula: "C₁V₁ = C₂V₂",
            title: "Dilution Formula",
            subject: .chemistry,
            notes: "Concentration and volume before and after dilution",
            isBuiltIn: true
        ),
        FormulaMemo(
            trigger: "M1V1",
            formula: "M₁V₁ = M₂V₂",
            title: "Molarity Dilution Formula",
            subject: .chemistry,
            notes: "Molarity dilution equation",
            isBuiltIn: true
        ),
        FormulaMemo(
            trigger: "n=m",
            formula: "n = m / M",
            title: "Moles from Mass",
            subject: .chemistry,
            notes: "moles = mass (g) / molar mass (g·mol⁻¹)",
            isBuiltIn: true
        ),
        FormulaMemo(
            trigger: "C=n",
            formula: "C = n / V",
            title: "Molar Concentration",
            subject: .chemistry,
            notes: "Molarity = moles / volume (L)",
            isBuiltIn: true
        ),
        FormulaMemo(
            trigger: "pH",
            formula: "pH = -log[H⁺]",
            title: "pH Definition",
            subject: .chemistry,
            notes: "Acidity from hydrogen ion concentration",
            isBuiltIn: true
        ),
        FormulaMemo(
            trigger: "pOH",
            formula: "pOH = -log[OH⁻]",
            title: "pOH Definition",
            subject: .chemistry,
            notes: "Basicity from hydroxide ion concentration",
            isBuiltIn: true
        ),
        FormulaMemo(
            trigger: "pH+pOH",
            formula: "pH + pOH = 14",
            title: "Water Auto-Ionization pH Sum",
            subject: .chemistry,
            notes: "At 25 °C",
            isBuiltIn: true
        ),
        FormulaMemo(
            trigger: "Kw",
            formula: "Kw = [H⁺][OH⁻] = 1.0 × 10⁻¹⁴",
            title: "Ion Product of Water",
            subject: .chemistry,
            notes: "At 25 °C",
            isBuiltIn: true
        ),
        FormulaMemo(
            trigger: "Hend",
            formula: "pH = pKₐ + log([A⁻]/[HA])",
            title: "Henderson–Hasselbalch Equation",
            subject: .chemistry,
            notes: "Buffer solution pH",
            isBuiltIn: true
        ),
        FormulaMemo(
            trigger: "q=mc",
            formula: "q = mcΔT",
            title: "Heat Energy (Calorimetry)",
            subject: .chemistry,
            notes: "q (J or kJ) = mass × specific heat × ΔT",
            isBuiltIn: true
        ),
        FormulaMemo(
            trigger: "dG=",
            formula: "ΔG = ΔH - TΔS",
            title: "Gibbs Free Energy",
            subject: .chemistry,
            notes: "Spontaneity when ΔG < 0",
            isBuiltIn: true
        ),
        FormulaMemo(
            trigger: "dH=",
            formula: "ΔH°rxn = ΣΔH°f(products) - ΣΔH°f(reactants)",
            title: "Standard Enthalpy of Reaction",
            subject: .chemistry,
            notes: "Hess's Law / heats of formation (kJ·mol⁻¹)",
            isBuiltIn: true
        ),
        FormulaMemo(
            trigger: "Ecell",
            formula: "E°cell = E°cathode - E°anode",
            title: "Standard Cell Potential",
            subject: .chemistry,
            notes: "Galvanic/electrochemical cell voltage",
            isBuiltIn: true
        ),

        // MARK: - High School Physics
        FormulaMemo(
            trigger: "F=ma",
            formula: "F = ma",
            title: "Newton's Second Law",
            subject: .physics,
            notes: "Net force = mass × acceleration",
            isBuiltIn: true
        ),
        FormulaMemo(
            trigger: "KE",
            formula: "KE = ½mv²",
            title: "Kinetic Energy",
            subject: .physics,
            notes: "Energy of motion (J)",
            isBuiltIn: true
        ),
        FormulaMemo(
            trigger: "PE",
            formula: "PE = mgh",
            title: "Gravitational Potential Energy",
            subject: .physics,
            notes: "g ≈ 9.8 m·s⁻²",
            isBuiltIn: true
        ),
        FormulaMemo(
            trigger: "W=Fd",
            formula: "W = Fd cos(θ)",
            title: "Mechanical Work",
            subject: .physics,
            notes: "Force × displacement × cos(angle)",
            isBuiltIn: true
        ),
        FormulaMemo(
            trigger: "p=mv",
            formula: "p = mv",
            title: "Linear Momentum",
            subject: .physics,
            notes: "kg·m·s⁻¹",
            isBuiltIn: true
        ),
        FormulaMemo(
            trigger: "vf=",
            formula: "v = v₀ + at",
            title: "Kinematics Equation 1",
            subject: .physics,
            notes: "Velocity as a function of time",
            isBuiltIn: true
        ),
        FormulaMemo(
            trigger: "dx=",
            formula: "Δx = v₀t + ½at²",
            title: "Kinematics Equation 2",
            subject: .physics,
            notes: "Displacement with constant acceleration",
            isBuiltIn: true
        ),
        FormulaMemo(
            trigger: "v2=",
            formula: "v² = v₀² + 2aΔx",
            title: "Kinematics Equation 3",
            subject: .physics,
            notes: "Time-independent kinematics equation",
            isBuiltIn: true
        ),
        FormulaMemo(
            trigger: "Fc",
            formula: "Fc = mv² / r",
            title: "Centripetal Force",
            subject: .physics,
            notes: "Uniform circular motion",
            isBuiltIn: true
        ),
        FormulaMemo(
            trigger: "Fg",
            formula: "Fg = Gm₁m₂ / r²",
            title: "Newton's Law of Universal Gravitation",
            subject: .physics,
            notes: "G = 6.674 × 10⁻¹¹ N·m²·kg⁻²",
            isBuiltIn: true
        ),
        FormulaMemo(
            trigger: "Fe",
            formula: "Fe = k|q₁q₂| / r²",
            title: "Coulomb's Law",
            subject: .physics,
            notes: "Electrostatic force between two charges",
            isBuiltIn: true
        ),
        FormulaMemo(
            trigger: "V=IR",
            formula: "V = IR",
            title: "Ohm's Law",
            subject: .physics,
            notes: "Voltage = Current × Resistance (Ω)",
            isBuiltIn: true
        ),
        FormulaMemo(
            trigger: "P=IV",
            formula: "P = IV = I²R = V² / R",
            title: "Electrical Power",
            subject: .physics,
            notes: "Watts (J·s⁻¹)",
            isBuiltIn: true
        ),
        FormulaMemo(
            trigger: "v=fl",
            formula: "v = fλ",
            title: "Wave Speed Equation",
            subject: .physics,
            notes: "Speed = frequency × wavelength",
            isBuiltIn: true
        ),
        FormulaMemo(
            trigger: "n1sin",
            formula: "n₁ sin(θ₁) = n₂ sin(θ₂)",
            title: "Snell's Law",
            subject: .physics,
            notes: "Refraction of light",
            isBuiltIn: true
        ),
        FormulaMemo(
            trigger: "T=2pi",
            formula: "T = 2π√(L/g)",
            title: "Simple Pendulum Period",
            subject: .physics,
            notes: "Period depends on length L and gravity g",
            isBuiltIn: true
        ),
        FormulaMemo(
            trigger: "E=mc",
            formula: "E = mc²",
            title: "Mass–Energy Equivalence",
            subject: .physics,
            notes: "Einstein's relativity equation",
            isBuiltIn: true
        ),
        FormulaMemo(
            trigger: "E=hf",
            formula: "E = hf = hc / λ",
            title: "Photon Energy",
            subject: .physics,
            notes: "Planck–Einstein relation",
            isBuiltIn: true
        ),

        // MARK: - High School Math
        FormulaMemo(
            trigger: "a2+b2",
            formula: "a² + b² = c²",
            title: "Pythagorean Theorem",
            subject: .math,
            notes: "Right triangle sides and hypotenuse",
            isBuiltIn: true
        ),
        FormulaMemo(
            trigger: "quad",
            formula: "x = (-b ± √(b² - 4ac)) / 2a",
            title: "Quadratic Formula",
            subject: .math,
            notes: "Roots of ax² + bx + c = 0",
            isBuiltIn: true
        ),
        FormulaMemo(
            trigger: "slope",
            formula: "m = (y₂ - y₁) / (x₂ - x₁)",
            title: "Slope Formula",
            subject: .math,
            notes: "Rate of change between two points",
            isBuiltIn: true
        ),
        FormulaMemo(
            trigger: "dist",
            formula: "d = √((x₂ - x₁)² + (y₂ - y₁)²)",
            title: "Distance Formula",
            subject: .math,
            notes: "Euclidean distance in 2D",
            isBuiltIn: true
        ),
        FormulaMemo(
            trigger: "y=mx",
            formula: "y = mx + b",
            title: "Slope–Intercept Form",
            subject: .math,
            notes: "Linear equation",
            isBuiltIn: true
        ),
        FormulaMemo(
            trigger: "Acircle",
            formula: "A = πr²",
            title: "Area of a Circle",
            subject: .math,
            notes: "Radius r",
            isBuiltIn: true
        ),
        FormulaMemo(
            trigger: "Ccircle",
            formula: "C = 2πr",
            title: "Circumference of a Circle",
            subject: .math,
            notes: "Radius r",
            isBuiltIn: true
        ),
        FormulaMemo(
            trigger: "Vsphere",
            formula: "V = (4/3)πr³",
            title: "Volume of a Sphere",
            subject: .math,
            notes: "Radius r",
            isBuiltIn: true
        ),
        FormulaMemo(
            trigger: "sin2+cos2",
            formula: "sin²(θ) + cos²(θ) = 1",
            title: "Pythagorean Trigonometric Identity",
            subject: .math,
            notes: "Fundamental trig identity",
            isBuiltIn: true
        ),
        FormulaMemo(
            trigger: "lawofcos",
            formula: "c² = a² + b² - 2ab cos(C)",
            title: "Law of Cosines",
            subject: .math,
            notes: "General triangle side-angle relation",
            isBuiltIn: true
        ),
        FormulaMemo(
            trigger: "lawofsin",
            formula: "a / sin(A) = b / sin(B) = c / sin(C)",
            title: "Law of Sines",
            subject: .math,
            notes: "General triangle ratios",
            isBuiltIn: true
        ),
        FormulaMemo(
            trigger: "compound",
            formula: "A = P(1 + r/n)ⁿᵗ",
            title: "Compound Interest",
            subject: .math,
            notes: "Principal P, rate r, compounds n, time t",
            isBuiltIn: true
        ),
        FormulaMemo(
            trigger: "an=",
            formula: "aₙ = a₁ + (n - 1)d",
            title: "Arithmetic Sequence",
            subject: .math,
            notes: "nth term with common difference d",
            isBuiltIn: true
        ),
        FormulaMemo(
            trigger: "Sn=",
            formula: "Sₙ = n(a₁ + aₙ) / 2",
            title: "Arithmetic Series Sum",
            subject: .math,
            notes: "Sum of first n terms",
            isBuiltIn: true
        )
    ]
}
