import CryptoKit
import LocalAuthentication
import SwiftUI
import UserNotifications

// MARK: - Evidencija oružja

/// One line of the records a gun shop, service, shooting range or club keeps by law
/// (Zakon o oružju i municiji, čl. 91 to 97). The law asks for the JMBG here, so unlike the other
/// registries the JMBG is kept; the file is encrypted and the screen asks for Touch ID or the password.
struct WeaponEntry: Codable, Identifiable, Hashable {
    enum Kind: String, Codable, CaseIterable, Identifiable {
        case purchase, sale, ammo, consignment, repair, modification, range, lending, storage, member
        var id: String { rawValue }

        var title: String {
            switch self {
            case .purchase: "Nabavka"
            case .sale: "Prodaja oružja"
            case .ammo: "Prodaja municije"
            case .consignment: "Komisiona prodaja"
            case .repair: "Popravka"
            case .modification: "Prepravka"
            case .range: "Korišćenje strelišta"
            case .lending: "Posluga"
            case .storage: "Prijem na čuvanje"
            case .member: "Član kluba (sportski strelac)"
            }
        }
        var person: String {
            switch self {
            case .purchase: ""
            case .sale, .ammo: "Kupac"
            case .consignment: "Komitent"
            case .repair, .modification, .storage: "Vlasnik"
            case .range: "Korisnik"
            case .lending: "Korisnik posluge"
            case .member: "Član"
            }
        }
        var article: String {
            switch self {
            case .purchase: "čl. 91, 94"
            case .sale: "čl. 63, 94"
            case .ammo: "čl. 36, 64, 94"
            case .consignment: "čl. 94"
            case .repair, .modification: "čl. 60, 95"
            case .range: "čl. 67, 96"
            case .lending, .storage: "čl. 45, 92"
            case .member: "čl. 49"
            }
        }
        /// Days to report to the police: each sold weapon (čl. 63) and each modification (čl. 60).
        var reportDays: Int? { self == .sale || self == .modification ? 15 : nil }
        var hasWeapon: Bool { self != .ammo }
        var hasAmmo: Bool { [.purchase, .ammo, .range].contains(self) }
        var hasDocument: Bool { [.purchase, .sale, .ammo, .repair, .modification].contains(self) }
        var hasEnd: Bool { [.consignment, .lending, .storage].contains(self) }
        var checkInApp: Bool { self == .sale || self == .ammo }
        var noteLabel: String {
            switch self {
            case .purchase: "Napomena"
            case .modification: "Vrsta prepravke, zamenjeni delovi i oznake"
            case .repair: "Radovi"
            case .range: "Vreme korišćenja"
            default: "Napomena"
            }
        }
    }

    var id = UUID()
    var kind: Kind
    var date = Date()
    var name = "", jmbg = "", idNumber = "", address = ""
    var category = "", make = "", model = "", caliber = "", serial = ""
    /// The document the purchase or service rests on (čl. 94): number, issuer and date.
    var docNumber = "", docIssuer = "", docDate = ""
    var quantity = "", supplier = "", note = ""
    /// The oružni list was checked in the MUP application before the sale (čl. 63, 64).
    var checked = false
    var reported: Date?
    var ended: Date?
    /// Club member: when the two-yearly proof of sport activity is due (by 31 January, čl. 49).
    var due: Date?

    var weaponLine: String {
        [[make, model].filter { !$0.isEmpty }.joined(separator: " "), category.isEmpty ? "" : "kat. \(category)",
         caliber, serial.isEmpty ? "" : "br. \(serial)", quantity.isEmpty ? "" : "\(quantity) kom."]
            .filter { !$0.isEmpty }.joined(separator: ", ")
    }

    /// Days left to report to the police; nil when nothing is due or it was reported.
    func reportLeft(today: Date = Date()) -> Int? {
        guard let n = kind.reportDays, reported == nil else { return nil }
        return RegistrationReminders.daysLeft(Calendar.current.date(byAdding: .day, value: n, to: date)!, from: today)
    }

    func matches(_ query: String) -> Bool {
        let q = query.trimmingCharacters(in: .whitespaces)
        if q.isEmpty { return true }
        let hay = Script.plain([kind.title, name, jmbg, idNumber, address, make, model, caliber, serial, docNumber, supplier, note].joined(separator: " "))
        return q.split(separator: " ").allSatisfy { hay.contains(Script.plain(String($0))) }
    }

    /// Fills the person from an ID card or, when only the oružni list is read, from its owner.
    mutating func take(person doc: CardDocument) {
        name = doc.fullName; jmbg = doc.personalNumber; address = doc.field("Prebivalište")
        if doc.kind == .id { idNumber = doc.value("Broj dokumenta") }
    }

