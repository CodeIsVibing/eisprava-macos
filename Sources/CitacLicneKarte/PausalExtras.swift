import SwiftUI
import UniformTypeIdentifiers
import UserNotifications

// MARK: - Files: document attachments and the archive

extension PausalStore {
    var attachmentsDir: URL { dir.appendingPathComponent("Paušal prilozi", isDirectory: true) }
    var archiveDir: URL { dir.appendingPathComponent("Paušal arhiva", isDirectory: true) }

    /// Copies a file next to the data (so it is part of the backup) under a name that does not clash.
    private func store(_ src: URL, in folder: URL) -> String? {
        let fm = FileManager.default
        try? fm.createDirectory(at: folder, withIntermediateDirectories: true, attributes: [.posixPermissions: 0o700])
        let base = src.deletingPathExtension().lastPathComponent, ext = src.pathExtension
        var name = src.lastPathComponent, n = 2
        while fm.fileExists(atPath: folder.appendingPathComponent(name).path) { name = "\(base) \(n)" + (ext.isEmpty ? "" : ".\(ext)"); n += 1 }
        do { try fm.copyItem(at: src, to: folder.appendingPathComponent(name)); return name } catch { return nil }
    }

    func attachments(_ doc: UUID) -> [URL] { (data.attachments[doc] ?? []).map { attachmentsDir.appendingPathComponent($0) } }
    func attach(_ url: URL, to doc: UUID) {
        guard let name = store(url, in: attachmentsDir) else { return }
        data.attachments[doc, default: []].append(name)
    }
    func detach(_ name: String, from doc: UUID) {
        data.attachments[doc]?.removeAll { $0 == name }
        try? FileManager.default.removeItem(at: attachmentsDir.appendingPathComponent(name))
    }

    var archive: [ArchiveItem] { data.archive.filter { $0.firmID == firmID }.sorted { $0.date > $1.date } }
    func archiveURL(_ a: ArchiveItem) -> URL { archiveDir.appendingPathComponent(a.file) }
    @discardableResult func addToArchive(_ url: URL, category: String) -> ArchiveItem? {
        guard let f = firmID, let name = store(url, in: archiveDir) else { return nil }
        var a = ArchiveItem(firmID: f, title: url.deletingPathExtension().lastPathComponent, category: category, file: name)
        a.keepYears = ArchiveItem.categories.first { $0.0 == category }?.1 ?? 0
        data.archive.append(a)
        return a
    }
    func upsert(_ a: ArchiveItem) {
        if let i = data.archive.firstIndex(where: { $0.id == a.id }) { data.archive[i] = a } else { data.archive.append(a) }
    }
    func delete(archive a: ArchiveItem) {
        data.archive.removeAll { $0.id == a.id }
        try? FileManager.default.removeItem(at: archiveURL(a))
    }

    var payees: [Payee] { data.payees.filter { $0.firmID == firmID }.sorted { $0.name.localizedCaseInsensitiveCompare($1.name) == .orderedAscending } }
}

// MARK: - First steps

/// What a firm needs before its first invoice, checked from the data itself.
struct FirstSteps {
    struct Step: Identifiable {
        let id: String
        let title: String
        let detail: String
        let done: Bool
        let optional: Bool
        let tab: PausalTab
    }

    /// Missing firm data that every invoice must carry. Empty when the firm can issue documents.
    static func firmProblems(_ f: Firm) -> [String] {
        var out: [String] = []
        if f.name.trimmingCharacters(in: .whitespaces).isEmpty { out.append("naziv firme") }
        if f.address.trimmingCharacters(in: .whitespaces).isEmpty || f.city.trimmingCharacters(in: .whitespaces).isEmpty { out.append("adresa i mesto") }
        if !Company.validPIB(f.pib) { out.append("ispravan PIB") }
        if !Company.validMB(f.mb) { out.append("matični broj") }
        if IPSQR.account(f.account) == nil { out.append("tekući račun") }
        return out
    }

