import SwiftUI
import Security

// MARK: - Screens of the "Paušal" section

enum PausalTab: String, CaseIterable, Identifiable, Hashable {
    case overview, documents, parties, products, activities, kpo, taxes, sef, tools, firm, archive
    var id: String { rawValue }
    var title: String {
        switch self {
        case .overview: "Pregled"
        case .documents: "Fakture"
        case .parties: "Kupci"
        case .products: "Magacin"
        case .activities: "Sati rada"
        case .kpo: "KPO knjiga"
        case .taxes: "Porezi"
        case .sef: "eFaktura"
        case .tools: "Alati"
        case .firm: "Firma"
        case .archive: "Arhiva"
        }
    }
    var symbol: String {
        switch self {
        case .overview: "chart.bar.xaxis"
        case .documents: "doc.plaintext"
        case .parties: "person.2.crop.square.stack"
        case .products: "shippingbox"
        case .activities: "clock"
        case .kpo: "book.closed"
        case .taxes: "building.columns"
        case .sef: "tray.and.arrow.down"
        case .tools: "wrench.adjustable"
        case .firm: "building.2"
        case .archive: "archivebox"
        }
    }
    var help: String {
        switch self {
        case .overview: "Prihod po mesecima, limiti od 6 i 8 miliona, neplaćene fakture, rokovi i preporuke."
        case .documents: "Fakture, predračuni, avansni računi, knjižna odobrenja, ponude, otpremnice, narudžbenice i prijemnice."
        case .parties: "Kupci i dobavljači, sa istorijom dokumenata i ugovorima sa rokom."
        case .products: "Proizvodi i usluge, cene, bar kodovi, stanje i vrednost zaliha, normativi."
        case .activities: "Sati rada po klijentu; faktura iz neplaćenih sati jednim klikom."
        case .kpo: "Knjiga o ostvarenom prometu: vodi se sama iz faktura, izvoz u PDF i Excel."
        case .taxes: "Uplatnice za porez i doprinose sa QR kodom, poreski kalendar i podsetnici."
        case .sef: "Slanje faktura u eFakturu (SEF), statusi i ulazne fakture sa rokom od 15 dana."
        case .tools: "Test samostalnosti, kalkulator poreza i doprinosa, šifre plaćanja."
        case .firm: "Podaci firme na fakturi, više firmi, računi, logo, numeracija."
        case .archive: "Poreska rešenja, APR izvodi, ugovori i drugi dokumenti firme, sa rokom čuvanja."
        }
    }
    var feature: License.Feature {
        switch self {
        case .kpo: .kpo
        case .taxes: .taxes
        case .sef: .sef
        case .tools: .pausalTools
        default: .invoices
        }
    }
    /// Sidebar order: shortest name first (user's rule for every sidebar section).
    static var sidebarOrder: [PausalTab] { allCases.sorted { t($0.title).count < t($1.title).count } }
}

// MARK: - Model

/// The entrepreneur's business (agency). One person can run several; each has its own documents and numbering.
struct Firm: Codable, Identifiable, Hashable {
    var id = UUID()
    var name = ""                 // "Petar Petrović PR Studio Primer Beograd"
    var owner = ""                // name of the entrepreneur, signs the invoices
    var address = ""
    var postal = ""
    var city = ""
    var pib = ""
    var mb = ""
    var activity = ""             // šifra delatnosti
    var accounts: [String] = []   // current accounts, first one goes on the invoice and the QR code
    var email = ""
    var phone = ""
    var website = ""
    var logo: Data?
    var place = ""                // place of issue
    var note = ""                 // default note on invoices
    var numbering = "{n}/{yyyy}"  // {n} running number in the year, {yyyy} year, {yy} short year
    var cyrillic = false          // documents in Cyrillic
    var dueDays = 15
    // Tax decision (rešenje): monthly amounts and payment data, copied from the decision
    var taxes: [TaxLine] = TaxLine.defaults
    var sefDemo = false
    var created = Date()

    var shownName: String { name.isEmpty ? "Nova firma" : name }
    var account: String { accounts.first ?? "" }
}

/// One payment from the tax decision (porez, PIO, zdravstvo, nezaposlenost).
struct TaxLine: Codable, Identifiable, Hashable {
    var id = UUID()
    var title: String
    var amount: Double = 0
    var account = ""
    var model = "97"
    var reference = ""
    static var defaults: [TaxLine] {
        ["Porez na prihode od samostalne delatnosti", "Doprinos za PIO", "Doprinos za zdravstveno osiguranje",
         "Doprinos za slučaj nezaposlenosti"].map { TaxLine(title: $0) }
    }
}

/// Buyer or supplier.
struct Party: Codable, Identifiable, Hashable {
    var id = UUID()
    var firmID: UUID
    var name = ""
    var pib = ""
    var mb = ""
    var jbkjs = ""                // public sector buyers
    var address = ""
    var postal = ""
    var city = ""
    var country = "Srbija"
    var countryCode = "RS"
    var email = ""
    var phone = ""
    var person = false            // natural person (data from the ID card)
    var supplier = false
    var vatID = ""                // foreign VAT number
    var account = ""              // supplier's account, for payment orders
    var currency = "RSD"
    var note = ""
    var contracts: [PartyContract] = []
    var created = Date()