    /// Fills the weapon number `index` (0-based) and the licence as the document.
    mutating func take(licence doc: CardDocument, weapon index: Int) {
        if name.isEmpty { take(person: doc) }
        docNumber = doc.value("Broj oružnog lista"); docIssuer = doc.value("Dokument izdaje"); docDate = doc.value("Datum izdavanja")
        let items = WeaponCard.items(doc)
        guard items.indices.contains(index) else { return }
        let w = items[index]
        category = w.category; make = w.make; model = w.model; serial = w.serial
        caliber = w.caliber.components(separatedBy: " / ").first ?? w.caliber
        if kind == .range { note = note.isEmpty ? "Korisnik ima oružni list" : note }
    }
}

enum WeaponBookCheck {
    /// What to look at before saving: checks the law asks for, with the cards read for this entry.
    static func warnings(_ e: WeaponEntry, licence: CardDocument?, person: CardDocument?, today: Date = Date()) -> [String] {
        var out: [String] = []
        if e.kind.checkInApp && !e.checked {
            out.append("Pre prodaje proverite oružni list kupca u MUP aplikaciji (čl. 63, 64).")
        }
        if e.kind == .ammo, let licence {
            let cals = WeaponCard.calibers(licence).map { Script.plain($0.caliber) }
            if !e.caliber.isEmpty && !cals.contains(Script.plain(e.caliber)) {
                out.append("Kalibar \(e.caliber) nije upisan na oružnom listu kupca. Municija se prodaje samo za registrovane kalibre (čl. 36).")
            }
            if WeaponCard.personalSafety(licence) {
                out.append("Za oružje za ličnu bezbednost municija se prodaje samo uz odobrenje za nabavku municije, najviše 100 komada (čl. 36, 64). Upišite broj odobrenja u polje „Broj isprave“.")
            }
        }
        if e.kind == .ammo, let n = Int(e.quantity.filter(\.isNumber)), n > 100, licence.map(WeaponCard.personalSafety) == true {
            out.append("Odobrenje za oružje za ličnu bezbednost dozvoljava najviše 100 komada (čl. 36).")
        }
        if [.sale, .ammo].contains(e.kind), let licence, !e.jmbg.isEmpty, licence.personalNumber != e.jmbg {
            out.append("Oružni list ne glasi na kupca (\(licence.fullName)).")
        }
        if e.kind == .range, let person, let notice = WeaponForms.rangeNotice(person, today: today) { out.append(notice) }
        if let left = e.reportLeft(today: today), left < 0 {
            out.append("Rok za prijavu policiji je prošao pre \(-left) dana.")
        }
        return out
    }
}

@MainActor
final class WeaponBook: ObservableObject {
    /// --demo: invented entries in a temporary folder, never the real records.
    static let shared: WeaponBook = CommandLine.arguments.contains("--demo") ? demo() : WeaponBook(dir: HistoryStore.dir)
    static let lockKey = "weaponBookLock"

    @Published private(set) var entries: [WeaponEntry] = []
    @Published var unlocked = false
    @Published var loadError: String?
    /// A card sent from the oružni list screen, to open a new entry with it.
    @Published var pending: CardDocument?
    private let dir: URL
    private var file: URL { dir.appendingPathComponent("evidencija-oruzja.sifrovano") }
    // ponytail: the key sits next to the data (chmod 600), so backups and restores keep working without
    // a keychain that every ad-hoc signed update would ask about. It keeps the JMBG out of plain files,
    // Spotlight and copies; against someone with this Mac account, FileVault and the screen lock protect it.
    private var keyFile: URL { dir.appendingPathComponent("evidencija-oruzja.kljuc") }

    init(dir: URL) {
        self.dir = dir
        load()
    }

    private static func demo() -> WeaponBook {
        let b = WeaponBook(dir: FileManager.default.temporaryDirectory.appendingPathComponent("citac-demo-\(UUID().uuidString)"))
        let now = Date(), day = 86400.0
        let rows: [(WeaponEntry.Kind, String, String, String, String, String, Double)] = [
            (.sale, "Marko Ilić", "CZ", "75 B", "9x19", "", -3), (.ammo, "Ana Jović", "", "", "12", "50", -1),
            (.range, "Nikola Stanić", "Glock", "17", "9x19", "40", 0), (.modification, "Vuk Nikolić", "ZASTAVA", "M-70", "7,62x39", "", -20),
            (.purchase, "", "Beretta", "92", "9x19", "", -30), (.repair, "Sara Babić", "ZASTAVA", "ZP-91", "12", "", -8),
        ]
        for (i, r) in rows.enumerated() {
            var e = WeaponEntry(kind: r.0)
            e.date = now.addingTimeInterval(r.6 * day); e.name = r.1; e.jmbg = r.1.isEmpty ? "" : "01019\(85 + i)71000\(i)"
            e.idNumber = r.1.isEmpty ? "" : "00\(4711 + i)"; e.make = r.2; e.model = r.3; e.caliber = r.4; e.quantity = r.5
            e.category = r.0 == .ammo ? "" : "B"; e.serial = r.2.isEmpty ? "" : "A\(10_000 + i * 37)"
            e.supplier = r.0 == .purchase ? "Uvoznik Primer doo, Beograd" : ""; e.checked = r.0 == .sale || r.0 == .ammo
            e.note = r.0 == .range ? "od 14:00 do 15:00" : r.0 == .modification ? "zamena cevi, oznaka 8812" : ""
            b.entries.append(e)
        }
        b.unlocked = true
        return b
    }

