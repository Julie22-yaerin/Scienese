import Foundation
import ScieneseCore

var failures = 0
var passed = 0

func expectEqual<T: Equatable>(_ actual: T, _ expected: T, _ label: String = "", file: String = #file, line: Int = #line) {
    if actual == expected {
        passed += 1
    } else {
        failures += 1
        print("FAIL [\(URL(fileURLWithPath: file).lastPathComponent):\(line)] \(label): expected \(expected), got \(actual)")
    }
}

func expectNil<T>(_ actual: T?, _ label: String = "", file: String = #file, line: Int = #line) {
    if actual == nil {
        passed += 1
    } else {
        failures += 1
        print("FAIL [\(URL(fileURLWithPath: file).lastPathComponent):\(line)] \(label): expected nil, got \(String(describing: actual))")
    }
}

let engine = ExpansionEngine()

// 1. User's explicit example & chemical formulas
expectEqual(engine.match(token: "A2SO4")?.replacement, "A₂SO₄", "A2SO4")
expectEqual(engine.match(token: "H2SO4")?.replacement, "H₂SO₄", "H2SO4")
expectEqual(engine.match(token: "H2O")?.replacement, "H₂O", "H2O")
expectEqual(engine.match(token: "CO2")?.replacement, "CO₂", "CO2")
expectEqual(engine.match(token: "C6H12O6")?.replacement, "C₆H₁₂O₆", "C6H12O6")
expectEqual(engine.match(token: "Al2(SO4)3")?.replacement, "Al₂(SO₄)₃", "Al2(SO4)3")
expectEqual(engine.match(token: "Ca(OH)2")?.replacement, "Ca(OH)₂", "Ca(OH)2")
expectEqual(engine.match(token: "(NH4)2SO4")?.replacement, "(NH₄)₂SO₄", "(NH4)2SO4")
expectEqual(engine.match(token: "2H2O")?.replacement, "2H₂O", "2H2O")
expectEqual(engine.match(token: "O2")?.replacement, "O₂", "O2")
expectEqual(engine.match(token: "Fe2O3")?.replacement, "Fe₂O₃", "Fe2O3")

// 2. Hydrates, state symbols & ions
expectEqual(engine.match(token: "CuSO4.5H2O")?.replacement, "CuSO₄·5H₂O", "CuSO4.5H2O")
expectEqual(engine.match(token: "Na2CO3*10H2O")?.replacement, "Na₂CO₃·10H₂O", "Na2CO3*10H2O")
expectEqual(engine.match(token: "CaCO3(s)")?.replacement, "CaCO₃(s)", "CaCO3(s)")
expectEqual(engine.match(token: "H2O(l)")?.replacement, "H₂O(l)", "H2O(l)")
expectEqual(engine.match(token: "CO2(g)")?.replacement, "CO₂(g)", "CO2(g)")
expectEqual(engine.match(token: "H2SO4(aq)")?.replacement, "H₂SO₄(aq)", "H2SO4(aq)")
expectEqual(engine.match(token: "Fe^3+")?.replacement, "Fe³⁺", "Fe^3+")
expectEqual(engine.match(token: "SO4^2-")?.replacement, "SO₄²⁻", "SO4^2-")
expectEqual(engine.match(token: "Fe3+")?.replacement, "Fe³⁺", "Fe3+")
expectEqual(engine.match(token: "Ca2+")?.replacement, "Ca²⁺", "Ca2+")
expectEqual(engine.match(token: "SO42-")?.replacement, "SO₄²⁻", "SO42-")
expectEqual(engine.match(token: "NH4+")?.replacement, "NH₄⁺", "NH4+")
expectEqual(engine.match(token: "OH-")?.replacement, "OH⁻", "OH-")
expectEqual(engine.match(token: "H3O+")?.replacement, "H₃O⁺", "H3O+")
expectEqual(engine.match(token: "[Cu(NH3)4]2+")?.replacement, "[Cu(NH₃)₄]²⁺", "[Cu(NH3)4]2+")
expectEqual(engine.match(token: "[Fe(CN)6]^3-")?.replacement, "[Fe(CN)₆]³⁻", "[Fe(CN)6]^3-")

// 3. Isotopes & scientific scripts
expectEqual(engine.match(token: "^14C")?.replacement, "¹⁴C", "^14C")
expectEqual(engine.match(token: "^235U")?.replacement, "²³⁵U", "^235U")
expectEqual(engine.match(token: "^14_6C")?.replacement, "¹⁴₆C", "^14_6C")
expectEqual(engine.match(token: "10^-5")?.replacement, "10⁻⁵", "10^-5")
expectEqual(engine.match(token: "m^2")?.replacement, "m²", "m^2")
expectEqual(engine.match(token: "cm^3")?.replacement, "cm³", "cm^3")
expectEqual(engine.match(token: "K_a")?.replacement, "Kₐ", "K_a")
expectEqual(engine.match(token: "K_sp")?.replacement, "Kₛₚ", "K_sp")