    @MainActor
    static func steps(_ store: PausalStore) -> [Step] {
        guard let f = store.firm else { return [] }
        let missing = firmProblems(f)
        let taxesDone = f.taxes.contains { $0.amount > 0 } && f.taxes.allSatisfy { $0.amount == 0 || IPSQR.account($0.account) != nil }
        return [
            Step(id: "firm", title: "Podaci firme za fakturu",
                 detail: missing.isEmpty ? "Naziv, adresa, PIB, matični broj i tekući račun su upisani." : "Nedostaje: " + missing.joined(separator: ", ") + ".",
                 done: missing.isEmpty, optional: false, tab: .firm),
            Step(id: "activity", title: "Šifra delatnosti", detail: "Piše u zaglavlju KPO knjige.",
                 done: !f.activity.trimmingCharacters(in: .whitespaces).isEmpty, optional: false, tab: .firm),
            Step(id: "taxes", title: "Iznosi sa poreskog rešenja",
                 detail: "Za uplatnice sa QR kodom i podsetnik pred rok.", done: taxesDone, optional: false, tab: .taxes),
            Step(id: "party", title: "Prvi kupac", detail: "Kupca možete upisati i iz same fakture.",
                 done: !store.parties.isEmpty, optional: false, tab: .parties),
            Step(id: "invoice", title: "Prva izdata faktura", detail: "Posle izdavanja faktura ide u KPO knjigu.",
                 done: store.docs.contains { $0.kind == .invoice && $0.sentAt != nil }, optional: false, tab: .documents),
            Step(id: "logo", title: "Logo na fakturi", detail: "Nije obavezno.", done: f.logo != nil, optional: true, tab: .firm),
            Step(id: "sef", title: "eFaktura (SEF)", detail: "Samo ako fakturišete firmama u eFakturi ili javnom sektoru.",
                 done: PausalSecrets.apiKey(f.id) != nil, optional: true, tab: .sef),
        ]
    }
}

struct FirstStepsPanel: View {
    @ObservedObject private var store = PausalStore.shared
    @EnvironmentObject var monitor: CardMonitor
    @AppStorage("pausalFirstStepsHidden") private var hiddenFirms = ""
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    var body: some View {
        let steps = FirstSteps.steps(store)
        let required = steps.filter { !$0.optional }
        let done = required.filter(\.done).count
        if let f = store.firmID, !steps.isEmpty, !(done == required.count && hiddenFirms.contains(f.uuidString)) {
            VStack(alignment: .leading, spacing: 8) {
                HStack(alignment: .firstTextBaseline) {
                    Text(t("Prvi koraci")).font(.headline)
                    Text(t("\(done) od \(required.count)")).monospacedDigit().foregroundStyle(.secondary)
                    Spacer()
                    if done == required.count {
                        Button(t("Sakrij")) { hiddenFirms += f.uuidString + "|" }.buttonStyle(.plain).foregroundStyle(Color.brand)
                    }
                }
                Panel {
                    VStack(spacing: 0) {
                        GeometryReader { g in
                            ZStack(alignment: .leading) {
                                Capsule().fill(Color.primary.opacity(0.08))
                                Capsule().fill((done == required.count ? Color.green : Color.brand).gradient)
                                    .frame(width: max(6, g.size.width * Double(done) / Double(max(1, required.count))))
                            }
                        }
                        .frame(height: 6)
                        .padding(.horizontal, 14).padding(.top, 14).padding(.bottom, 6)
                        .animation(reduceMotion ? nil : .spring(response: 0.5, dampingFraction: 1), value: done)
                        .accessibilityElement().accessibilityLabel(t("Prvi koraci")).accessibilityValue(t("\(done) od \(required.count)"))
                        ForEach(steps) { s in row(s) }
                    }
                }
            }
        }
    }