    // MARK: Storage

    private func key() throws -> SymmetricKey {
        if let d = try? Data(contentsOf: keyFile), d.count == 32 { return SymmetricKey(data: d) }
        let k = SymmetricKey(size: .bits256)
        try FileManager.default.createDirectory(at: dir, withIntermediateDirectories: true, attributes: [.posixPermissions: 0o700])
        try k.withUnsafeBytes { Data($0) }.write(to: keyFile, options: .atomic)
        try? FileManager.default.setAttributes([.posixPermissions: 0o600], ofItemAtPath: keyFile.path)
        return k
    }

    private func load() {
        guard let sealed = try? Data(contentsOf: file) else { return }
        do {
            let json = try AES.GCM.open(try AES.GCM.SealedBox(combined: sealed), using: try key())
            entries = try JSONDecoder.iso.decode([WeaponEntry].self, from: json)
        } catch {
            loadError = "Evidencija oružja ne može da se otvori: ključ ne odgovara fajlu. Vratite rezervnu kopiju (Podešavanja › Podaci)."
        }
    }

    private func save() {
        guard loadError == nil else { return }   // never overwrite records that could not be read
        do {
            try FileManager.default.createDirectory(at: dir, withIntermediateDirectories: true, attributes: [.posixPermissions: 0o700])
            let sealed = try AES.GCM.seal(try JSONEncoder.iso.encode(entries), using: try key()).combined!
            try sealed.write(to: file, options: .atomic)
            try? FileManager.default.setAttributes([.posixPermissions: 0o600], ofItemAtPath: file.path)
        } catch { loadError = "Evidencija oružja nije sačuvana: \(error.localizedDescription)" }
    }

    func put(_ e: WeaponEntry) {
        let known = entries.contains { $0.id == e.id }
        if let i = entries.firstIndex(where: { $0.id == e.id }) { entries[i] = e } else { entries.append(e) }
        save()
        ProcessingLog.add(known ? "Izmenjen upis u evidenciji oružja" : "Upis u evidenciju oružja: \(e.kind.title)", who: e.name.isEmpty ? e.make : e.name)
        Task { await Self.schedule(e) }
    }

    func delete(_ e: WeaponEntry) {
        entries.removeAll { $0.id == e.id }
        save()
        ProcessingLog.add("Obrisan upis iz evidencije oružja", who: e.name.isEmpty ? e.make : e.name)
        if Bundle.main.bundleIdentifier != nil { UNUserNotificationCenter.current().removePendingNotificationRequests(withIdentifiers: ["weaponbook-\(e.id)"]) }
    }

    /// Reports due to the police, the nearest deadline first.
    var dueReports: [(entry: WeaponEntry, left: Int)] {
        entries.compactMap { e in e.reportLeft().map { (e, $0) } }.sorted { $0.left < $1.left }
    }

    /// Club members whose proof of sport activity is due within 60 days (or overdue).
    func dueProofs(today: Date = Date()) -> [(entry: WeaponEntry, left: Int)] {
        entries.compactMap { e in e.due.map { (e, RegistrationReminders.daysLeft($0, from: today)) } }.filter { $0.1 <= 60 }.sorted { $0.1 < $1.1 }
    }

    // MARK: Lock

    var lockOn: Bool { UserDefaults.standard.object(forKey: Self.lockKey) as? Bool ?? true }

    func unlock() {
        guard lockOn, Bundle.main.bundleIdentifier != nil else { unlocked = true; return }
        let ctx = LAContext()
        ctx.evaluatePolicy(.deviceOwnerAuthentication, localizedReason: t("otvori evidenciju oružja")) { ok, _ in
            Task { @MainActor in self.unlocked = ok }
        }
    }

    // MARK: Reminders

