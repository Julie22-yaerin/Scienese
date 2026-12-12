import XCTest
@testable import ScieneseCore

final class ScieneseCoreTests: XCTestCase {
    func testUserExamplesAndChemicalFormulas() {
        let engine = ExpansionEngine()

        // Explicit example from prompt
        XCTAssertEqual(engine.match(token: "A2SO4")?.replacement, "A₂SO₄")
        XCTAssertEqual(engine.match(token: "H2SO4")?.replacement, "H₂SO₄")
        XCTAssertEqual(engine.match(token: "H2O")?.replacement, "H₂O")
        XCTAssertEqual(engine.match(token: "CO2")?.replacement, "CO₂")
        XCTAssertEqual(engine.match(token: "C6H12O6")?.replacement, "C₆H₁₂O₆")
        XCTAssertEqual(engine.match(token: "Al2(SO4)3")?.replacement, "Al₂(SO₄)₃")
        XCTAssertEqual(engine.match(token: "Ca(OH)2")?.replacement, "Ca(OH)₂")
        XCTAssertEqual(engine.match(token: "(NH4)2SO4")?.replacement, "(NH₄)₂SO₄")
        XCTAssertEqual(engine.match(token: "2H2O")?.replacement, "2H₂O")
        XCTAssertEqual(engine.match(token: "O2")?.replacement, "O₂")
        XCTAssertEqual(engine.match(token: "Fe2O3")?.replacement, "Fe₂O₃")
    }

    func testHydratesStateSymbolsAndIons() {
        let engine = ExpansionEngine()

        XCTAssertEqual(engine.match(token: "CuSO4.5H2O")?.replacement, "CuSO₄·5H₂O")
        XCTAssertEqual(engine.match(token: "Na2CO3*10H2O")?.replacement, "Na₂CO₃·10H₂O")
        XCTAssertEqual(engine.match(token: "CaCO3(s)")?.replacement, "CaCO₃(s)")
        XCTAssertEqual(engine.match(token: "H2O(l)")?.replacement, "H₂O(l)")
        XCTAssertEqual(engine.match(token: "CO2(g)")?.replacement, "CO₂(g)")
        XCTAssertEqual(engine.match(token: "H2SO4(aq)")?.replacement, "H₂SO₄(aq)")

        XCTAssertEqual(engine.match(token: "Fe^3+")?.replacement, "Fe³⁺")
        XCTAssertEqual(engine.match(token: "SO4^2-")?.replacement, "SO₄²⁻")
        XCTAssertEqual(engine.match(token: "Fe3+")?.replacement, "Fe³⁺")
        XCTAssertEqual(engine.match(token: "Ca2+")?.replacement, "Ca²⁺")
        XCTAssertEqual(engine.match(token: "SO42-")?.replacement, "SO₄²⁻")
        XCTAssertEqual(engine.match(token: "NH4+")?.replacement, "NH₄⁺")
        XCTAssertEqual(engine.match(token: "OH-")?.replacement, "OH⁻")
        XCTAssertEqual(engine.match(token: "H3O+")?.replacement, "H₃O⁺")
        XCTAssertEqual(engine.match(token: "[Cu(NH3)4]2+")?.replacement, "[Cu(NH₃)₄]²⁺")
        XCTAssertEqual(engine.match(token: "[Fe(CN)6]^3-")?.replacement, "[Fe(CN)₆]³⁻")
    }

    func testIsotopesAndScientificScripts() {
        let engine = ExpansionEngine()

        XCTAssertEqual(engine.match(token: "^14C")?.replacement, "¹⁴C")
        XCTAssertEqual(engine.match(token: "^235U")?.replacement, "²³⁵U")
        XCTAssertEqual(engine.match(token: "^14_6C")?.replacement, "¹⁴₆C")
        XCTAssertEqual(engine.match(token: "10^-5")?.replacement, "10⁻⁵")
        XCTAssertEqual(engine.match(token: "m^2")?.replacement, "m²")
        XCTAssertEqual(engine.match(token: "cm^3")?.replacement, "cm³")
        XCTAssertEqual(engine.match(token: "K_a")?.replacement, "Kₐ")
        XCTAssertEqual(engine.match(token: "K_sp")?.replacement, "Kₛₚ")
    }