    private func row(_ s: FirstSteps.Step) -> some View {
        Button { monitor.route = .pausal(s.tab) } label: {
            HStack(alignment: .top, spacing: 10) {
                Image(systemName: s.done ? "checkmark.circle.fill" : "circle")
                    .font(.system(size: 17)).foregroundStyle(s.done ? Color.green : Color.secondary.opacity(0.6))
                VStack(alignment: .leading, spacing: 2) {
                    HStack(spacing: 6) {
                        Text(t(s.title)).fontWeight(.medium)
                            .foregroundStyle(s.done ? .secondary : .primary)
                        if s.optional { Text(t("opciono")).font(.caption).foregroundStyle(.tertiary) }
                    }
                    Text(t(s.detail)).font(.caption).foregroundStyle(.secondary).fixedSize(horizontal: false, vertical: true)
                }
                Spacer()
                if !s.done { Image(systemName: "chevron.right").font(.caption).foregroundStyle(.tertiary) }
            }
            .padding(.horizontal, 14).padding(.vertical, 8).contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .animation(reduceMotion ? nil : .spring(response: 0.35, dampingFraction: 1), value: s.done)
        .help(t(s.done ? "Urađeno" : "Otvori deo gde se ovo podešava"))
    }
}

// MARK: - Invoice from other screens

@MainActor
enum InvoiceFrom {
    nonisolated private static func amount(_ s: String) -> Double { Double(s.filter(\.isNumber)) ?? 0 }

    private static func party(_ d: ContractDraft, role: String, firm: UUID) -> Party? {
        if let c = d.companies[role] {
            var p = Party(firmID: firm)
            p.name = c.name; p.pib = c.pib; p.mb = c.mb; p.address = c.address
            return p
        }
        if let card = d.parties[role] { return PartiesView.person(from: card, firm: firm) }
        return nil
    }

    private static func vehicle(_ d: ContractDraft) -> String {
        guard let v = d.parties["vehicle"] else { return "" }
        return [v.value("Marka"), v.value("Model"), v.value("Registarska oznaka")].filter { !$0.isEmpty }.joined(separator: " ")
    }

    /// Templates that end in an invoice from the firm, and their buyer role.
    nonisolated static func supports(_ id: String?) -> Bool { ["workorder", "rentacar", "rental", "consign", "office", "lease", "goods", "vehicle"].contains(id ?? "") }