    /// A reminder 3 days before a police report is due, and once a year on 10 January for the yearly extract (čl. 97).
    static func schedule(_ e: WeaponEntry) async {
        guard Bundle.main.bundleIdentifier != nil else { return }
        let center = UNUserNotificationCenter.current()
        center.removePendingNotificationRequests(withIdentifiers: ["weaponbook-\(e.id)"])
        guard (try? await center.requestAuthorization(options: [.alert, .sound])) == true else { return }
        if let n = e.kind.reportDays, e.reported == nil,
           let day = Calendar.current.date(byAdding: .day, value: n - 3, to: e.date), day > Date() {
            var when = Calendar.current.dateComponents([.year, .month, .day], from: day); when.hour = 10
            let c = UNMutableNotificationContent()
            c.title = t("Prijava policiji ističe za 3 dana")
            c.body = t("\(e.kind.title): \(e.weaponLine). Rok je \(n) dana od \(ContractText.date(e.date)) (\(e.kind.article)).")
            c.sound = .default
            try? await center.add(UNNotificationRequest(identifier: "weaponbook-\(e.id)", content: c, trigger: UNCalendarNotificationTrigger(dateMatching: when, repeats: false)))
        }
        if let due = e.due, let day = Calendar.current.date(byAdding: .day, value: -30, to: due), day > Date() {
            var when = Calendar.current.dateComponents([.year, .month, .day], from: day); when.hour = 10
            let c = UNMutableNotificationContent()
            c.title = t("Dokaz o sportskoj aktivnosti za 30 dana")
            c.body = t("\(e.name): bilten takmičenja ili potvrda o članstvu predaje se policiji do \(ContractText.date(due)) (čl. 49).")
            c.sound = .default
            try? await center.add(UNNotificationRequest(identifier: "weaponbook-\(e.id)", content: c, trigger: UNCalendarNotificationTrigger(dateMatching: when, repeats: false)))
        }
        let c = UNMutableNotificationContent()
        c.title = t("Izvod iz evidencije oružja do 31. januara")
        c.body = t("Izvod iz evidencija za prošlu godinu dostavlja se policiji elektronski do 31. januara (čl. 97). Evidencija oružja › Izvezi › Izvod za MUP.")
        try? await center.add(UNNotificationRequest(identifier: "weaponbook-yearly", content: c,
                                                    trigger: UNCalendarNotificationTrigger(dateMatching: DateComponents(month: 1, day: 10, hour: 10), repeats: true)))
    }

    // MARK: Export

    nonisolated static let columns = ["Datum", "Vrsta upisa", "Ime i prezime", "JMBG", "Broj lične karte ili isprave", "Prebivalište",
                                      "Kategorija", "Marka", "Model", "Kalibar", "Fabrički broj", "Količina",
                                      "Broj isprave", "Isprava izdata od", "Datum isprave", "Dobavljač", "Napomena",
                                      "Provereno u MUP aplikaciji", "Prijavljeno policiji", "Završeno", "Dokaz o aktivnosti do"]

    nonisolated static func row(_ e: WeaponEntry) -> [String] {
        [CSV.time(e.date), e.kind.title, e.name, e.jmbg, e.idNumber, e.address, e.category, e.make, e.model, e.caliber, e.serial, e.quantity,
         e.docNumber, e.docIssuer, e.docDate, e.supplier, e.note, e.kind.checkInApp ? (e.checked ? "da" : "ne") : "",
         e.reported.map(ContractText.date) ?? (e.kind.reportDays == nil ? "" : "ne"), e.ended.map(ContractText.date) ?? "", e.due.map(ContractText.date) ?? ""]
    }

    nonisolated static func csv(_ list: [WeaponEntry]) -> Data {
        CSV.table([columns] + list.sorted { $0.date < $1.date }.map(row))
    }

    nonisolated static func year(_ list: [WeaponEntry], _ y: Int) -> [WeaponEntry] {
        list.filter { Calendar.current.component(.year, from: $0.date) == y }
    }

    /// The book for printing (the law asks for written and electronic records, čl. 97): A4 landscape, 16 rows a page.
    static func pdf(_ list: [WeaponEntry], title: String) -> Data? {
        let rows = list.sorted { $0.date < $1.date }
        let size = CGSize(width: Output.pageSize.height, height: Output.pageSize.width)
        let pages = stride(from: 0, to: max(rows.count, 1), by: 16).map { Array(rows[$0..<min($0 + 16, rows.count)]) }
        let data = NSMutableData()
        var box = CGRect(origin: .zero, size: size)
        guard let consumer = CGDataConsumer(data: data),
              let ctx = CGContext(consumer: consumer, mediaBox: &box, [kCGPDFContextTitle as String: title, kCGPDFContextCreator as String: "eIsprava"] as CFDictionary)
        else { return nil }
        for (i, chunk) in pages.enumerated() {
            let page = BookPage(title: title, rows: chunk, start: i * 16, page: i + 1, pages: pages.count).frame(width: size.width, height: size.height)
            ImageRenderer(content: page.font(.pdf(size: 7))).render { _, draw in ctx.beginPDFPage(nil); draw(ctx); ctx.endPDFPage() }
        }
        ctx.closePDF()
        return data as Data
    }