// 4. Equilibrium, evaporate/crystallization, groups, kilojoules, math & physics
expectEqual(engine.match(token: "<=>")?.replacement, "⇌", "<=>")
expectEqual(engine.match(token: "<->")?.replacement, "⇌", "<->")
expectEqual(engine.match(token: "eq")?.replacement, "⇌", "eq")
expectEqual(engine.match(token: "equil")?.replacement, "⇌", "equil")
expectEqual(engine.match(token: "\\eq")?.replacement, "⇌", "\\eq")
expectEqual(engine.match(token: "->")?.replacement, "→", "->")
expectEqual(engine.match(token: "<-")?.replacement, "←", "<-")
expectEqual(engine.match(token: "<-->")?.replacement, "↔", "<-->")
expectEqual(engine.match(token: "deltaH")?.replacement, "ΔH", "deltaH")
expectEqual(engine.match(token: "degC")?.replacement, "°C", "degC")
expectEqual(engine.match(token: "mol-1")?.replacement, "mol⁻¹", "mol-1")
expectEqual(engine.match(token: "\\gas")?.replacement, "↑", "\\gas")
expectEqual(engine.match(token: "\\ppt")?.replacement, "↓", "\\ppt")
expectEqual(engine.match(token: "evap")?.replacement, "↑", "evap")
expectEqual(engine.match(token: "cryst")?.replacement, "↓", "cryst")
expectEqual(engine.match(token: "[SO4]2-")?.replacement, "[SO₄]²⁻", "[SO4]2-")
expectEqual(engine.match(token: "[SO4]2")?.replacement, "[SO₄]₂", "[SO4]2")
expectEqual(engine.match(token: "[SO4]^2")?.replacement, "[SO₄]²", "[SO4]^2")
expectEqual(engine.match(token: "kj")?.replacement, "kJ", "kj")
expectEqual(engine.match(token: "kJ/mol")?.replacement, "kJ·mol⁻¹", "kJ/mol")

// Math & Physics
expectEqual(engine.match(token: "x^2")?.replacement, "x²", "x^2")
expectEqual(engine.match(token: "v_0")?.replacement, "v₀", "v_0")
expectEqual(engine.match(token: "sqrt")?.replacement, "√", "sqrt")
expectEqual(engine.match(token: "pi")?.replacement, "π", "pi")
expectEqual(engine.match(token: "m/s2")?.replacement, "m·s⁻²", "m/s2")
expectEqual(engine.match(token: "ohm")?.replacement, "Ω", "ohm")
expectEqual(engine.match(token: "eps0")?.replacement, "ε₀", "eps0")

// 4b. Formula Memo Tab suggestions (Chemistry, Math, Physics)
let pvSuggestions = engine.suggestMemos(for: "PV")
expectEqual(pvSuggestions.first?.formula, "PV = nRT", "PV memo suggestion")
let keSuggestions = engine.suggestMemos(for: "KE")
expectEqual(keSuggestions.first?.formula, "KE = ½mv²", "KE memo suggestion")
let pythSuggestions = engine.suggestMemos(for: "a2+b2")
expectEqual(pythSuggestions.first?.formula, "a² + b² = c²", "Pythagorean memo suggestion")
let quadSuggestions = engine.suggestMemos(for: "qu")
expectEqual(quadSuggestions.first?.formula, "x = (-b ± √(b² - 4ac)) / 2a", "Quadratic prefix suggestion")

// 5. Outer punctuation preservation
expectEqual(engine.match(token: "A2SO4,")?.replacement, "A₂SO₄,", "A2SO4,")
expectEqual(engine.match(token: "H2SO4.")?.replacement, "H₂SO₄.", "H2SO4.")
expectEqual(engine.match(token: "(H2O)")?.replacement, "(H₂O)", "(H2O)")
expectEqual(engine.match(token: "(CO2(g))")?.replacement, "(CO₂(g))", "(CO2(g))")

// 6. False-positive guards
for token in ["hello", "world", "1234", "3.14", "mp3", "MP3", "UTF8", "SHA256", "COVID19", "HTTP2", "v2", "A4", "B2B", "3D", "https://example.com/H2O", "user@example.com", "iOS17", "macOS14"] {
    expectNil(engine.match(token: token), "non-formula '\(token)'")
}

// 7. Strict IUPAC mode
let strictEngine = ExpansionEngine(settings: AppSettings(formulaMode: .strictElements))
expectNil(strictEngine.match(token: "A2SO4"), "strict rejects A2SO4")
expectEqual(strictEngine.match(token: "H2SO4")?.replacement, "H₂SO₄", "strict accepts H2SO4")

// 8. Import/Export roundtrip
do {
    let textRules = try NotationImporter.parse(text: """
    # Comment line
    eq2 -> ⇌
    rev => ⇄
    pKa = pKₐ
    """)
    expectEqual(textRules.count, 3, "text import count")
    expectEqual(textRules[0].trigger, "eq2", "text import trigger")
    expectEqual(textRules[0].replacement, "⇌", "text import replacement")

    let csvRules = try NotationImporter.parse(text: """
    trigger,replacement,category,description
    dG0,ΔG°,Energy & Phase,Standard Gibbs
    """)
    expectEqual(csvRules.count, 1, "csv import count")
    expectEqual(csvRules[0].replacement, "ΔG°", "csv import replacement")
    expectEqual(csvRules[0].category, .thermodynamics, "csv import category")

    let exportedData = try NotationImporter.exportJSON(rules: textRules, packName: "Test Pack")
    let roundTrip = try NotationImporter.parse(data: exportedData)
    expectEqual(roundTrip.count, 3, "json roundtrip count")
    expectEqual(roundTrip[2].replacement, "pKₐ", "json roundtrip value")
} catch {
    failures += 1
    print("FAIL import/export threw: \(error)")
}

print("ScieneseTestRunner: \(passed) passed, \(failures) failed.")
if failures > 0 {
    exit(1)
}