    var foreign: Bool { countryCode != "RS" }
    var shownName: String { name.isEmpty ? "Bez naziva" : name }
    var addressLine: String { [address, [postal, city].filter { !$0.isEmpty }.joined(separator: " "), foreign ? country : ""].filter { !$0.isEmpty }.joined(separator: ", ") }

    func matches(_ q: String) -> Bool {
        let q = q.trimmingCharacters(in: .whitespaces)
        guard !q.isEmpty else { return true }
        let hay = [name, pib, mb, city, email].joined(separator: " ")
        return q.split(separator: " ").allSatisfy { hay.range(of: $0, options: [.caseInsensitive, .diacriticInsensitive]) != nil }
    }
}

/// Contract with a client or supplier, with a reminder before it ends.
struct PartyContract: Codable, Identifiable, Hashable {
    var id = UUID()
    var title = ""
    var from = Date()
    var until = Calendar.current.date(byAdding: .year, value: 1, to: Date())!
    var amount: Double = 0
    var note = ""
}

enum ItemKind: String, Codable, CaseIterable { case service, goods
    var title: String { self == .service ? "Usluga" : "Proizvod" }
}

struct Product: Codable, Identifiable, Hashable {
    var id = UUID()
    var firmID: UUID
    var name = ""
    var unit = "kom"
    var price: Double = 0
    var currency = "RSD"
    var kind: ItemKind = .service
    var barcode = ""
    var code = ""
    var trackStock = false
    var minStock: Double = 0
    /// Normative: selling one unit takes these materials from stock.
    var components: [Component] = []
    struct Component: Codable, Hashable, Identifiable { var id = UUID(); var productID: UUID; var qty: Double }

    func matches(_ q: String) -> Bool {
        let q = q.trimmingCharacters(in: .whitespaces)
        guard !q.isEmpty else { return true }
        return [name, barcode, code].joined(separator: " ").range(of: q, options: [.caseInsensitive, .diacriticInsensitive]) != nil
    }
}

enum DocKind: String, Codable, CaseIterable, Identifiable {
    case invoice, proforma, advance, credit, offer, delivery, order, receipt
    var id: String { rawValue }
    var title: String {
        switch self {
        case .invoice: "Faktura"
        case .proforma: "Predračun"
        case .advance: "Avansni račun"
        case .credit: "Knjižno odobrenje"
        case .offer: "Ponuda"
        case .delivery: "Otpremnica"
        case .order: "Narudžbenica"
        case .receipt: "Prijemnica"
        }
    }
    var english: String {
        switch self {
        case .invoice: "Invoice"
        case .proforma: "Proforma invoice"
        case .advance: "Advance invoice"
        case .credit: "Credit note"
        case .offer: "Quotation"
        case .delivery: "Delivery note"
        case .order: "Purchase order"
        case .receipt: "Goods receipt"
        }
    }
    var plural: String {
        switch self {
        case .invoice: "Fakture"
        case .proforma: "Predračuni"
        case .advance: "Avansni računi"
        case .credit: "Knjižna odobrenja"
        case .offer: "Ponude"
        case .delivery: "Otpremnice"
        case .order: "Narudžbenice"
        case .receipt: "Prijemnice"
        }
    }
    var symbol: String {
        switch self {
        case .invoice: "doc.text"
        case .proforma: "doc.text.magnifyingglass"
        case .advance: "banknote"
        case .credit: "arrow.uturn.backward.circle"
        case .offer: "text.bubble"
        case .delivery: "shippingbox"
        case .order: "cart"
        case .receipt: "tray.and.arrow.down"
        }
    }
    /// Income documents: entered in the KPO book and counted toward the limits.
    var income: Bool { self == .invoice || self == .advance || self == .credit }
    /// Documents to suppliers (order) and from them (receipt).
    var supplierSide: Bool { self == .order || self == .receipt }
    /// Payment can be recorded and the QR code shown.
    var payable: Bool { self == .invoice || self == .advance || self == .proforma }
    /// Numbering prefix, so each kind runs its own numbers.
    var prefix: String {
        switch self {
        case .invoice: ""
        case .proforma: "PR-"
        case .advance: "AV-"
        case .credit: "KO-"
        case .offer: "PON-"
        case .delivery: "OTP-"
        case .order: "NAR-"
        case .receipt: "PRI-"
        }
    }
}

struct DocLine: Codable, Identifiable, Hashable {
    var id = UUID()
    var productID: UUID?
    var name = ""
    var unit = "kom"
    var qty: Double = 1
    var price: Double = 0
    var discount: Double = 0      // percent
    var kind: ItemKind = .service
    var amount: Double { (qty * price * (1 - discount / 100) * 100).rounded() / 100 }
}

struct Payment: Codable, Identifiable, Hashable {
    var id = UUID()
    var date = Date()
    var amount: Double
}

enum DocLanguage: String, Codable, CaseIterable {
    case serbian, english
    var title: String { self == .serbian ? "Srpski" : "Engleski" }
}

/// SEF data of a sent document.
struct SefState: Codable, Hashable {
    var salesInvoiceID: Int?
    var requestID: String
    var status = "Sending"
    var sent = Date()
    var checked: Date?
    var comment = ""
}