    /// A draft invoice from a filled form or contract. The buyer is matched to an existing client by PIB or name.
    @MainActor
    static func make(from d: ContractDraft, store: PausalStore) -> PausalDoc? {
        guard let id = d.templateID, let f = store.firm, var doc = store.newDoc(.invoice) else { return nil }
        var lines: [DocLine] = []
        var buyer: Party?
        let period = { (a: String, b: String) -> String in
            [d.dates[a], d.dates[b]].compactMap { $0 }.map(ContractText.date).joined(separator: " do ")
        }
        switch id {
        case "workorder":
            var p = Party(firmID: f.id); p.name = d.text("client"); p.phone = d.text("phone"); p.person = true
            buyer = p.name.isEmpty ? nil : p
            let car = vehicle(d), no = d.text("number")
            let work = d.text("work").isEmpty ? d.text("complaint") : d.text("work")
            lines.append(DocLine(name: "Rad: \(work)" + (car.isEmpty ? "" : ", \(car)") + (no.isEmpty ? "" : ", radni nalog br. \(no)"), unit: "kom", qty: 1, price: amount(d.text("labor"))))
            if amount(d.text("partsPrice")) > 0 {
                lines.append(DocLine(name: "Delovi: " + (d.text("parts").isEmpty ? "ugrađeni delovi" : d.text("parts")), unit: "kom", qty: 1, price: amount(d.text("partsPrice")), kind: .goods))
            }
        case "rentacar", "rental":
            buyer = party(d, role: "renter", firm: f.id)
            lines = [DocLine(name: "Najam vozila \(vehicle(d)), \(period("from", "to"))", unit: "kom", qty: 1, price: amount(d.text("price")))]
        case "consign":
            buyer = party(d, role: "owner", firm: f.id)
            lines = [DocLine(name: "Provizija za prodaju vozila \(vehicle(d)) (\(d.text("commission")))", unit: "kom", qty: 1, price: 0)]
        case "office", "lease":
            buyer = party(d, role: "tenant", firm: f.id)
            let what = id == "office" ? "poslovnog prostora" : "stana"
            lines = [DocLine(name: "Zakupnina \(what), \(d.text("address"))", unit: "mes", qty: 1, price: amount(d.text("rent")))]
            doc.recurringMonths = 1
            doc.nextRecurring = Calendar.current.date(byAdding: .month, value: 1, to: doc.issueDate)
        case "goods":
            buyer = party(d, role: "buyer", firm: f.id)
            lines = [DocLine(name: d.text("item"), unit: "kom", qty: 1, price: amount(d.text("price")), kind: .goods)]
        case "vehicle":
            buyer = party(d, role: "buyer", firm: f.id)
            lines = [DocLine(name: "Vozilo \(vehicle(d))", unit: "kom", qty: 1, price: amount(d.text("price")), kind: .goods)]
        default:
            return nil
        }
        if var b = buyer {
            // Reuse the client already in the list (same PIB, or same name for persons)
            if let known = store.parties.first(where: { (!b.pib.isEmpty && $0.pib == b.pib) || (b.pib.isEmpty && $0.name.caseInsensitiveCompare(b.name) == .orderedSame) }) {
                b = known
            } else { store.upsert(b) }
            doc.party = b
        }
        doc.lines = lines.isEmpty ? [DocLine()] : lines
        doc.currency = d.currency
        if d.currency != "RSD" { doc.rate = 0 }   // filled by the NBS rate when the editor opens
        doc.note = [doc.note, "Osnov: \(d.template?.title ?? "") od \(ContractText.date(d.date))."].filter { !$0.isEmpty }.joined(separator: "\n")
        return doc
    }

    /// Invoice for a membership fee: the member as the buyer, one line for the paid period.
    @MainActor
    static func make(member m: Member, store: PausalStore) -> PausalDoc? {
        guard let f = store.firm, var doc = store.newDoc(.invoice) else { return nil }
        var p = store.parties.first { $0.person && $0.name.caseInsensitiveCompare(m.fullName) == .orderedSame } ?? Party(firmID: f.id)
        if p.name.isEmpty {
            p.name = m.fullName.capitalized; p.address = m.address; p.person = true
            p.email = MemberEmails.get(m.id)
            store.upsert(p)
        }
        doc.party = p
        let until = m.paidUntil.map { " do \(ContractText.date($0))" } ?? ""
        let price = store.products.first { $0.name.lowercased().contains("članarin") }?.price ?? 0
        doc.lines = [DocLine(name: "Članarina\(until)", unit: "kom", qty: 1, price: price)]
        return doc
    }
}

// MARK: - Member emails (kept apart from Member, so older member files still load)

enum MemberEmails {
    private static let key = "memberEmails"
    static func get(_ id: UUID) -> String { (UserDefaults.standard.dictionary(forKey: key) as? [String: String])?[id.uuidString] ?? "" }
    static func set(_ id: UUID, _ email: String) {
        var d = UserDefaults.standard.dictionary(forKey: key) as? [String: String] ?? [:]
        d[id.uuidString] = email.isEmpty ? nil : email
        UserDefaults.standard.set(d, forKey: key)
    }

