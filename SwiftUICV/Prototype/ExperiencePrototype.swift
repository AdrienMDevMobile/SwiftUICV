// PROTOTYPE — jetable, branche `prototype/experience-screen`, ne jamais merger.
// Question : à quoi ressemble l'écran Expérience en SwiftUI (conventions iOS + couleurs Android),
// en clair, en sombre et en Dynamic Type 200 % ? 3 variantes, switcher flottant en bas.
// Variante C (frise chronologique) mise de côté ; A retenue (voir branche prototype/experience-screen).

import SwiftUI

// MARK: - Données en dur (extrait de /fr/experience/experiences.json)

struct ProtoExperience: Identifiable {
    let id = UUID()
    let name: String
    let employer: String?
    let logo: String
    let begin: Date
    let end: Date?
    let professional: Bool
    let informations: [String]
}

private let r2 = "https://pub-fba7df2a6bea4ada805f19cb1dc2292b.r2.dev/fr/experience/"
private func ms(_ v: Double) -> Date { Date(timeIntervalSince1970: v / 1000) }

let protoExperiences: [ProtoExperience] = [
    .init(name: "Mécénat pour Open Food Fact", employer: "Astek", logo: r2 + "exp_off.png",
          begin: ms(1728075200000), end: nil, professional: true,
          informations: ["Travail sur<b> Flutter</b>", "Travail en <b>autonomie</b>"]),
    .init(name: "Ingénieur développement Mobile", employer: "Astek", logo: r2 + "exp_astek.png",
          begin: ms(1631052000000), end: ms(1728075200000), professional: true,
          informations: ["Développement Android", "Utilisation de Git en équipe",
                         "<b>Travail en équipe</b> avec les développeurs iOS et back-ends",
                         "<b>Spécifications et chiffrages</b> des futurs développements.",
                         "Respect du design donné par l'équipe DA, <b>au pixel prêt</b>"]),
    .init(name: "Projet personnel CV Compose", employer: nil, logo: r2 + "exp_perso.png",
          begin: ms(1645052400000), end: nil, professional: false,
          informations: ["<b>Jetpack compose</b>", "Plurals", "Recherche sur la structure MVVM et recommandations Google",
                         "<b>Room</b>", "Server driven ui"]),
    .init(name: "Suivie des dépenses, room & datastore", employer: nil, logo: r2 + "exp_euro.png",
          begin: ms(1664575200000), end: ms(1699575200000), professional: false,
          informations: ["Room", "Datastore"]),
]

// MARK: - Thème (hex Android)

extension Color {
    init(hex: UInt32) {
        self.init(red: Double((hex >> 16) & 0xFF) / 255, green: Double((hex >> 8) & 0xFF) / 255, blue: Double(hex & 0xFF) / 255)
    }
    static let lighterGreen = Color(hex: 0xADE350)
    static let darkerGreen = Color(hex: 0x3D5E05)
}


// MARK: - Helpers (versions prototype, à réécrire proprement)

/// Mini parseur `<b>` / `<br>` → AttributedString.
func protoHTML(_ s: String) -> AttributedString {
    var out = AttributedString()
    var bold = false
    var rest = Substring(s.replacingOccurrences(of: "<br>", with: "\n"))
    while !rest.isEmpty {
        let tag = bold ? "</b>" : "<b>"
        let r = rest.range(of: tag)
        var chunk = AttributedString(String(rest[..<(r?.lowerBound ?? rest.endIndex)]))
        if bold { chunk.inlinePresentationIntent = .stronglyEmphasized }
        out += chunk
        guard let r else { break }
        rest = rest[r.upperBound...]
        bold.toggle()
    }
    return out
}

private let paris = TimeZone(identifier: "Europe/Paris")!
func protoDate(_ d: Date?) -> String {
    guard let d else { return "A ce jour" }
    return d.formatted(Date.FormatStyle(date: .abbreviated, time: .omitted, locale: Locale(identifier: "fr_FR"), timeZone: paris))
}
func protoDuration(_ b: Date, _ e: Date?) -> String {
    var cal = Calendar(identifier: .gregorian); cal.timeZone = paris
    let c = cal.dateComponents([.year, .month], from: b, to: e ?? .now)
    let y = c.year ?? 0, m = c.month ?? 0
    let ys = y > 1 ? "\(y) années" : "\(y) année", mstr = "\(m) mois"
    switch (y, m) {
    case (0, 0): return "Moins d'un mois"
    case (0, _): return mstr
    case (_, 0): return ys
    default: return "\(ys), \(mstr)"
    }
}

private struct Logo: View {
    let url: String; let tint: Color; let size: CGFloat
    var body: some View {
        AsyncImage(url: URL(string: url)) { img in
            img.resizable().renderingMode(.template).scaledToFit().foregroundStyle(tint)
        } placeholder: { Color.clear }
        .frame(width: size, height: size)
        .accessibilityHidden(true)
    }
}

// MARK: - Variante C : frise chronologique

struct ExperienceVariantC: View {
    @Environment(\.colorScheme) private var scheme
    @ScaledMetric private var dot: CGFloat = 14
    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 0) {
                ForEach(protoExperiences) { e in
                    HStack(alignment: .top, spacing: 14) {
                        VStack(spacing: 0) {
                            Circle().fill(e.professional ? Color.lighterGreen : Color.darkerGreen)
                                .overlay(Circle().stroke(scheme == .dark ? .white : .black, lineWidth: 1))
                                .frame(width: dot, height: dot).padding(.top, 4)
                            Rectangle().fill(.secondary.opacity(0.4)).frame(width: 2)
                        }
                        .accessibilityHidden(true)
                        VStack(alignment: .leading, spacing: 6) {
                            Text(e.end == nil ? "Depuis \(protoDate(e.begin))" : "\(protoDate(e.begin)) → \(protoDate(e.end))")
                                .font(.caption.weight(.semibold)).textCase(.uppercase).foregroundStyle(.secondary)
                            Text(e.name).font(.title2.bold()).accessibilityAddTraits(.isHeader)
                            Text([e.employer ?? (e.professional ? nil : "Projet personnel"), protoDuration(e.begin, e.end)]
                                .compactMap { $0 }.joined(separator: " · "))
                                .font(.subheadline)
                            VStack(alignment: .leading, spacing: 4) {
                                ForEach(e.informations, id: \.self) { Text("• ") + Text(protoHTML($0)) }
                                    .fixedSize(horizontal: false, vertical: true)
                            }
                            .padding(.top, 4)
                        }
                        .padding(.bottom, 28)
                    }
                }
            }
            .padding(20)
        }
    }
}

#Preview("C clair") { ExperienceVariantC() }
#Preview("C sombre") { ExperienceVariantC().preferredColorScheme(.dark) }
#Preview("C 200 %") { ExperienceVariantC().dynamicTypeSize(.accessibility3) }