struct PausalDoc: Codable, Identifiable, Hashable {
    var id = UUID()
    var firmID: UUID
    var kind: DocKind
    var number = ""
    var party: Party?                 // copy at the time of issue: later edits of the client do not change an issued document
    var issueDate = Date()
    var tradeDate = Date()
    var dueDate = Calendar.current.date(byAdding: .day, value: 15, to: Date())!
    var place = ""
    var currency = "RSD"
    var rate: Double = 1              // RSD for one unit of the currency (NBS middle rate)
    var language: DocLanguage = .serbian
    var lines: [DocLine] = [DocLine()]
    var note = ""
    var contractNumber = ""
    var payments: [Payment] = []
    var advanceIDs: [UUID] = []       // advance invoices deducted in this final invoice
    var relatedID: UUID?              // credit note: the invoice it corrects; delivery note: its invoice; invoice: its offer
    var cancelled = false
    var sentAt: Date?
    var sef: SefState?
    var recurringMonths = 0           // 0 = not recurring
    var nextRecurring: Date?
    var reminded: Date?               // last payment reminder
    var created = Date()

    var total: Double { lines.reduce(0) { $0 + $1.amount } * (kind == .credit ? -1 : 1) }
    var totalRSD: Double { (total * rate * 100).rounded() / 100 }
    var paid: Double { payments.reduce(0) { $0 + $1.amount } }
    var partyName: String { party?.shownName ?? "Bez kupca" }

    enum Status: String { case draft = "Nacrt", sent = "Izdata", paid = "Plaćena", partly = "Delimično plaćena", cancelled = "Stornirana", overdue = "Kasni" }
}

/// Hand entry in the KPO book (income outside the app, e.g. cash before the app was used).
struct KPOManual: Codable, Identifiable, Hashable {
    var id = UUID()
    var firmID: UUID
    var date = Date()
    var text = ""
    var goods: Double = 0
    var services: Double = 0
}

struct Activity: Codable, Identifiable, Hashable {
    var id = UUID()
    var firmID: UUID
    var partyID: UUID?
    var date = Date()
    var hours: Double = 1
    var text = ""
    var rate: Double = 0
    var invoiceID: UUID?
}

/// Own deadline in the tax calendar (eko taksa, komunalna taksa, rate…).
struct Deadline: Codable, Identifiable, Hashable {
    var id = UUID()
    var firmID: UUID
    var title = ""
    var date = Date()
    var amount: Double = 0
    var repeatYearly = false
    var paid: [String] = []           // years marked as paid ("2026")
}

/// Incoming e-invoice from SEF.
struct IncomingInvoice: Codable, Identifiable, Hashable {
    var id: Int
    var firmID: UUID
    var number = ""
    var type = "Invoice"
    var supplier = ""
    var supplierPIB = ""
    var amount: Double = 0
    var currency = "RSD"
    var status = "New"
    var sent = Date()
    var delivery: Date?
    var due: Date?
    var notified = false
    /// 15 days from receipt to accept or reject; after that the invoice counts as rejected.
    var deadline: Date { Calendar.current.date(byAdding: .day, value: 15, to: sent) ?? sent }
    var open: Bool { status == "New" || status == "Seen" || status == "ReNotified" }
}

/// Monthly tax payments marked as paid: "<firm>|2026-11".
struct PausalData: Codable {
    var firms: [Firm] = []
    var parties: [Party] = []
    var products: [Product] = []
    var docs: [PausalDoc] = []
    var kpo: [KPOManual] = []
    var activities: [Activity] = []
    var deadlines: [Deadline] = []
    var incoming: [IncomingInvoice] = []
    var taxPaid: [String] = []
    var selected: UUID?
    // Added in 2.34: files attached to documents, archive, saved payees, limit alerts already sent
    var attachments: [UUID: [String]] = [:]      // document id -> file names in the attachments folder
    var archive: [ArchiveItem] = []
    var payees: [Payee] = []
    var limitAlerts: [String] = []               // "firm|year|6M|80"

    init() {}

    /// Every list is optional, so a file from an older version still opens after new lists are added.
    init(from decoder: Decoder) throws {
        let c = try decoder.container(keyedBy: CodingKeys.self)
        firms = try c.decodeIfPresent([Firm].self, forKey: .firms) ?? []
        parties = try c.decodeIfPresent([Party].self, forKey: .parties) ?? []
        products = try c.decodeIfPresent([Product].self, forKey: .products) ?? []
        docs = try c.decodeIfPresent([PausalDoc].self, forKey: .docs) ?? []
        kpo = try c.decodeIfPresent([KPOManual].self, forKey: .kpo) ?? []
        activities = try c.decodeIfPresent([Activity].self, forKey: .activities) ?? []
        deadlines = try c.decodeIfPresent([Deadline].self, forKey: .deadlines) ?? []
        incoming = try c.decodeIfPresent([IncomingInvoice].self, forKey: .incoming) ?? []
        taxPaid = try c.decodeIfPresent([String].self, forKey: .taxPaid) ?? []
        selected = try c.decodeIfPresent(UUID.self, forKey: .selected)
        attachments = try c.decodeIfPresent([UUID: [String]].self, forKey: .attachments) ?? [:]
        archive = try c.decodeIfPresent([ArchiveItem].self, forKey: .archive) ?? []
        payees = try c.decodeIfPresent([Payee].self, forKey: .payees) ?? []
        limitAlerts = try c.decodeIfPresent([String].self, forKey: .limitAlerts) ?? []
    }
}