    private struct BookPage: View {
        let title: String, rows: [WeaponEntry], start, page, pages: Int
        private let widths: [CGFloat] = [22, 58, 70, 110, 70, 190, 160, 90]

        var body: some View {
            VStack(alignment: .leading, spacing: 6) {
                HStack {
                    Text(title).font(.pdf(size: 13, weight: .semibold))
                    Spacer()
                    Text("Strana \(page) od \(pages)").font(.pdf(size: 8))
                }
                line(["R. br.", "Datum", "Vrsta", "Lice (ime, JMBG, isprava)", "Prebivalište", "Oružje ili municija", "Isprava, dobavljač, napomena", "Provera i prijava"], head: true)
                ForEach(Array(rows.enumerated()), id: \.offset) { i, e in
                    line(["\(start + i + 1)", ContractText.date(e.date), e.kind.title,
                          [e.name, e.jmbg.isEmpty ? "" : "JMBG \(e.jmbg)", e.idNumber.isEmpty ? "" : "LK \(e.idNumber)"].filter { !$0.isEmpty }.joined(separator: "\n"),
                          e.address, e.weaponLine,
                          [e.docNumber.isEmpty ? "" : "\(e.docNumber) \(e.docIssuer) \(e.docDate)".trimmingCharacters(in: .whitespaces), e.supplier, e.note]
                            .filter { !$0.isEmpty }.joined(separator: "\n"),
                          [e.kind.checkInApp ? (e.checked ? "provereno" : "nije provereno") : "",
                           e.kind.reportDays == nil ? "" : e.reported.map { "prijavljeno \(ContractText.date($0))" } ?? "nije prijavljeno",
                           e.ended.map { "završeno \(ContractText.date($0))" } ?? ""].filter { !$0.isEmpty }.joined(separator: "\n")], head: false)
                }
                Spacer()
            }
            .padding(28).foregroundStyle(.black).background(.white)
        }

        private func line(_ cells: [String], head: Bool) -> some View {
            HStack(alignment: .top, spacing: 0) {
                ForEach(Array(cells.enumerated()), id: \.offset) { i, c in
                    Text(c).font(.pdf(size: 7, weight: head ? .semibold : .regular)).lineLimit(4)
                        .frame(width: widths[i], alignment: .leading).padding(3)
                        .overlay(Rectangle().stroke(.black.opacity(0.4), lineWidth: 0.4))
                }
            }
        }
    }
}

// MARK: - Screen

struct WeaponBookView: View {
    @EnvironmentObject var monitor: CardMonitor
    @ObservedObject private var book = WeaponBook.shared
    @AppStorage(WeaponBook.lockKey) private var lock = true
    @State private var query = ""
    @State private var show: WeaponEntry.Kind?
    @State private var editing: WeaponEntry?