    @MainActor
    static func remind(_ m: Member) -> Bool {
        let until = m.paidUntil.map { ContractText.date($0) } ?? ""
        let body = m.paidUntil.map { $0 < Date() }.map { expired in
            expired ? "Poštovani,\n\nvaša članarina je istekla \(until). Produžite je pri sledećem dolasku ili uplatom.\n\nSrdačan pozdrav"
                    : "Poštovani,\n\nvaša članarina važi do \(until). Produžite je na vreme, pri sledećem dolasku ili uplatom.\n\nSrdačan pozdrav"
        } ?? "Poštovani,\n\npodsećamo vas na članarinu.\n\nSrdačan pozdrav"
        return Mail.compose(to: get(m.id), subject: "Članarina", body: body, files: [])
    }
}

// MARK: - Limit alerts

extension PausalWatcher {
    /// Notifies once per firm, year and threshold when income passes 80%, 90% and 100% of a limit.
    func checkLimits(_ store: PausalStore) {
        let year = Calendar.current.component(.year, from: Date())
        for firm in store.data.firms {
            let l = limits(store, firm.id)
            for (name, value, limit) in [("6M", l.year, PausalStore.paušalLimit), ("8M", l.last365, PausalStore.vatLimit)] {
                for p in [100, 90, 80] where value >= limit * Double(p) / 100 {
                    let key = "\(firm.id)|\(year)|\(name)|\(p)"
                    if !store.data.limitAlerts.contains(key) {
                        store.data.limitAlerts.append(key)
                        let what = name == "6M" ? "limita za paušal (6 miliona u godini)" : "limita za PDV (8 miliona u 365 dana)"
                        notify("limit-\(key)", "Prihod je \(p)% \(what)", "\(firm.shownName): \(Money.format(value, decimals: 0)) din. Razgovarajte sa knjigovođom o sledećim koracima.")
                    }
                    break
                }
            }
        }
    }

    private func limits(_ store: PausalStore, _ firm: UUID) -> PausalStore.Limits {
        let cal = Calendar.current, now = Date()
        let start = cal.date(from: cal.dateComponents([.year], from: now))!
        return .init(year: store.income(from: start, to: now, firm: firm),
                     last365: store.income(from: cal.date(byAdding: .day, value: -365, to: now)!, to: now, firm: firm))
    }
}

// MARK: - Archive

struct ArchiveView: View {
    @ObservedObject private var store = PausalStore.shared
    @State private var query = ""
    @State private var category = "Sve"
    @State private var dropHover = false

    var body: some View {
        PausalScreen(title: "Arhiva", subtitle: "Poreska rešenja, APR izvodi, ugovori, izvodi i drugi dokumenti firme. Čuvaju se na ovom Mac-u i ulaze u rezervnu kopiju.") {
            Menu {
                ForEach(ArchiveItem.categories, id: \.0) { c in Button(t(c.0)) { pick(c.0) } }
            } label: { Label(t("Dodaj dokument"), systemImage: "plus") }
            .menuStyle(.borderlessButton).fixedSize()
        } content: {
            HStack {
                Picker("", selection: $category) {
                    Text(t("Sve")).tag("Sve")
                    ForEach(ArchiveItem.categories, id: \.0) { Text(t($0.0)).tag($0.0) }
                }
                .labelsHidden().frame(width: 220)
                TextField(t("Pretraga"), text: $query).textFieldStyle(.roundedBorder).frame(maxWidth: 280)
            }
            let list = store.archive.filter { a in
                (category == "Sve" || a.category == category) &&
                (query.isEmpty || [a.title, a.note, a.category].joined(separator: " ").range(of: query, options: [.caseInsensitive, .diacriticInsensitive]) != nil)
            }
            if list.isEmpty {
                Text(t("Prevucite dokumente ovde, ili ih dodajte dugmetom „Dodaj dokument“."))
                    .foregroundStyle(.secondary).frame(maxWidth: .infinity).padding(.vertical, 40)
                    .background(RoundedRectangle(cornerRadius: 12).strokeBorder(style: StrokeStyle(lineWidth: 1, dash: [5])).foregroundStyle(dropHover ? Color.brand : Color.secondary.opacity(0.4)))
            } else {
                Panel {
                    LazyVStack(spacing: 0) {
                        ForEach(list) { a in ArchiveRow(itemID: a.id) }
                    }
                }
            }
            Text(t("Rok čuvanja je predlog; za vašu delatnost ga potvrdite sa knjigovođom. Posle roka dokument ostaje dok ga sami ne obrišete."))
                .font(.caption).foregroundStyle(.secondary)
        }
        .onDrop(of: [.fileURL], isTargeted: $dropHover) { providers in
            for p in providers {
                _ = p.loadObject(ofClass: URL.self) { url, _ in
                    guard let url else { return }
                    Task { @MainActor in PausalStore.shared.addToArchive(url, category: category == "Sve" ? "Ostalo" : category) }
                }
            }
            return true
        }
    }