/// A file kept in the Paušal archive (tax decision, APR excerpt, own document).
struct ArchiveItem: Codable, Identifiable, Hashable {
    var id = UUID()
    var firmID: UUID
    var title = ""
    var category = "Ostalo"
    var file = ""                 // file name inside the archive folder
    var date = Date()
    var keepYears = 0             // 0 = keep permanently
    var note = ""

    static let categories: [(String, Int)] = [("Poresko rešenje", 10), ("APR izvod i rešenje", 0), ("Ugovor", 10),
                                              ("Izvod iz banke", 10), ("Ulazna faktura", 10), ("Ostalo", 0)]
    var keepUntil: Date? { keepYears == 0 ? nil : Calendar.current.date(byAdding: .year, value: keepYears, to: date) }
}

/// A saved recipient for payment orders.
struct Payee: Codable, Identifiable, Hashable {
    var id = UUID()
    var firmID: UUID
    var name = ""
    var account = ""
    var code = "221"
    var model = ""
    var reference = ""
    var purpose = ""
}

// MARK: - Store

@MainActor
final class PausalStore: ObservableObject {
    static let shared: PausalStore = CommandLine.arguments.contains("--demo") ? demo()
        : PausalStore(dir: HistoryStore.dir)

    @Published var data = PausalData() { didSet { save() } }
    let dir: URL
    private var file: URL { dir.appendingPathComponent("pausal.json") }

    init(dir: URL) {
        self.dir = dir
        guard let d = try? Data(contentsOf: file) else { return }
        if let v = try? Self.decoder.decode(PausalData.self, from: d) { data = v; return }
        // Unreadable (e.g. written by a newer version): keep a copy before the first save overwrites it
        let stamp = Int(Date().timeIntervalSince1970)
        try? FileManager.default.copyItem(at: file, to: dir.appendingPathComponent("pausal-\(stamp).unreadable.json"))
    }

    // MARK: Firm

    var firm: Firm? {
        data.firms.first { $0.id == data.selected } ?? data.firms.first
    }
    var firmID: UUID? { firm?.id }

    @discardableResult func addFirm() -> Firm {
        let f = Firm()
        data.firms.append(f)
        data.selected = f.id
        return f
    }

    func update(_ f: Firm) {
        guard let i = data.firms.firstIndex(where: { $0.id == f.id }) else { return }
        data.firms[i] = f
    }

    // MARK: Lists of the selected firm

    var parties: [Party] { data.parties.filter { $0.firmID == firmID }.sorted { $0.name.localizedCaseInsensitiveCompare($1.name) == .orderedAscending } }
    var products: [Product] { data.products.filter { $0.firmID == firmID }.sorted { $0.name.localizedCaseInsensitiveCompare($1.name) == .orderedAscending } }
    var docs: [PausalDoc] { data.docs.filter { $0.firmID == firmID }.sorted { ($0.issueDate, $0.created) > ($1.issueDate, $1.created) } }
    var activities: [Activity] { data.activities.filter { $0.firmID == firmID }.sorted { $0.date > $1.date } }
    var deadlines: [Deadline] { data.deadlines.filter { $0.firmID == firmID }.sorted { $0.date < $1.date } }
    var incoming: [IncomingInvoice] { data.incoming.filter { $0.firmID == firmID }.sorted { $0.sent > $1.sent } }

    func party(_ id: UUID?) -> Party? { data.parties.first { $0.id == id } }
    func product(_ id: UUID?) -> Product? { data.products.first { $0.id == id } }
    func doc(_ id: UUID?) -> PausalDoc? { data.docs.first { $0.id == id } }

    func upsert(_ p: Party) {
        if let i = data.parties.firstIndex(where: { $0.id == p.id }) { data.parties[i] = p } else { data.parties.append(p) }
    }
    func upsert(_ p: Product) {
        if let i = data.products.firstIndex(where: { $0.id == p.id }) { data.products[i] = p } else { data.products.append(p) }
    }
    func upsert(_ a: Activity) {
        if let i = data.activities.firstIndex(where: { $0.id == a.id }) { data.activities[i] = a } else { data.activities.append(a) }
    }
    func upsert(_ d: Deadline) {
        if let i = data.deadlines.firstIndex(where: { $0.id == d.id }) { data.deadlines[i] = d } else { data.deadlines.append(d) }
    }
    func upsert(_ k: KPOManual) {
        if let i = data.kpo.firstIndex(where: { $0.id == k.id }) { data.kpo[i] = k } else { data.kpo.append(k) }
    }
    func upsert(_ d: PausalDoc) {
        if let i = data.docs.firstIndex(where: { $0.id == d.id }) { data.docs[i] = d } else { data.docs.append(d) }
    }

