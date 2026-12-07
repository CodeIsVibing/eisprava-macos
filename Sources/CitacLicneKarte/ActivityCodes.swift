import SwiftUI

/// Classification of activities KD 2025 (in force from 01.01.2027) and the move from KD 2010.
enum ActivityCodes {
    struct Code: Identifiable, Hashable {
        let code: String
        let sector: String
        let name: String
        var id: String { code }
    }
    struct Old: Hashable {
        let code: String
        let name: String
        let new: [String]
    }

    static let sectors: [String: String] = Dictionary(uniqueKeysWithValues: sectorsRaw.split(separator: "\n").compactMap { l in
        let p = l.split(separator: "|", maxSplits: 1).map(String.init)
        return p.count == 2 ? (p[0], p[1]) : nil
    })
    static let all: [Code] = groupsRaw.split(separator: "\n").compactMap { l in
        let p = l.split(separator: "|", maxSplits: 2).map(String.init)
        return p.count == 3 ? Code(code: p[0], sector: p[1], name: p[2]) : nil
    }
    private static let byCode: [String: Code] = Dictionary(uniqueKeysWithValues: all.map { ($0.code, $0) })
    static let old: [String: Old] = Dictionary(uniqueKeysWithValues: oldRaw.split(separator: "\n").compactMap { l in
        let p = l.split(separator: "|", maxSplits: 2).map(String.init)
        return p.count == 3 ? (p[0], Old(code: p[0], name: p[1], new: p[2].split(separator: ",").map(String.init))) : nil
    })

    /// "6201", "62.01" and " 62.01 " all become "62.01".
    static func normalize(_ s: String) -> String {
        let d = s.filter(\.isNumber)
        return d.count == 4 ? String(d.prefix(2)) + "." + String(d.suffix(2)) : s.trimmingCharacters(in: .whitespaces)
    }

    static func code(_ s: String) -> Code? { byCode[normalize(s)] }

    /// For a KD 2010 code whose meaning changes in KD 2025: the new codes. Empty when the code stays the same.
    static func change(_ s: String) -> [Code] {
        let c = normalize(s)
        guard let o = old[c], o.new != [c] else { return [] }
        return o.new.compactMap { byCode[$0] }
    }

    static func search(_ q: String) -> [Code] {
        let q = q.trimmingCharacters(in: .whitespaces)
        guard !q.isEmpty else { return all }
        let digits = q.filter(\.isNumber)
        let numeric = q.allSatisfy { $0.isNumber || $0 == "." }
        // An old code finds its new codes too
        let fromOld = Set(old[normalize(q)]?.new ?? [])
        return all.filter { c in
            (numeric && c.code.filter(\.isNumber).hasPrefix(digits))
                || fromOld.contains(c.code)
                || c.name.range(of: q, options: [.caseInsensitive, .diacriticInsensitive]) != nil
        }
    }
}

/// Searchable list of activity codes; `pick` makes it a chooser (Firma screen), without it the list only informs (Alati).
struct ActivityCodeList: View {
    var pick: ((String) -> Void)? = nil
    @State private var query = ""

    var body: some View {
        let list = ActivityCodes.search(query)
        let old = ActivityCodes.old[ActivityCodes.normalize(query)]
        VStack(alignment: .leading, spacing: 10) {
            TextField(t("Pretraga: šifra (stara ili nova) ili reč, npr. programiranje, frizer, prevoz"), text: $query)
                .textFieldStyle(.roundedBorder)
            if let old, old.new != [old.code] {
                Label(t("Stara šifra \(old.code) (\(old.name)) od 1.1.2027. prelazi u: \(old.new.joined(separator: ", "))."),
                      systemImage: "arrow.triangle.branch").font(.callout).foregroundStyle(.orange).fixedSize(horizontal: false, vertical: true)
            }
            ScrollView {
                LazyVStack(alignment: .leading, spacing: 0) {
                    ForEach(list.prefix(query.isEmpty ? 651 : 200)) { c in row(c) }
                }
            }
            .frame(minHeight: 260, maxHeight: pick == nil ? 360 : .infinity)
            Text(t("Klasifikacija delatnosti KD 2025 (Sl. glasnik RS 91/2026), važi od 1.1.2027. APR sam menja šifre firmama, bez zahteva i naknade."))
                .font(.caption).foregroundStyle(.secondary)
        }
    }

    @ViewBuilder private func row(_ c: ActivityCodes.Code) -> some View {
        let content = HStack(alignment: .firstTextBaseline, spacing: 10) {
            Text(c.code).monospacedDigit().fontWeight(.medium).frame(width: 46, alignment: .leading)
            VStack(alignment: .leading, spacing: 1) {
                Text(t(c.name)).fixedSize(horizontal: false, vertical: true)
                Text(t(ActivityCodes.sectors[c.sector].map { "\(c.sector) · " + $0.capitalized(with: Locale(identifier: "sr_Latn")) } ?? c.sector))
                    .font(.caption2).foregroundStyle(.tertiary).lineLimit(1)
            }
            Spacer(minLength: 0)
        }
        .padding(.vertical, 5).padding(.horizontal, 4).contentShape(Rectangle())
        if let pick {
            Button { pick(c.code) } label: { content }.buttonStyle(.plain)
        } else {
            content.textSelection(.enabled)
        }
    }
}

struct ActivityCodePicker: View {
    let pick: (String) -> Void
    @Environment(\.dismiss) private var dismiss
    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                Text(t("Šifra delatnosti")).font(.title2.weight(.semibold))
                Spacer()
                Button(t("Zatvori")) { dismiss() }.buttonStyle(SoftButtonStyle())
            }
            ActivityCodeList { code in pick(code); dismiss() }
        }
        .padding(24).frame(width: 620, height: 560)
    }
}