    func testEquilibriumAndChemicalNotations() {
        let engine = ExpansionEngine()

        XCTAssertEqual(engine.match(token: "<=>")?.replacement, "⇌")
        XCTAssertEqual(engine.match(token: "<->")?.replacement, "⇌")
        XCTAssertEqual(engine.match(token: "eq")?.replacement, "⇌")
        XCTAssertEqual(engine.match(token: "equil")?.replacement, "⇌")
        XCTAssertEqual(engine.match(token: "\\eq")?.replacement, "⇌")
        XCTAssertEqual(engine.match(token: "->")?.replacement, "→")
        XCTAssertEqual(engine.match(token: "<-")?.replacement, "←")
        XCTAssertEqual(engine.match(token: "<-->")?.replacement, "↔")
        XCTAssertEqual(engine.match(token: "deltaH")?.replacement, "ΔH")
        XCTAssertEqual(engine.match(token: "degC")?.replacement, "°C")
        XCTAssertEqual(engine.match(token: "mol-1")?.replacement, "mol⁻¹")
        XCTAssertEqual(engine.match(token: "\\gas")?.replacement, "↑")
        XCTAssertEqual(engine.match(token: "\\ppt")?.replacement, "↓")
        XCTAssertEqual(engine.match(token: "evap")?.replacement, "↑")
        XCTAssertEqual(engine.match(token: "cryst")?.replacement, "↓")
        XCTAssertEqual(engine.match(token: "[SO4]2-")?.replacement, "[SO₄]²⁻")
        XCTAssertEqual(engine.match(token: "[SO4]2")?.replacement, "[SO₄]₂")
        XCTAssertEqual(engine.match(token: "kj")?.replacement, "kJ")
        XCTAssertEqual(engine.match(token: "kJ/mol")?.replacement, "kJ·mol⁻¹")
        XCTAssertEqual(engine.match(token: "x^2")?.replacement, "x²")
        XCTAssertEqual(engine.match(token: "m/s2")?.replacement, "m·s⁻²")
        XCTAssertEqual(engine.match(token: "ohm")?.replacement, "Ω")

        XCTAssertEqual(engine.suggestMemos(for: "PV").first?.formula, "PV = nRT")
        XCTAssertEqual(engine.suggestMemos(for: "KE").first?.formula, "KE = ½mv²")
        XCTAssertEqual(engine.suggestMemos(for: "a2+b2").first?.formula, "a² + b² = c²")
    }

    func testOuterPunctuationPreservation() {
        let engine = ExpansionEngine()

        XCTAssertEqual(engine.match(token: "A2SO4,")?.replacement, "A₂SO₄,")
        XCTAssertEqual(engine.match(token: "H2SO4.")?.replacement, "H₂SO₄.")
        XCTAssertEqual(engine.match(token: "(H2O)")?.replacement, "(H₂O)")
        XCTAssertEqual(engine.match(token: "(CO2(g))")?.replacement, "(CO₂(g))")
    }

    func testAvoidsFalsePositives() {
        let engine = ExpansionEngine()

        let nonFormulas = [
            "hello", "world", "1234", "3.14", "mp3", "MP3", "UTF8",
            "SHA256", "COVID19", "HTTP2", "v2", "A4", "B2B", "3D",
            "https://example.com/H2O", "user@example.com", "iOS17", "macOS14"
        ]
        for token in nonFormulas {
            XCTAssertNil(engine.match(token: token), "Expected '\(token)' not to transform")
        }
    }

    func testStrictModeRejectsNonElements() {
        let settings = AppSettings(formulaMode: .strictElements)
        let engine = ExpansionEngine(settings: settings)

        XCTAssertNil(engine.match(token: "A2SO4"))
        XCTAssertEqual(engine.match(token: "H2SO4")?.replacement, "H₂SO₄")
    }

    func testImportAndExportFormats() throws {
        let textRules = try NotationImporter.parse(text: """
        # Comment line
        eq2 -> ⇌
        rev => ⇄
        pKa = pKₐ
        """)
        XCTAssertEqual(textRules.count, 3)
        XCTAssertEqual(textRules[0].trigger, "eq2")
        XCTAssertEqual(textRules[0].replacement, "⇌")

        let csvRules = try NotationImporter.parse(text: """
        trigger,replacement,category,description
        dG0,ΔG°,Energy & Phase,Standard Gibbs
        """)
        XCTAssertEqual(csvRules.count, 1)
        XCTAssertEqual(csvRules[0].replacement, "ΔG°")
        XCTAssertEqual(csvRules[0].category, .thermodynamics)

        let exportedData = try NotationImporter.exportJSON(rules: textRules, packName: "Test Pack")
        let roundTrip = try NotationImporter.parse(data: exportedData)
        XCTAssertEqual(roundTrip.count, 3)
        XCTAssertEqual(roundTrip[2].replacement, "pKₐ")
    }
}