    func delete(party: Party) { data.parties.removeAll { $0.id == party.id } }
    func delete(product: Product) { data.products.removeAll { $0.id == product.id } }
    func delete(activity: Activity) { data.activities.removeAll { $0.id == activity.id } }
    func delete(deadline: Deadline) { data.deadlines.removeAll { $0.id == deadline.id } }
    func delete(kpo: KPOManual) { data.kpo.removeAll { $0.id == kpo.id } }
    /// Only drafts are deleted; an issued document is cancelled (storno), so numbering has no gaps.
    func delete(doc: PausalDoc) { data.docs.removeAll { $0.id == doc.id } }

    // MARK: Documents

    /// Next number for the kind in the year of the date, from the firm's pattern.
    func nextNumber(_ kind: DocKind, firm: Firm, date: Date) -> String {
        let year = Calendar.current.component(.year, from: date)
        let used = data.docs.filter { $0.firmID == firm.id && $0.kind == kind && Calendar.current.component(.year, from: $0.issueDate) == year }
        let n = (used.compactMap { Self.runningNumber($0.number) }.max() ?? 0) + 1
        return kind.prefix + firm.numbering
            .replacingOccurrences(of: "{n}", with: String(n))
            .replacingOccurrences(of: "{yyyy}", with: String(year))
            .replacingOccurrences(of: "{yy}", with: String(year % 100))
    }

    /// First run of digits in the number ("PR-12/2026" -> 12).
    nonisolated static func runningNumber(_ s: String) -> Int? {
        let digits = s.drop { !$0.isNumber }.prefix { $0.isNumber }
        return Int(digits)
    }

    func newDoc(_ kind: DocKind, party: Party? = nil) -> PausalDoc? {
        guard let f = firm else { return nil }
        var d = PausalDoc(firmID: f.id, kind: kind)
        d.number = nextNumber(kind, firm: f, date: d.issueDate)
        d.party = party
        d.place = f.place.isEmpty ? f.city : f.place
        d.note = kind.income || kind == .proforma ? f.note : ""
        d.dueDate = Calendar.current.date(byAdding: .day, value: kind == .offer ? 30 : f.dueDays, to: d.issueDate)!
        if let p = party, p.currency != "RSD" { d.currency = p.currency; d.language = p.foreign ? .english : .serbian }
        return d
    }

    /// Offer or proforma becomes an invoice; an invoice gets its delivery note; a supplier order its receipt.
    func convert(_ src: PausalDoc, to kind: DocKind) -> PausalDoc? {
        guard var d = newDoc(kind, party: src.party) else { return nil }
        d.lines = src.lines.map { var l = $0; l.id = UUID(); return l }
        d.currency = src.currency; d.rate = src.rate; d.language = src.language
        d.contractNumber = src.contractNumber
        d.relatedID = src.id
        if kind == .credit { d.note = "Knjižno odobrenje za dokument \(src.number)" }
        return d
    }

    /// Unpaid advance invoices of the client that a final invoice can deduct.
    func openAdvances(for party: Party?, excluding doc: PausalDoc) -> [PausalDoc] {
        docs.filter { a in a.kind == .advance && !a.cancelled && a.party?.id == party?.id && a.paid > 0 &&
            !data.docs.contains { other in other.id != doc.id && other.advanceIDs.contains(a.id) } }
    }

    func advancesTotal(_ d: PausalDoc) -> Double { d.advanceIDs.compactMap { doc($0)?.total }.reduce(0, +) }
    func payable(_ d: PausalDoc) -> Double { max(0, d.total - advancesTotal(d)) }

    func status(_ d: PausalDoc, today: Date = Date()) -> PausalDoc.Status {
        if d.cancelled { return .cancelled }
        guard d.kind.payable else { return d.sentAt == nil ? .draft : .sent }
        let due = payable(d)
        if d.paid > 0 { return d.paid >= due - 0.005 ? .paid : .partly }
        if d.sentAt == nil { return .draft }
        return d.dueDate < Calendar.current.startOfDay(for: today) && d.kind != .proforma ? .overdue : .sent
    }

    func unpaid(today: Date = Date()) -> [PausalDoc] {
        docs.filter { ($0.kind == .invoice || $0.kind == .advance) && [.sent, .partly, .overdue].contains(status($0, today: today)) }
    }

    /// Recurring invoices that are due: a draft copy with new dates; the original moves its next date.
    @discardableResult func runRecurring(today: Date = Date()) -> [PausalDoc] {
        var made: [PausalDoc] = []
        for d in data.docs where d.recurringMonths > 0 {
            guard let next = d.nextRecurring, next <= today, let f = data.firms.first(where: { $0.id == d.firmID }) else { continue }
            var copy = d
            copy.id = UUID(); copy.issueDate = next; copy.tradeDate = next
            copy.dueDate = Calendar.current.date(byAdding: .day, value: f.dueDays, to: next)!
            copy.number = nextNumber(d.kind, firm: f, date: next)
            copy.payments = []; copy.sentAt = nil; copy.sef = nil; copy.recurringMonths = 0; copy.nextRecurring = nil
            copy.created = Date(); copy.reminded = nil; copy.cancelled = false
            copy.lines = d.lines.map { var l = $0; l.id = UUID(); return l }
            var orig = d
            orig.nextRecurring = Calendar.current.date(byAdding: .month, value: d.recurringMonths, to: next)
            upsert(orig); upsert(copy)
            made.append(copy)
        }
        return made
    }

    // MARK: Stock

