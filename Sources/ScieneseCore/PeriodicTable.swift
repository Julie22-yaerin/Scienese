import Foundation

public enum PeriodicTable {
    public static let elements: Set<String> = [
        "H", "D", "T", "He",
        "Li", "Be", "B", "C", "N", "O", "F", "Ne",
        "Na", "Mg", "Al", "Si", "P", "S", "Cl", "Ar",
        "K", "Ca", "Sc", "Ti", "V", "Cr", "Mn", "Fe", "Co", "Ni", "Cu", "Zn",
        "Ga", "Ge", "As", "Se", "Br", "Kr",
        "Rb", "Sr", "Y", "Zr", "Nb", "Mo", "Tc", "Ru", "Rh", "Pd", "Ag", "Cd",
        "In", "Sn", "Sb", "Te", "I", "Xe",
        "Cs", "Ba", "La", "Ce", "Pr", "Nd", "Pm", "Sm", "Eu", "Gd", "Tb", "Dy",
        "Ho", "Er", "Tm", "Yb", "Lu",
        "Hf", "Ta", "W", "Re", "Os", "Ir", "Pt", "Au", "Hg", "Tl", "Pb", "Bi",
        "Po", "At", "Rn",
        "Fr", "Ra", "Ac", "Th", "Pa", "U", "Np", "Pu", "Am", "Cm", "Bk", "Cf",
        "Es", "Fm", "Md", "No", "Lr",
        "Rf", "Db", "Sg", "Bh", "Hs", "Mt", "Ds", "Rg", "Cn", "Nh", "Fl", "Mc",
        "Lv", "Ts", "Og"
    ]

    public static let elementalMolecules: Set<String> = [
        "H2", "D2", "T2", "N2", "O2", "O3", "F2", "Cl2", "Br2", "I2", "P4", "S2", "S8", "C60"
    ]

    public static let stateSuffixes: [String] = ["(aq)", "(s)", "(l)", "(g)", "(cr)"]

    public static let excludedTokensUppercase: Set<String> = [
        "MP3", "MP4", "M4A", "M4V", "MKV", "UTF8", "UTF16", "UTF32",
        "SHA1", "SHA256", "SHA512", "MD5", "HTTP2", "HTTP3", "TLS1", "TLS2", "TLS3",
        "IPV4", "IPV6", "BASE64", "HTML5", "CSS3", "ES6", "ES2015", "ES2020",
        "COVID19", "SARS2", "H1N1", "H5N1",
        "K8S", "I18N", "L10N", "A11Y", "B2B", "B2C", "C2C", "P2P", "G2G",
        "2D", "3D", "4D", "4K", "8K", "1080P", "720P", "480P",
        "A0", "A1", "A2", "A3", "A4", "A5", "A6",
        "B0", "B1", "B2", "B3", "B4", "B5",
        "C1", "C2", "C3", "C4", "C5",
        "M1", "M2", "M3", "M4", "S1", "S2", "S3", "S4",
        "V1", "V2", "V3", "V4", "V6", "V8", "EC2", "G2", "R2", "T1", "T2"
    ]
}