    private var shown: [WeaponEntry] {
        book.entries.filter { (show == nil || $0.kind == show) && $0.matches(query) }.sorted { $0.date > $1.date }
    }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 20) {
                VStack(alignment: .leading, spacing: 6) {
                    HStack(alignment: .firstTextBaseline) {
                        Text(t("Evidencija oružja")).font(.system(size: 26, weight: .semibold)).tracking(-0.3)
                        Spacer()
                        if book.unlocked && !book.entries.isEmpty { exportMenu }
                    }
                    Text(t("Za prodavnice oružja, servisere, strelišta i klubove: nabavka, prodaja oružja i municije, komisiona prodaja, popravke, prepravke, korisnici strelišta, posluga i čuvanje, sa podacima koje traži Zakon o oružju i municiji (čl. 91 do 97). Lice se upisuje sa lične karte, oružje sa oružnog lista."))
                        .foregroundStyle(.secondary).fixedSize(horizontal: false, vertical: true)
                }
                if let err = book.loadError {
                    Label(t(err), systemImage: "exclamationmark.triangle.fill").foregroundStyle(.red)
                } else if !book.unlocked {
                    VStack(alignment: .leading, spacing: 10) {
                        Label(t("Evidencija je zaključana, jer sadrži JMBG kupaca i korisnika."), systemImage: "lock.fill")
                        Button(t("Otključaj (Touch ID ili lozinka)")) { book.unlock() }.buttonStyle(SoftButtonStyle(prominent: true))
                    }
                } else {
                    HStack(spacing: 10) {
                        Button { editing = newEntry() } label: { Label(t("Novi upis"), systemImage: "plus") }
                            .buttonStyle(SoftButtonStyle(prominent: true)).keyboardShortcut("n")
                            .help(t("Ubacite ličnu kartu i oružni list kupca ili vlasnika: podaci se upisuju sami."))
                        Picker(t("Prikaz"), selection: $show) {
                            Text(t("Svi upisi")).tag(WeaponEntry.Kind?.none)
                            ForEach(WeaponEntry.Kind.allCases) { Text(t($0.title)).tag(WeaponEntry.Kind?.some($0)) }
                        }
                        .fixedSize()
                        TextField(t("Pretraga: ime, JMBG, fabrički broj…"), text: $query).textFieldStyle(.roundedBorder).frame(maxWidth: 280)
                    }
                    if !book.dueReports.isEmpty { reports }
                    if !book.dueProofs().isEmpty { proofs }
                    if shown.isEmpty {
                        Text(t(book.entries.isEmpty ? "Još nema upisa." : "Nema upisa za ovu pretragu.")).foregroundStyle(.secondary)
                    } else {
                        VStack(spacing: 0) {
                            ForEach(Array(shown.enumerated()), id: \.element.id) { i, e in
                                if i > 0 { Divider() }
                                row(e).contentShape(Rectangle()).onTapGesture { editing = e }
                            }
                        }
                        .background(RoundedRectangle(cornerRadius: 10).fill(.panelFill))
                        .overlay(RoundedRectangle(cornerRadius: 10).stroke(.separator.opacity(0.6), lineWidth: 0.5))
                    }
                }
                VStack(alignment: .leading, spacing: 6) {
                    Toggle(t("Traži Touch ID ili lozinku za otvaranje evidencije"), isOn: $lock).toggleStyle(.checkbox)
                    Text(t("Evidencija se čuva šifrovana, samo na ovom Mac-u. Zakon traži da se čuva trajno i vodi i u pisanom obliku (čl. 97): štampajte knjigu (Izvezi › Knjiga za štampu) i redovno pravite rezervnu kopiju (Podešavanja › Podaci). Izvod za prošlu godinu dostavlja se policiji elektronski do 31. januara."))
                        .font(.callout).foregroundStyle(.secondary).fixedSize(horizontal: false, vertical: true)
                }
            }
            .padding(28).frame(maxWidth: 1000, alignment: .leading).frame(maxWidth: .infinity)
        }
        .sheet(item: $editing) { WeaponEntryEditor(entry: $0) }
        .onAppear {
            if !book.unlocked { book.unlock() }
            openPending()
        }
        .onChangeOf(book.pending) { _, _ in openPending() }
        .onChangeOf(book.unlocked) { _, _ in openPending() }
    }

    private func openPending() {
        guard book.unlocked, let doc = book.pending else { return }
        book.pending = nil
        var e = WeaponEntry(kind: .sale)
        if doc.kind == .weapon { e.take(licence: doc, weapon: 0) } else { e.take(person: doc) }
        editing = e
    }

    /// A new entry with the cards read in the last hour: the ID card gives the person, the oružni list the weapon.
    private func newEntry() -> WeaponEntry {
        var e = WeaponEntry(kind: show ?? .sale)
        let recent = monitor.history.filter { Date().timeIntervalSince($0.readAt) < 3600 }
        if let id = recent.first(where: { $0.kind == .id }) { e.take(person: id) }
        if let gun = recent.first(where: { $0.kind == .weapon }) { e.take(licence: gun, weapon: 0) }
        return e
    }

    private var exportMenu: some View {
        let lastYear = Calendar.current.component(.year, from: Date()) - 1
        return Menu(t("Izvezi")) {
            Button(t("Izvod za MUP za \(lastYear). (Excel, CSV)…")) {
                _ = Output.save(WeaponBook.csv(WeaponBook.year(book.entries, lastYear)), name: "izvod-evidencija-oruzja-\(lastYear)", type: "csv")
            }
            Button(t("Prikazani upisi (Excel, CSV)…")) { _ = Output.save(WeaponBook.csv(shown), name: "evidencija-oruzja", type: "csv") }
            Button(t("Knjiga za štampu (PDF)…")) {
                if let d = WeaponBook.pdf(shown, title: t("Evidencija oružja i municije")) { _ = Output.save(d, name: "knjiga-evidencije-oruzja", type: "pdf") }
            }
        }
        .fixedSize()
        .help(t("Izvod za prošlu godinu, tabela za Excel ili knjiga za štampu."))
    }

    private var reports: some View {
        VStack(alignment: .leading, spacing: 6) {
            Label(t("Prijaviti policiji (rok 15 dana)"), systemImage: "exclamationmark.bubble").font(.headline)
            ForEach(book.dueReports, id: \.entry.id) { r in
                HStack {
                    Text(t("\(r.entry.kind.title): \(r.entry.weaponLine)\(r.entry.name.isEmpty ? "" : ", \(r.entry.name)")"))
                    Spacer()
                    Text(t(r.left < 0 ? "rok prošao" : r.left == 0 ? "danas" : "još \(r.left) dana")).foregroundStyle(r.left <= 3 ? .red : .orange)
                    Button(t("Prijavljeno")) { var e = r.entry; e.reported = Date(); book.put(e) }.buttonStyle(SoftButtonStyle())
                }
            }
        }
        .padding(12).background(RoundedRectangle(cornerRadius: 10).fill(.orange.opacity(0.08)))
    }

    private var proofs: some View {
        VStack(alignment: .leading, spacing: 6) {
            Label(t("Dokaz o sportskoj aktivnosti (do 31. januara, na svake dve godine)"), systemImage: "medal").font(.headline)
            ForEach(book.dueProofs(), id: \.entry.id) { r in
                HStack {
                    Text(t("\(r.entry.name), \(r.entry.weaponLine)"))
                    Spacer()
                    Text(t(r.left < 0 ? "rok prošao" : "do \(ContractText.date(r.entry.due!))")).foregroundStyle(r.left <= 14 ? .red : .orange)
                    Button(t("Predat")) {
                        var e = r.entry
                        e.due = Calendar.current.date(byAdding: .year, value: 2, to: e.due!)
                        book.put(e)
                    }
                    .buttonStyle(SoftButtonStyle()).help(t("Pomera rok za dve godine."))
                }
            }
        }
        .padding(12).background(RoundedRectangle(cornerRadius: 10).fill(.blue.opacity(0.08)))
    }

    private func row(_ e: WeaponEntry) -> some View {
        HStack(alignment: .firstTextBaseline, spacing: 12) {
            Text(ContractText.date(e.date)).font(.callout.monospacedDigit()).frame(width: 88, alignment: .leading)
            Text(t(e.kind.title)).font(.callout.weight(.medium)).frame(width: 150, alignment: .leading)
            VStack(alignment: .leading, spacing: 2) {
                Text(t(e.name.isEmpty ? e.supplier : e.name))
                Text(t(e.weaponLine)).font(.callout).foregroundStyle(.secondary)
            }
            Spacer()
            if e.kind.hasEnd && e.ended == nil { Text(t("u toku")).font(.caption).foregroundStyle(.blue) }
            if e.kind.checkInApp && !e.checked { Text(t("nije provereno")).font(.caption).foregroundStyle(.orange) }
        }
        .padding(.horizontal, 12).padding(.vertical, 8)
    }
}