    /// Stock of a product: receipts add, invoices and delivery notes take (by normative when there is one).
    /// A delivery note made from an invoice is not counted twice.
    func stock(_ p: Product) -> Double {
        var q = 0.0
        let firmDocs = data.docs.filter { $0.firmID == p.firmID && !$0.cancelled }
        let deliveredInvoices = Set(firmDocs.filter { $0.kind == .delivery }.compactMap(\.relatedID))
        for d in firmDocs {
            let sign: Double
            switch d.kind {
            case .receipt: sign = 1
            case .delivery: sign = -1
            case .invoice: sign = deliveredInvoices.contains(d.id) ? 0 : -1
            case .credit: sign = 1
            default: sign = 0
            }
            guard sign != 0 else { continue }
            for l in d.lines {
                if l.productID == p.id, sign > 0 || product(l.productID)?.components.isEmpty != false { q += sign * l.qty }
                if sign < 0, let sold = product(l.productID) {
                    for c in sold.components where c.productID == p.id { q -= l.qty * c.qty }
                }
            }
        }
        return q
    }

    /// Last purchase price from a receipt, for the stock value.
    func cost(_ p: Product) -> Double {
        data.docs.filter { $0.kind == .receipt && !$0.cancelled }.sorted { $0.issueDate > $1.issueDate }
            .lazy.compactMap { $0.lines.first { $0.productID == p.id }?.price }.first ?? p.price
    }

    // MARK: KPO and limits

    struct KPORow: Identifiable, Hashable {
        let id: UUID
        let date: Date
        let text: String
        let goods: Double
        let services: Double
        var total: Double { goods + services }
        let docID: UUID?
    }

    /// The KPO book for a year: every issued income document on its trade date (advance on its date),
    /// in dinars at the rate on the document, plus hand entries.
    /// ponytail: booking on the trade date of the invoice; confirm with the bookkeeper (ROADMAP).
    func kpo(year: Int, firm: UUID? = nil) -> [KPORow] {
        let fid = firm ?? firmID
        let cal = Calendar.current
        var rows: [KPORow] = []
        for d in data.docs where d.firmID == fid && d.kind.income && !d.cancelled && d.sentAt != nil && cal.component(.year, from: d.tradeDate) == year {
            let sign: Double = d.kind == .credit ? -1 : 1
            var goods = 0.0, services = 0.0
            for l in d.lines { if l.kind == .goods { goods += l.amount } else { services += l.amount } }
            // A final invoice deducts the advances already booked
            let adv = advancesTotal(d)
            if adv > 0, goods + services > 0 {
                let share = adv / (goods + services)
                goods -= goods * share; services -= services * share
            }
            let r = d.rate
            rows.append(KPORow(id: d.id, date: d.tradeDate, text: "\(d.kind.title) \(d.number), \(d.partyName)",
                               goods: sign * (goods * r * 100).rounded() / 100, services: sign * (services * r * 100).rounded() / 100, docID: d.id))
        }
        for m in data.kpo where m.firmID == fid && cal.component(.year, from: m.date) == year {
            rows.append(KPORow(id: m.id, date: m.date, text: m.text, goods: m.goods, services: m.services, docID: nil))
        }
        return rows.sorted { $0.date < $1.date }
    }

    /// Income in dinars between two dates (KPO rules).
    func income(from: Date, to: Date, firm: UUID? = nil) -> Double {
        let cal = Calendar.current
        let years = cal.component(.year, from: from)...cal.component(.year, from: to)
        return years.flatMap { kpo(year: $0, firm: firm) }.filter { $0.date >= from && $0.date <= to }.reduce(0) { $0 + $1.total }
    }

    static let paušalLimit = 6_000_000.0
    static let vatLimit = 8_000_000.0

    struct Limits { let year: Double; let last365: Double }
    func limits(today: Date = Date()) -> Limits {
        let cal = Calendar.current
        let start = cal.date(from: cal.dateComponents([.year], from: today))!
        return Limits(year: income(from: start, to: today), last365: income(from: cal.date(byAdding: .day, value: -365, to: today)!, to: today))
    }

    /// Share of the biggest client in the last 12 months (criterion 6 of the independence test: 70%).
    func topClientShare(today: Date = Date()) -> (name: String, share: Double)? {
        let from = Calendar.current.date(byAdding: .month, value: -12, to: today)!
        var by: [String: Double] = [:]
        for d in docs where d.kind.income && !d.cancelled && d.sentAt != nil && d.tradeDate >= from {
            by[d.partyName, default: 0] += d.totalRSD
        }
        let total = by.values.reduce(0, +)
        guard total > 0, let top = by.max(by: { $0.value < $1.value }) else { return nil }
        return (top.key, top.value / total)
    }

    /// Monthly income for the last 12 months (chart).
    func monthly(today: Date = Date()) -> [(month: Date, amount: Double)] {
        let cal = Calendar.current
        let thisMonth = cal.date(from: cal.dateComponents([.year, .month], from: today))!
        return (0..<12).reversed().map { back in
            let m = cal.date(byAdding: .month, value: -back, to: thisMonth)!
            let end = cal.date(byAdding: DateComponents(month: 1, second: -1), to: m)!
            return (m, income(from: m, to: end))
        }
    }