    private func pick(_ category: String) {
        let p = NSOpenPanel()
        p.allowsMultipleSelection = true
        guard p.runModal() == .OK else { return }
        for u in p.urls { store.addToArchive(u, category: category) }
    }
}

private struct ArchiveRow: View {
    let itemID: UUID
    @ObservedObject private var store = PausalStore.shared
    @State private var confirm = false

    private var a: ArchiveItem? { store.data.archive.first { $0.id == itemID } }
    private func bind<V>(_ kp: WritableKeyPath<ArchiveItem, V>, _ d: V) -> Binding<V> {
        Binding(get: { a?[keyPath: kp] ?? d }, set: { v in guard var x = a else { return }; x[keyPath: kp] = v; store.upsert(x) })
    }

    var body: some View {
        if let a {
            HStack(spacing: 10) {
                Image(systemName: "doc").foregroundStyle(Color.brand).frame(width: 22)
                VStack(alignment: .leading, spacing: 4) {
                    TextField("", text: bind(\.title, "")).textFieldStyle(.plain).fontWeight(.medium)
                    HStack(spacing: 8) {
                        Picker("", selection: bind(\.category, "Ostalo")) { ForEach(ArchiveItem.categories, id: \.0) { Text(t($0.0)).tag($0.0) } }
                            .labelsHidden().frame(width: 180).controlSize(.small)
                        DatePicker("", selection: bind(\.date, Date()), displayedComponents: .date).labelsHidden().controlSize(.small)
                        Picker("", selection: bind(\.keepYears, 0)) {
                            Text(t("čuva se trajno")).tag(0)
                            ForEach([2, 5, 10], id: \.self) { Text(t("čuva se \($0) god.")).tag($0) }
                        }
                        .labelsHidden().frame(width: 150).controlSize(.small)
                        if let until = a.keepUntil, until < Date() { StatusBadge(text: "Rok čuvanja prošao", color: .secondary) }
                    }
                }
                Spacer()
                Button { NSWorkspace.shared.open(store.archiveURL(a)) } label: { Image(systemName: "eye") }.buttonStyle(.plain).help(t("Otvori"))
                Button { NSWorkspace.shared.activateFileViewerSelecting([store.archiveURL(a)]) } label: { Image(systemName: "folder") }.buttonStyle(.plain).help(t("Prikaži u Finder-u"))
                Button { confirm = true } label: { Image(systemName: "trash") }.buttonStyle(.plain).foregroundStyle(.secondary).help(t("Obriši iz arhive"))
            }
            .padding(.horizontal, 12).padding(.vertical, 8)
            .confirmationDialog(t("Obrisati \(a.title) iz arhive?"), isPresented: $confirm) {
                Button(t("Obriši"), role: .destructive) { store.delete(archive: a) }
            } message: { Text(t("Fajl se briše iz arhive aplikacije. Original na disku ostaje.")) }
        }
    }
}

// MARK: - SEF guide

/// Numbered how-to sheet with a link to the portal it is about.
struct Guide: View {
    let title: String
    let steps: [(String, String)]
    let link: (String, String)
    @Environment(\.dismiss) private var dismiss