struct WeaponEntryEditor: View {
    @State var entry: WeaponEntry
    @EnvironmentObject var monitor: CardMonitor
    @ObservedObject private var book = WeaponBook.shared
    @Environment(\.dismiss) private var dismiss
    @State private var licence: CardDocument?
    @State private var person: CardDocument?
    @State private var weaponIndex = 0
    @State private var confirmDelete = false

    private var isNew: Bool { !book.entries.contains { $0.id == entry.id } }
    private var recent: [CardDocument] { monitor.history.filter { Date().timeIntervalSince($0.readAt) < 3600 } }

    var body: some View {
        VStack(alignment: .leading, spacing: 14) {
            HStack {
                Text(t(isNew ? "Novi upis u evidenciju oružja" : "Upis u evidenciju oružja")).font(.title2.weight(.semibold))
                Spacer()
                Text(t(entry.kind.article)).foregroundStyle(.secondary)
            }
            HStack(spacing: 12) {
                Picker(t("Vrsta upisa"), selection: $entry.kind) { ForEach(WeaponEntry.Kind.allCases) { Text(t($0.title)).tag($0) } }.fixedSize()
                DatePicker(t("Datum"), selection: $entry.date).datePickerStyle(.field).fixedSize()
            }
            cardButtons
            ScrollView {
                Form {
                    if !entry.kind.person.isEmpty {
                        Section(t(entry.kind.person)) {
                            TextField(t("Ime i prezime"), text: $entry.name)
                            TextField(t("JMBG"), text: $entry.jmbg)
                            TextField(t("Broj lične karte ili pasoša"), text: $entry.idNumber)
                            TextField(t("Prebivalište"), text: $entry.address)
                        }
                    }
                    Section(t(entry.kind.hasWeapon ? "Oružje" : "Municija")) {
                        if entry.kind.hasWeapon {
                            TextField(t("Kategorija"), text: $entry.category)
                            TextField(t("Marka"), text: $entry.make)
                            TextField(t("Model"), text: $entry.model)
                            TextField(t("Fabrički broj"), text: $entry.serial)
                        }
                        TextField(t("Kalibar"), text: $entry.caliber)
                        if entry.kind.hasAmmo { TextField(t("Količina municije (komada)"), text: $entry.quantity) }
                    }
                    if entry.kind.hasDocument || entry.kind == .purchase {
                        Section(t(entry.kind == .purchase ? "Isprava i dobavljač" : "Isprava (oružni list ili odobrenje)")) {
                            TextField(t("Broj isprave"), text: $entry.docNumber)
                            TextField(t("Izdao"), text: $entry.docIssuer)
                            TextField(t("Datum izdavanja"), text: $entry.docDate)
                            if entry.kind == .purchase { TextField(t("Dobavljač (naziv i sedište)"), text: $entry.supplier) }
                        }
                    }
                    Section(t("Ostalo")) {
                        TextField(t(entry.kind.noteLabel), text: $entry.note, axis: .vertical)
                        if entry.kind.checkInApp { Toggle(t("Oružni list proveren u MUP aplikaciji"), isOn: $entry.checked) }
                        if entry.kind.reportDays != nil {
                            Toggle(t("Prijavljeno policiji"), isOn: Binding(get: { entry.reported != nil }, set: { entry.reported = $0 ? Date() : nil }))
                        }
                        if entry.kind == .member {
                            DatePicker(t("Dokaz o aktivnosti predati do"), selection: Binding(
                                get: { entry.due ?? WeaponDeadlines.Kind.sport.suggestion(WeaponCard.demo()) },
                                set: { entry.due = $0 }), displayedComponents: .date)
                        }
                        if entry.kind.hasEnd {
                            Toggle(t(entry.kind == .lending ? "Oružje vraćeno" : entry.kind == .storage ? "Oružje preuzeto" : "Komision završen"),
                                   isOn: Binding(get: { entry.ended != nil }, set: { entry.ended = $0 ? Date() : nil }))
                        }
                    }
                }
                .formStyle(.grouped)
            }
            .frame(height: 380)
            let warnings = WeaponBookCheck.warnings(entry, licence: licence, person: person)
            ForEach(warnings, id: \.self) { w in
                Label(t(w), systemImage: "exclamationmark.triangle.fill").foregroundStyle(.orange).font(.callout).fixedSize(horizontal: false, vertical: true)
            }
            HStack {
                if !isNew {
                    Button(t("Obriši"), role: .destructive) { confirmDelete = true }.buttonStyle(SoftButtonStyle())
                }
                Spacer()
                Button(t("Odustani")) { dismiss() }.buttonStyle(SoftButtonStyle()).keyboardShortcut(.cancelAction)
                Button(t("Sačuvaj")) {
                    if entry.kind == .member && entry.due == nil { entry.due = WeaponDeadlines.Kind.sport.suggestion(WeaponCard.demo()) }
                    book.put(entry); dismiss()
                }.buttonStyle(SoftButtonStyle(prominent: true)).keyboardShortcut(.defaultAction)
            }
        }
        .padding(24).frame(width: 640)
        .confirmationDialog(t("Obrisati upis iz evidencije?"), isPresented: $confirmDelete) {
            Button(t("Obriši"), role: .destructive) { book.delete(entry); dismiss() }
        } message: { Text(t("Zakon traži da se evidencija čuva trajno (čl. 97). Brišite samo upis koji je greškom napravljen.")) }
        .onAppear {
            person = recent.first { $0.kind == .id && $0.personalNumber == entry.jmbg }
            licence = recent.first { $0.kind == .weapon && ($0.personalNumber == entry.jmbg || $0.value("Broj oružnog lista") == entry.docNumber) }
        }
    }

    private var cardButtons: some View {
        let id = recent.first { $0.kind == .id }, gun = recent.first { $0.kind == .weapon }
        return HStack(spacing: 8) {
            Button(t(id.map { "Sa lične karte: \($0.fullName)" } ?? "Ubacite ličnu kartu")) {
                if let id { entry.take(person: id); person = id }
            }
            .buttonStyle(SoftButtonStyle()).disabled(id == nil).fixedSize()
            if let gun {
                let items = WeaponCard.items(gun)
                Picker(t("Oružje"), selection: $weaponIndex) {
                    ForEach(items.indices, id: \.self) { Text(t("\($0 + 1). \(items[$0].make) \(items[$0].model) \(items[$0].caliber)")).tag($0) }
                }
                .fixedSize()
                Button(t("Sa oružnog lista")) { entry.take(licence: gun, weapon: weaponIndex); licence = gun }.buttonStyle(SoftButtonStyle())
            } else {
                Text(t("Oružni list nije očitan u poslednjih sat vremena.")).font(.callout).foregroundStyle(.secondary)
            }
        }
    }
}