    // MARK: Taxes

    func taxKey(_ firm: UUID, _ month: Date) -> String {
        let c = Calendar.current.dateComponents([.year, .month], from: month)
        return "\(firm.uuidString)|\(c.year!)-\(String(format: "%02d", c.month!))"
    }
    func taxPaid(_ month: Date) -> Bool { firmID.map { data.taxPaid.contains(taxKey($0, month)) } ?? false }
    func setTaxPaid(_ month: Date, _ paid: Bool) {
        guard let f = firmID else { return }
        let k = taxKey(f, month)
        data.taxPaid.removeAll { $0 == k }
        if paid { data.taxPaid.append(k) }
    }

    /// Paušal for a month is due 15 days after the month ends (Zakon o porezu na dohodak građana, član 110).
    nonisolated static func taxDue(for month: Date) -> Date {
        let cal = Calendar.current
        let next = cal.date(byAdding: .month, value: 1, to: cal.date(from: cal.dateComponents([.year, .month], from: month))!)!
        return cal.date(byAdding: .day, value: 14, to: next)!
    }

    // MARK: Files

    private func save() {
        try? FileManager.default.createDirectory(at: dir, withIntermediateDirectories: true, attributes: [.posixPermissions: 0o700])
        guard let d = try? Self.encoder.encode(data) else { return }
        try? d.write(to: file, options: .atomic)
        try? FileManager.default.setAttributes([.posixPermissions: 0o600], ofItemAtPath: file.path)
    }

    private static let encoder: JSONEncoder = { let e = JSONEncoder(); e.dateEncodingStrategy = .iso8601; return e }()
    private static let decoder: JSONDecoder = { let d = JSONDecoder(); d.dateDecodingStrategy = .iso8601; return d }()

    // MARK: Demo (screenshots and self-test)

    static func demo() -> PausalStore {
        let s = PausalStore(dir: FileManager.default.temporaryDirectory.appendingPathComponent("eisprava-demo-pausal-\(UUID().uuidString)"))
        var f = Firm()
        f.name = "Ana Jović PR Studio Primer Beograd"; f.owner = "Ana Jović"; f.address = "Bulevar primera 12"; f.postal = "11000"; f.city = "Beograd"
        f.pib = "100000024"; f.mb = "60000001"; f.activity = "7410"; f.accounts = ["160-0000000123456-54"]; f.email = "studio@primer.rs"
        f.phone = "060 000 0000"; f.place = "Beograd"
        f.taxes[0].amount = 6_160; f.taxes[1].amount = 14_784; f.taxes[2].amount = 6_345; f.taxes[3].amount = 462
        for i in f.taxes.indices { f.taxes[i].account = ["840-711122843-32", "840-721313843-74", "840-721419843-40", "840-721325843-61"][i]; f.taxes[i].reference = "7701610000002400" }
        s.data.firms = [f]; s.data.selected = f.id
        let clients: [(String, String, String, String)] = [("Primer Digital doo", "100000032", "Beograd", "RSD"), ("Kafeterija Primer", "100000040", "Novi Sad", "RSD"),
                                                           ("Example GmbH", "", "Berlin", "EUR"), ("Marko Ilić", "", "Niš", "RSD")]
        for (i, c) in clients.enumerated() {
            var p = Party(firmID: f.id); p.name = c.0; p.pib = c.1; p.mb = c.1.isEmpty ? "" : "2000000\(i)"; p.city = c.2; p.currency = c.3; p.email = "kontakt\(i)@primer.rs"
            if c.2 == "Berlin" { p.country = "Nemačka"; p.countryCode = "DE"; p.vatID = "DE000000000" }
            if i == 3 { p.person = true }
            if i == 0 { p.contracts = [PartyContract(title: "Održavanje sajta", from: Date().addingTimeInterval(-300 * 86400), until: Date().addingTimeInterval(20 * 86400), amount: 60_000)] }
            s.data.parties.append(p)
        }
        var design = Product(firmID: f.id); design.name = "Dizajn i razvoj sajta"; design.unit = "sat"; design.price = 3_000
        var print = Product(firmID: f.id); print.name = "Štampa plakata A2"; print.unit = "kom"; print.price = 900; print.kind = .goods; print.trackStock = true; print.minStock = 20
        var paper = Product(firmID: f.id); paper.name = "Papir A2"; paper.unit = "kom"; paper.price = 120; paper.kind = .goods; paper.trackStock = true
        print.components = [.init(productID: paper.id, qty: 1)]
        s.data.products = [design, print, paper]
        let cal = Calendar.current
        for back in (0..<11).reversed() {
            let day = cal.date(byAdding: .day, value: -back * 28 - 3, to: Date())!
            let p = s.data.parties[back % 3]
            var d = s.newDoc(.invoice, party: p)!
            d.issueDate = day; d.tradeDate = day; d.dueDate = cal.date(byAdding: .day, value: 15, to: day)!
            d.number = s.nextNumber(.invoice, firm: f, date: day)
            d.lines = [DocLine(productID: design.id, name: design.name, unit: "sat", qty: Double(20 + back * 3 % 17), price: p.currency == "EUR" ? 30 : 3_000)]
            if back % 4 == 1 { d.lines.append(DocLine(productID: print.id, name: print.name, unit: "kom", qty: 10, price: p.currency == "EUR" ? 8 : 900, kind: .goods)) }
            if p.currency == "EUR" { d.currency = "EUR"; d.rate = 117.2; d.language = .english }
            d.sentAt = day
            if back > 1 { d.payments = [Payment(date: cal.date(byAdding: .day, value: 10, to: day)!, amount: d.total)] }
            s.data.docs.append(d)
        }
        var rec = s.newDoc(.receipt)!; rec.lines = [DocLine(productID: paper.id, name: paper.name, unit: "kom", qty: 100, price: 110, kind: .goods)]; rec.sentAt = Date()
        rec.issueDate = cal.date(byAdding: .day, value: -200, to: Date())!
        s.data.docs.append(rec)
        var offer = s.newDoc(.offer, party: s.data.parties[1])!; offer.lines = [DocLine(name: "Vizuelni identitet", unit: "kom", qty: 1, price: 85_000)]
        s.data.docs.append(offer)
        s.data.activities = [Activity(firmID: f.id, partyID: s.data.parties[0].id, date: Date().addingTimeInterval(-86400), hours: 3.5, text: "Izmene početne strane", rate: 3_000),
                             Activity(firmID: f.id, partyID: s.data.parties[0].id, date: Date().addingTimeInterval(-3 * 86400), hours: 2, text: "Sastanak i plan", rate: 3_000)]
        s.data.deadlines = [Deadline(firmID: f.id, title: "Lokalna komunalna taksa", date: cal.date(byAdding: .day, value: 9, to: Date())!, amount: 2_400, repeatYearly: true)]
        s.data.incoming = [IncomingInvoice(id: 101, firmID: f.id, number: "F-2211/26", supplier: "Hosting Primer doo", supplierPIB: "100000059", amount: 4_800,
                                           sent: Date().addingTimeInterval(-11 * 86400))]
        return s
    }
}