    static let sef = Guide(title: "Kako se otvara eFaktura", steps: [
        ("Prijava na eFakturu", "Otvorite efaktura.mfin.gov.rs i prijavite se ličnom kartom (eIsprava to omogućava u svakom pregledaču, deo „Prijava na portale“)."),
        ("Registracija firme", "Prvi put sistem traži registraciju firme. Tip korisnika birate jednom i kasnije ne može da se promeni: paušalac van PDV-a bira da nije obveznik PDV-a. Ako niste sigurni, pitajte knjigovođu pre potvrde."),
        ("Posle registracije", "Sve fakture firmama koje su u eFakturi idu kroz eFakturu, i to u tekućoj i sledećoj godini. Fizičkim licima i strancima i dalje šaljete PDF."),
        ("API ključ", "U eFakturi otvorite Podešavanja, pa API upravljanje, i napravite ključ. Kopirajte ga i upišite ovde, u polje API ključ."),
        ("Proba", "Za probu bez pravih faktura uključite demo okruženje (demoefaktura.mfin.gov.rs); za demo se pravi poseban ključ na demo portalu."),
        ("Svakodnevni rad", "Aplikacija proverava ulazne fakture na 30 minuta i javlja svaku novu. Ulaznu fakturu prihvatite ili odbijte u roku od 15 dana, inače se smatra odbijenom."),
    ], link: ("Otvori eFakturu", "https://efaktura.mfin.gov.rs"))

    static let taxDecision = Guide(title: "Kako se preuzima poresko rešenje", steps: [
        ("Prijava na ePorezi", "Otvorite eporezi.purs.gov.rs i prijavite se ličnom kartom. eIsprava to omogućava bez programa SmartBox (deo „Prijava na portale“, ePorezi)."),
        ("Izbor obveznika", "Posle prijave izaberite PIB svoje paušalne radnje, ne lični JMBG, jer se rešenje vodi na radnju."),
        ("Poresko sanduče", "Otvorite Poresko sanduče (eSanduče). Rešenje se zove npr. „Rešenje o utvrđivanju akontacija poreza i doprinosa“. Kliknite Preuzmi i sačuvajte PDF. Rešenje ne stiže poštom ni mejlom; ako su u ePorezima upisani kontakt podaci, stiže samo obaveštenje."),
        ("U arhivu", "U eIspravi otvorite Arhiva i prevucite PDF, kategorija Poresko rešenje. Tako ulazi u rezervnu kopiju i u paket za knjigovođu."),
        ("Iznosi za uplatnice", "Na ovom ekranu upišite iz rešenja mesečni iznos poreza i svakog doprinosa, račun i poziv na broj. Uplatnice sa QR kodom se onda prave same."),
        ("Novo rešenje", "Novo rešenje stiže za svaku godinu i posle svake izmene. Proverite sanduče na početku godine i upišite nove iznose. Ako se iznosi ne slažu sa vašim podacima, javite se knjigovođi odmah, jer je rok za žalbu kratak."),
    ], link: ("Otvori ePorezi", "https://eporezi.purs.gov.rs"))

    var body: some View {
        VStack(alignment: .leading, spacing: 14) {
            Text(t(title)).font(.title2.weight(.semibold))
            ForEach(Array(steps.enumerated()), id: \.offset) { i, s in
                HStack(alignment: .top, spacing: 12) {
                    Text("\(i + 1)").font(.callout.weight(.semibold).monospacedDigit()).frame(width: 24, height: 24).background(Circle().fill(.quaternary))
                    VStack(alignment: .leading, spacing: 3) {
                        Text(t(s.0)).fontWeight(.medium)
                        Text(t(s.1)).foregroundStyle(.secondary).fixedSize(horizontal: false, vertical: true)
                    }
                }
            }
            HStack {
                Button(t(link.0)) { NSWorkspace.shared.open(URL(string: link.1)!) }.buttonStyle(SoftButtonStyle())
                Spacer()
                Button(t("Zatvori")) { dismiss() }.buttonStyle(SoftButtonStyle(prominent: true)).keyboardShortcut(.defaultAction)
            }
        }
        .padding(24).frame(width: 560)
    }
}
