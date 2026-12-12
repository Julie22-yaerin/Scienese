# Scienese — macOS Chemistry, Math & Physics Typing Assistant

**Scienese** is a native macOS menu bar + studio app for high school **Chemistry**, **Math**, and **Physics** typing support. It automatically converts ASCII formulas and notations into proper Unicode notation on **Space**, and suggests common formulas (like `PV = nRT`) so you can press **Tab** to insert them!

## Key Features

- **High School Chemistry**
  - Chemical formulas & subscripts: `A2SO4` → `A₂SO₄`, `H2SO4` → `H₂SO₄`, `Al2(SO4)3` → `Al₂(SO₄)₃`, `CuSO4.5H2O` → `CuSO₄·5H₂O`
  - Ions, charges & groups: `NH4+` → `NH₄⁺`, `Fe3+` → `Fe³⁺`, `SO4^2-` → `SO₄²⁻`, `[SO4]2-` → `[SO₄]²⁻`, `[SO4]2` → `[SO₄]₂`, `d+` → `δ⁺`, `e-` → `e⁻`
  - Equilibrium & reaction arrows: `<=>`, `<->`, `eq`, `equil`, `\eq` → `⇌`, `->` → `→`, `<-` → `←`
  - Evaporate & crystallization arrows: `evap` / `\gas` / `\up` → `↑`, `cryst` / `ppt` / `\down` → `↓`
  - Energy & thermodynamics: `kj` → `kJ`, `kJ/mol` → `kJ·mol⁻¹`, `J/gC` → `J·g⁻¹·°C⁻¹`, `deltaH` → `ΔH`, `degC` → `°C`
- **High School Math**
  - Exponents & subscripts: `x^2` → `x²`, `x^3` → `x³`, `x^n` → `xⁿ`, `a_1` → `a₁`, `S_n` → `Sₙ`
  - Algebra, geometry, trig & calculus: `!=` → `≠`, `<=` → `≤`, `>=` → `≥`, `~=` → `≈`, `+-` → `±`, `sqrt` → `√`, `oo` → `∞`, `pi` → `π`, `theta` → `θ`, `angle` → `∠`, `perp` → `⊥`, `para` → `∥`, `therefore` → `∴`, `\int` → `∫`, `\sum` → `∑`
- **High School Physics**
  - Units & constants: `m/s2` / `ms-2` → `m·s⁻²`, `ms-1` → `m·s⁻¹`, `kgm/s` → `kg·m·s⁻¹`, `ohm` → `Ω`, `uF` → `μF`, `eps0` → `ε₀`, `mu0` → `μ₀`, `hbar` → `ℏ`, `v0` → `v₀`, `Ek` → `Eₖ`, `Ep` → `Eₚ`
- **Formula Memo & Tab-to-Complete**
  - Type a formula prefix like `PV` and Scienese suggests **`PV = nRT`** (*Ideal Gas Law*). Hit **Tab ⇥** to insert the full formula!
  - Includes 45+ built-in high school Chemistry, Math, and Physics formulas (`PV = nRT`, `C₁V₁ = C₂V₂`, `pH = -log[H⁺]`, `F = ma`, `KE = ½mv²`, `PE = mgh`, `V = IR`, `a² + b² = c²`, Quadratic Formula, Kinematics, etc.) plus custom formula editor.
- **Import & Export Notation Packs**
  - Import custom rules via JSON, CSV, or plain text (`trigger -> replacement`).

## Building & Packaging

```bash
# Run core tests
swift run ScieneseTestRunner

# Build Scienese.app bundle into ./dist/Scienese.app
chmod +x scripts/build-app.sh
./scripts/build-app.sh

# Optionally install to /Applications/Scienese.app
./scripts/build-app.sh --install
```

## Enabling System-Wide Typing

1. Open **Scienese.app**.
2. Click **Grant Permission** (or open **System Settings → Privacy & Security → Accessibility**) and enable **Scienese**.
3. Type `A2SO4 `, `eq `, `evap `, `x^2 `, or `m/s2 ` + **Space**, or type `PV` + **Tab** in any app!