// MARK: - Secrets

/// SEF API key per firm, in the login keychain (never in the data file or the backup).
enum PausalSecrets {
    private static let service = "eIsprava SEF API ključ"

    static func apiKey(_ firm: UUID) -> String? {
        let q: [String: Any] = [kSecClass as String: kSecClassGenericPassword, kSecAttrService as String: service,
                                kSecAttrAccount as String: firm.uuidString, kSecReturnData as String: true]
        var out: AnyObject?
        guard SecItemCopyMatching(q as CFDictionary, &out) == errSecSuccess, let d = out as? Data else { return nil }
        return String(data: d, encoding: .utf8)
    }

    static func setAPIKey(_ key: String?, firm: UUID) {
        let base: [String: Any] = [kSecClass as String: kSecClassGenericPassword, kSecAttrService as String: service,
                                   kSecAttrAccount as String: firm.uuidString]
        SecItemDelete(base as CFDictionary)
        guard let key, !key.isEmpty else { return }
        var add = base
        add[kSecValueData as String] = Data(key.utf8)
        SecItemAdd(add as CFDictionary, nil)
    }
}

// MARK: - Numbers and money

enum Money {
    /// "12.345,60"
    static func format(_ v: Double, decimals: Int = 2) -> String {
        let f = NumberFormatter()
        f.numberStyle = .decimal; f.groupingSeparator = "."; f.decimalSeparator = ","
        f.minimumFractionDigits = decimals; f.maximumFractionDigits = decimals
        return f.string(from: NSNumber(value: v)) ?? String(v)
    }
    static func format(_ v: Double, _ currency: String) -> String { format(v) + " " + currency }

    /// Reads "12.345,60", "6.160" (grouping, as `format` writes it), "12345.6" or "12 345".
    static func parse(_ s: String) -> Double? {
        var t = s.replacingOccurrences(of: " ", with: "").replacingOccurrences(of: "\u{00A0}", with: "")
        if t.contains(",") { t = t.replacingOccurrences(of: ".", with: "").replacingOccurrences(of: ",", with: ".") }
        else if let last = t.split(separator: ".", omittingEmptySubsequences: false).last,
                t.filter({ $0 == "." }).count > 1 || (t.contains(".") && last.count == 3) {
            t = t.replacingOccurrences(of: ".", with: "")
        }
        return Double(t)
    }
}

/// NBS middle rate, cached per currency and day. Source: kurs.resenje.org (mirror of the NBS list, no key needed).
/// ponytail: unofficial mirror; the rate stays editable on the document, switch to the NBS web service if it ever stops.
enum ExchangeRate {
    private static var cache: [String: Double] = [:]

    static func middle(_ currency: String, on day: Date) async -> Double? {
        let c = currency.uppercased()
        guard c != "RSD" else { return 1 }
        let f = DateFormatter(); f.dateFormat = "yyyy-MM-dd"
        let key = c + f.string(from: day)
        if let v = cache[key] { return v }
        guard let url = URL(string: "https://kurs.resenje.org/api/v1/currencies/\(c.lowercased())/rates/\(f.string(from: day))"),
              let (data, _) = try? await URLSession.shared.data(from: url),
              let obj = try? JSONSerialization.jsonObject(with: data) as? [String: Any],
              let v = obj["exchange_middle"] as? Double else { return nil }
        cache[key] = v
        return v
    }
}
