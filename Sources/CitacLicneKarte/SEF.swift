import SwiftUI
import UserNotifications

// MARK: - SEF (eFaktura) client

/// Sistem elektronskih faktura, public API ("Specifikacija aplikativnog interfejsa", 31.07.2026).
/// Every call carries the firm's API key in the "ApiKey" header. Production and demo have separate keys.
struct SEFClient {
    let key: String
    let demo: Bool

    var base: URL { URL(string: demo ? "https://demoefaktura.mfin.gov.rs" : "https://efaktura.mfin.gov.rs")! }

    struct Failure: LocalizedError {
        let message: String
        var errorDescription: String? { message }
    }

    private func call(_ method: String, _ path: String, query: [String: String] = [:], body: Data? = nil,
                      type: String = "application/json") async throws -> Data {
        var c = URLComponents(url: base.appendingPathComponent(path), resolvingAgainstBaseURL: false)!
        if !query.isEmpty { c.queryItems = query.sorted { $0.key < $1.key }.map { URLQueryItem(name: $0.key, value: $0.value) } }
        var r = URLRequest(url: c.url!, timeoutInterval: 40)
        r.httpMethod = method
        r.setValue(key, forHTTPHeaderField: "ApiKey")
        r.setValue("application/json, text/plain, */*", forHTTPHeaderField: "Accept")
        if let body { r.httpBody = body; r.setValue(type, forHTTPHeaderField: "Content-Type") }
        let (data, resp): (Data, URLResponse)
        do { (data, resp) = try await URLSession.shared.data(for: r) }
        catch { throw Failure(message: "eFaktura nije dostupna. Proverite internet vezu; ako veza radi, sistem je možda preopterećen.") }
        let code = (resp as? HTTPURLResponse)?.statusCode ?? 0
        guard (200..<300).contains(code) else {
            let text = String(data: data, encoding: .utf8)?.trimmingCharacters(in: .whitespacesAndNewlines) ?? ""
            if code == 401 || code == 403 { throw Failure(message: "eFaktura nije prihvatila API ključ. Proverite ključ u SEF-u (Podešavanja › API upravljanje) i da li je za \(demo ? "demo" : "pravo") okruženje.") }
            throw Failure(message: "eFaktura je odbila zahtev (\(code)). " + String(text.prefix(400)))
        }
        return data
    }

    private func json(_ d: Data) -> Any? { try? JSONSerialization.jsonObject(with: d) }

    /// Checks the key with a light call.
    func test() async throws { _ = try await call("GET", "api/publicApi/get-unit-measures") }

    /// Sends a UBL document; returns the SEF sales invoice id.
    func send(ubl: String, requestID: String) async throws -> Int {
        let d = try await call("POST", "api/publicApi/sales-invoice/ubl", query: ["requestId": requestID, "sendToCir": "No"],
                               body: Data(ubl.utf8), type: "application/xml")
        guard let o = json(d) as? [String: Any], let id = (o["SalesInvoiceId"] ?? o["salesInvoiceId"]) as? Int else {
            throw Failure(message: "eFaktura je primila dokument, ali nije vratila broj. " + String((String(data: d, encoding: .utf8) ?? "").prefix(300)))
        }
        return id
    }

    func salesStatus(_ id: Int) async throws -> (status: String, comment: String) {
        let d = try await call("GET", "api/publicApi/sales-invoice", query: ["invoiceId": String(id)])
        let o = json(d) as? [String: Any] ?? [:]
        let comment = [o["Comment"], o["CancelComment"], o["StornoComment"]].compactMap { $0 as? String }.filter { !$0.isEmpty }.joined(separator: " ")
        return ((o["Status"] as? String) ?? "Unknown", comment)
    }

    func cancel(_ id: Int, comment: String) async throws {
        _ = try await call("POST", "api/publicApi/sales-invoice/cancel",
                           body: try JSONSerialization.data(withJSONObject: ["invoiceId": id, "cancelComments": comment]))
    }

    func storno(_ id: Int, number: String, comment: String) async throws {
        _ = try await call("POST", "api/publicApi/sales-invoice/storno",
                           body: try JSONSerialization.data(withJSONObject: ["invoiceId": id, "stornoNumber": number, "stornoComment": comment]))
    }

    /// Incoming documents in a date range (all statuses).
    func incoming(from: Date, to: Date, firm: UUID) async throws -> [IncomingInvoice] {
        let f = DateFormatter(); f.dateFormat = "yyyy-MM-dd"
        let d = try await call("GET", "api/publicApi/purchase-invoice/overview", query: ["dateFrom": f.string(from: from), "dateTo": f.string(from: to)])
        guard let list = json(d) as? [[String: Any]] else { return [] }
        return list.compactMap { o in
            guard let id = o["InvoiceId"] as? Int else { return nil }
            var i = IncomingInvoice(id: id, firmID: firm)
            i.number = o["DocumentNumber"] as? String ?? ""
            i.type = o["DocumentType"] as? String ?? "Invoice"
            i.supplier = o["SupplierName"] as? String ?? ""
            i.supplierPIB = o["SupplierVatRegistrationNumber"] as? String ?? ""
            i.amount = (o["Amount"] as? NSNumber)?.doubleValue ?? 0
            i.currency = o["Currency"] as? String ?? "RSD"
            i.status = o["Status"] as? String ?? "New"
            i.sent = Self.date(o["SentDate"]) ?? Date()
            i.delivery = Self.date(o["DeliveryDate"])
            i.due = Self.date(o["DueDate"])
            return i
        }
    }

    func decide(_ id: Int, accept: Bool, comment: String) async throws {
        var body: [String: Any] = ["invoiceId": id, "accepted": accept]
        if !comment.isEmpty { body["comment"] = comment }
        let d = try await call("POST", "api/publicApi/purchase-invoice/acceptRejectPurchaseInvoice", body: try JSONSerialization.data(withJSONObject: body))
        if let o = json(d) as? [String: Any], o["Success"] as? Bool == false {
            throw Failure(message: (o["Message"] as? String) ?? "eFaktura nije prihvatila odluku.")
        }
    }

    /// Incoming document as PDF (to look at before accepting).
    func incomingPDF(_ id: Int) async throws -> Data {
        try await call("GET", "api/publicApi/purchase-invoice/pdf", query: ["invoiceId": String(id)])
    }

    /// Is the buyer registered on SEF (then the invoice must go through SEF)?
    func registered(pib: String, mb: String, jbkjs: String) async throws -> Bool {
        let d = try await call("POST", "api/publicApi/Company/CheckIfCompanyRegisteredOnEfaktura",
                               body: try JSONSerialization.data(withJSONObject: ["registrationNumber": mb, "jbkjs": jbkjs, "vatNumber": pib]))
        return (json(d) as? [String: Any])?["EFakturaRegisteredCompany"] as? Bool ?? false
    }

    /// Exemption reason for a seller outside the VAT system (Article 33): key and category, read from SEF.
    func smallBusinessExemption() async throws -> (key: String, category: String) {
        if let k = UserDefaults.standard.string(forKey: "sefExemptKey"), let c = UserDefaults.standard.string(forKey: "sefExemptCategory") { return (k, c) }
        let d = try await call("GET", "api/publicApi/sales-invoice/getValueAddedTaxExemptionReasonList")
        let list = json(d) as? [[String: Any]] ?? []
        guard let r = list.first(where: { ($0["Article"] as? Int) == 33 && (($0["Law"] as? String) ?? "").localizedCaseInsensitiveContains("dodatu") }),
              let key = r["Key"] as? String, let cat = r["Category"] as? String else {
            throw Failure(message: "eFaktura nije vratila razlog oslobođenja za obveznike van sistema PDV-a (član 33).")
        }
        UserDefaults.standard.set(key, forKey: "sefExemptKey"); UserDefaults.standard.set(cat, forKey: "sefExemptCategory")
        return (key, cat)
    }

    static func date(_ v: Any?) -> Date? {
        guard let s = v as? String else { return nil }
        let f = ISO8601DateFormatter()
        f.formatOptions = [.withInternetDateTime, .withFractionalSeconds]
        if let d = f.date(from: s) { return d }
        f.formatOptions = [.withInternetDateTime]
        if let d = f.date(from: s) { return d }
        let g = DateFormatter(); g.dateFormat = "yyyy-MM-dd"
        return g.date(from: String(s.prefix(10)))
    }

    static func statusTitle(_ s: String) -> String {
        switch s {
        case "Sending": "Šalje se"
        case "Sent": "Poslata"
        case "Seen": "Pregledana"
        case "New": "Nova"
        case "ReNotified": "Ponovo poslata"
        case "Approved": "Prihvaćena"
        case "Rejected": "Odbijena"
        case "Cancelled": "Otkazana"
        case "Storno": "Stornirana"
        case "Mistake": "Greška"
        case "Draft": "Nacrt"
        case "Paid": "Plaćena"
        case "OverDue": "Kasni"
        case "Deleted": "Obrisana"
        default: s
        }
    }
}

// MARK: - UBL

/// UBL 2.1 document for SEF, for a seller outside the VAT system.
/// ponytail: invoice, advance invoice and credit note; VAT invoices (S10/S20) are not built here (paušalci are never in VAT).
enum UBL {
    static func esc(_ s: String) -> String {
        s.replacingOccurrences(of: "&", with: "&amp;").replacingOccurrences(of: "<", with: "&lt;")
            .replacingOccurrences(of: ">", with: "&gt;").replacingOccurrences(of: "\"", with: "&quot;")
    }
    static func day(_ d: Date) -> String { let f = DateFormatter(); f.dateFormat = "yyyy-MM-dd"; return f.string(from: d) }
    static func n(_ v: Double) -> String { String(format: "%.2f", v) }
    static func q(_ v: Double) -> String { v == v.rounded() ? String(Int(v)) : String(format: "%.4f", v) }

    static func unitCode(_ unit: String) -> String {
        switch unit.lowercased().trimmingCharacters(in: .punctuationCharacters) {
        case "sat", "h", "čas": "HUR"
        case "dan": "DAY"
        case "mesec", "mes": "MON"
        case "kg": "KGM"
        case "g": "GRM"
        case "m": "MTR"
        case "m2": "MTK"
        case "m3": "MTQ"
        case "l", "lit": "LTR"
        case "km": "KMT"
        default: "H87"     // komad
        }
    }

    static func party(_ name: String, pib: String, mb: String, jbkjs: String = "", address: String, city: String, postal: String,
                      country: String, email: String) -> String {
        """
        <cac:Party>
              <cbc:EndpointID schemeID="9948">\(esc(pib))</cbc:EndpointID>
        \(jbkjs.isEmpty ? "" : "      <cac:PartyIdentification><cbc:ID>JBKJS:\(esc(jbkjs))</cbc:ID></cac:PartyIdentification>\n")      <cac:PartyName><cbc:Name>\(esc(name))</cbc:Name></cac:PartyName>
              <cac:PostalAddress>
        \([("StreetName", address), ("CityName", city), ("PostalZone", postal)].filter { !$0.1.isEmpty }.map { "        <cbc:\($0.0)>\(esc($0.1))</cbc:\($0.0)>\n" }.joined())        <cac:Country><cbc:IdentificationCode>\(esc(country))</cbc:IdentificationCode></cac:Country>
              </cac:PostalAddress>
              <cac:PartyTaxScheme><cbc:CompanyID>RS\(esc(pib))</cbc:CompanyID><cac:TaxScheme><cbc:ID>VAT</cbc:ID></cac:TaxScheme></cac:PartyTaxScheme>
              <cac:PartyLegalEntity><cbc:RegistrationName>\(esc(name))</cbc:RegistrationName><cbc:CompanyID>\(esc(mb))</cbc:CompanyID></cac:PartyLegalEntity>
        \(email.isEmpty ? "" : "      <cac:Contact><cbc:ElectronicMail>\(esc(email))</cbc:ElectronicMail></cac:Contact>\n")    </cac:Party>
        """
    }

    @MainActor
    static func build(_ d: PausalDoc, firm: Firm, store: PausalStore, exemption: (key: String, category: String)) -> String {
        let credit = d.kind == .credit
        let root = credit ? "CreditNote" : "Invoice"
        let cur = d.currency
        let lines = d.lines
        let sum = lines.reduce(0) { $0 + $1.amount }
        let prepaid = credit ? 0 : store.advancesTotal(d)
        let category = """
        <cbc:ID>\(exemption.category)</cbc:ID><cbc:Percent>0</cbc:Percent>
        """
        let typeCode = credit ? "<cbc:CreditNoteTypeCode>381</cbc:CreditNoteTypeCode>" : "<cbc:InvoiceTypeCode>\(d.kind == .advance ? 386 : 380)</cbc:InvoiceTypeCode>"
        var refs = ""
        if credit, let orig = store.doc(d.relatedID) {
            refs += "  <cac:BillingReference><cac:InvoiceDocumentReference><cbc:ID>\(esc(orig.number))</cbc:ID><cbc:IssueDate>\(day(orig.issueDate))</cbc:IssueDate></cac:InvoiceDocumentReference></cac:BillingReference>\n"
        }
        for id in d.advanceIDs { if let a = store.doc(id) {
            refs += "  <cac:BillingReference><cac:InvoiceDocumentReference><cbc:ID>\(esc(a.number))</cbc:ID><cbc:IssueDate>\(day(a.issueDate))</cbc:IssueDate></cac:InvoiceDocumentReference></cac:BillingReference>\n"
        } }
        let p = d.party ?? Party(firmID: firm.id)
        let account = IPSQR.account(firm.account) ?? firm.account.filter(\.isNumber)
        let lineTag = credit ? "CreditNoteLine" : "InvoiceLine"
        let qtyTag = credit ? "CreditedQuantity" : "InvoicedQuantity"
        let body = lines.enumerated().map { i, l in
            """
              <cac:\(lineTag)>
                <cbc:ID>\(i + 1)</cbc:ID>
                <cbc:\(qtyTag) unitCode="\(unitCode(l.unit))">\(q(l.qty))</cbc:\(qtyTag)>
                <cbc:LineExtensionAmount currencyID="\(cur)">\(n(l.amount))</cbc:LineExtensionAmount>
            \(l.discount == 0 ? "" : "    <cac:AllowanceCharge><cbc:ChargeIndicator>false</cbc:ChargeIndicator><cbc:AllowanceChargeReasonCode>95</cbc:AllowanceChargeReasonCode><cbc:MultiplierFactorNumeric>\(n(l.discount))</cbc:MultiplierFactorNumeric><cbc:Amount currencyID=\"\(cur)\">\(n(l.qty * l.price - l.amount))</cbc:Amount><cbc:BaseAmount currencyID=\"\(cur)\">\(n(l.qty * l.price))</cbc:BaseAmount></cac:AllowanceCharge>\n")        <cac:Item>
                  <cbc:Name>\(esc(l.name))</cbc:Name>
                  <cac:ClassifiedTaxCategory>\(category)<cac:TaxScheme><cbc:ID>VAT</cbc:ID></cac:TaxScheme></cac:ClassifiedTaxCategory>
                </cac:Item>
                <cac:Price><cbc:PriceAmount currencyID="\(cur)">\(n(l.price))</cbc:PriceAmount></cac:Price>
              </cac:\(lineTag)>
            """
        }.joined(separator: "\n")
        return """
        <?xml version="1.0" encoding="UTF-8"?>
        <\(root) xmlns="urn:oasis:names:specification:ubl:schema:xsd:\(root)-2" xmlns:cac="urn:oasis:names:specification:ubl:schema:xsd:CommonAggregateComponents-2" xmlns:cbc="urn:oasis:names:specification:ubl:schema:xsd:CommonBasicComponents-2" xmlns:cec="urn:oasis:names:specification:ubl:schema:xsd:CommonExtensionComponents-2" xmlns:sbt="http://mfin.gov.rs/srbdt/srbdtext">
          <cbc:CustomizationID>urn:cen.eu:en16931:2017#compliant#urn:mfin.gov.rs:srbdt:2022</cbc:CustomizationID>
          <cbc:ID>\(esc(d.number))</cbc:ID>
          <cbc:IssueDate>\(day(d.issueDate))</cbc:IssueDate>
        \(credit ? "" : "  <cbc:DueDate>\(day(d.dueDate))</cbc:DueDate>\n")  \(typeCode)
        \(d.note.isEmpty ? "" : "  <cbc:Note>\(esc(d.note))</cbc:Note>\n")  <cbc:DocumentCurrencyCode>\(cur)</cbc:DocumentCurrencyCode>
        \(refs)\(d.contractNumber.isEmpty ? "" : "  <cac:ContractDocumentReference><cbc:ID>\(esc(d.contractNumber))</cbc:ID></cac:ContractDocumentReference>\n")  <cac:AccountingSupplierParty>
            \(party(firm.name, pib: firm.pib, mb: firm.mb, address: firm.address, city: firm.city, postal: firm.postal, country: "RS", email: firm.email))
          </cac:AccountingSupplierParty>
          <cac:AccountingCustomerParty>
            \(party(p.name, pib: p.pib, mb: p.mb, jbkjs: p.jbkjs, address: p.address, city: p.city, postal: p.postal, country: p.countryCode, email: p.email))
          </cac:AccountingCustomerParty>
          <cac:Delivery><cbc:ActualDeliveryDate>\(day(d.tradeDate))</cbc:ActualDeliveryDate></cac:Delivery>
          <cac:PaymentMeans>
            <cbc:PaymentMeansCode>30</cbc:PaymentMeansCode>
        \(credit ? "    <cbc:PaymentDueDate>\(day(max(d.dueDate, d.issueDate)))</cbc:PaymentDueDate>\n" : "")            <cbc:PaymentID>\(esc(d.number))</cbc:PaymentID>
            <cac:PayeeFinancialAccount><cbc:ID>\(account)</cbc:ID></cac:PayeeFinancialAccount>
          </cac:PaymentMeans>
          <cac:TaxTotal>
            <cbc:TaxAmount currencyID="\(cur)">0.00</cbc:TaxAmount>
            <cac:TaxSubtotal>
              <cbc:TaxableAmount currencyID="\(cur)">\(n(sum))</cbc:TaxableAmount>
              <cbc:TaxAmount currencyID="\(cur)">0.00</cbc:TaxAmount>
              <cac:TaxCategory>\(category)<cbc:TaxExemptionReasonCode>\(esc(exemption.key))</cbc:TaxExemptionReasonCode><cac:TaxScheme><cbc:ID>VAT</cbc:ID></cac:TaxScheme></cac:TaxCategory>
            </cac:TaxSubtotal>
          </cac:TaxTotal>
          <cac:LegalMonetaryTotal>
            <cbc:LineExtensionAmount currencyID="\(cur)">\(n(sum))</cbc:LineExtensionAmount>
            <cbc:TaxExclusiveAmount currencyID="\(cur)">\(n(sum))</cbc:TaxExclusiveAmount>
            <cbc:TaxInclusiveAmount currencyID="\(cur)">\(n(sum))</cbc:TaxInclusiveAmount>
            <cbc:AllowanceTotalAmount currencyID="\(cur)">0.00</cbc:AllowanceTotalAmount>
            <cbc:PrepaidAmount currencyID="\(cur)">\(n(prepaid))</cbc:PrepaidAmount>
            <cbc:PayableAmount currencyID="\(cur)">\(n(sum - prepaid))</cbc:PayableAmount>
          </cac:LegalMonetaryTotal>
        \(body)
        </\(root)>
        """
    }

    /// Problems SEF would reject the document for, found before sending (the most common rejections).
    @MainActor
    static func problems(_ d: PausalDoc, firm: Firm, store: PausalStore) -> [String] {
        var out: [String] = []
        if !Company.validPIB(firm.pib) { out.append("PIB vaše firme nije ispravan (Firma).") }
        if firm.mb.filter(\.isNumber).count != 8 { out.append("Matični broj vaše firme mora imati 8 cifara (Firma).") }
        if IPSQR.account(firm.account) == nil { out.append("Tekući račun firme nije ispravan (Firma).") }
        guard let p = d.party else { return out + ["Dokument nema kupca."] }
        if p.foreign || p.person { out.append("Kupac je strano ili fizičko lice; takvi kupci ne primaju fakture preko eFakture (pošaljite PDF).") }
        if !Company.validPIB(p.pib) { out.append("PIB kupca nije ispravan.") }
        if p.mb.filter(\.isNumber).count != 8 && p.jbkjs.isEmpty { out.append("Matični broj kupca mora imati 8 cifara.") }
        if d.lines.isEmpty || d.lines.contains(where: { $0.name.trimmingCharacters(in: .whitespaces).isEmpty || $0.qty == 0 }) {
            out.append("Svaka stavka mora imati opis i količinu.")
        }
        if Calendar.current.startOfDay(for: d.tradeDate) > Calendar.current.startOfDay(for: d.issueDate) && d.kind != .advance {
            out.append("Datum prometa je posle datuma izdavanja; eFaktura to odbija.")
        }
        if d.kind == .advance && Calendar.current.startOfDay(for: d.tradeDate) > Calendar.current.startOfDay(for: d.issueDate) {
            out.append("Datum plaćanja avansa ne može biti posle datuma izdavanja.")
        }
        if d.dueDate < d.issueDate && d.kind != .credit { out.append("Rok plaćanja je pre datuma izdavanja.") }
        if !p.jbkjs.isEmpty && d.contractNumber.isEmpty { out.append("Za javni sektor upišite broj ugovora ili javne nabavke.") }
        if store.data.docs.contains(where: { $0.id != d.id && $0.firmID == d.firmID && $0.number == d.number && $0.kind == d.kind && $0.sef != nil }) {
            out.append("Dokument sa ovim brojem je već poslat u eFakturu.")
        }
        if d.kind == .credit && store.doc(d.relatedID)?.sef == nil { out.append("Knjižno odobrenje mora da se odnosi na fakturu poslatu preko eFakture.") }
        if d.currency != "RSD" && d.rate <= 0 { out.append("Upišite kurs za stranu valutu.") }
        return out
    }
}

// MARK: - Background checks and reminders

/// While the app runs: every 30 minutes reads incoming e-invoices and the status of sent ones,
/// makes drafts of recurring invoices, and keeps the reminders (taxes, contracts, unpaid invoices) scheduled.
@MainActor
final class PausalWatcher: ObservableObject {
    static let shared = PausalWatcher()
    @Published var lastCheck: Date?
    @Published var lastError: String?
    @Published var busy = false
    private var timer: Timer?

    func start() {
        guard timer == nil, !CommandLine.arguments.contains("--demo") else { return }
        Task { await tick() }
        timer = Timer.scheduledTimer(withTimeInterval: 30 * 60, repeats: true) { _ in Task { @MainActor in await PausalWatcher.shared.tick() } }
    }

    func tick() async {
        let store = PausalStore.shared
        guard !store.data.firms.isEmpty, License.shared.allows(.invoices) else { return }
        let made = store.runRecurring()
        if !made.isEmpty { notify("recurring-\(Date().timeIntervalSince1970)", "Ponavljajuće fakture", "Napravljeno nacrta: \(made.count). Pregledajte ih i pošaljite kupcima.") }
        checkLimits(store)
        if License.shared.allows(.sef) { await checkSEF(store) }
        await PausalReminders.schedule(store)
    }

    func checkSEF(_ store: PausalStore) async {
        busy = true; defer { busy = false }
        lastError = nil
        for firm in store.data.firms {
            guard let key = PausalSecrets.apiKey(firm.id) else { continue }
            let client = SEFClient(key: key, demo: firm.sefDemo)
            do {
                let list = try await client.incoming(from: Date().addingTimeInterval(-45 * 86400), to: Date(), firm: firm.id)
                for var i in list {
                    if let old = store.data.incoming.firstIndex(where: { $0.id == i.id && $0.firmID == firm.id }) {
                        i.notified = store.data.incoming[old].notified
                        store.data.incoming[old] = i
                    } else {
                        store.data.incoming.append(i)
                        if i.open { notify("sef-in-\(i.id)", "Nova ulazna eFaktura", "\(i.supplier): \(i.number), \(Money.format(i.amount, i.currency)). Prihvatite ili odbijte do \(ContractText.date(i.deadline)).") }
                    }
                }
                // Three days before the 15-day deadline, once
                for idx in store.data.incoming.indices where store.data.incoming[idx].firmID == firm.id {
                    let i = store.data.incoming[idx]
                    let left = RegistrationReminders.daysLeft(i.deadline)
                    if i.open && left <= 3 && !i.notified {
                        notify("sef-due-\(i.id)", "Ulazna eFaktura čeka odluku", "\(i.supplier), \(i.number): još \(max(0, left)) dana da je prihvatite ili odbijete. Posle roka se smatra odbijenom.")
                        store.data.incoming[idx].notified = true
                    }
                }
                for d in store.data.docs where d.firmID == firm.id {
                    guard let s = d.sef, let sid = s.salesInvoiceID, ["Sending", "Sent", "Seen", "New", "ReNotified"].contains(s.status) else { continue }
                    let (status, comment) = try await client.salesStatus(sid)
                    guard status != s.status, var cur = store.doc(d.id) else { continue }
                    cur.sef?.status = status; cur.sef?.checked = Date(); cur.sef?.comment = comment
                    store.upsert(cur)
                    if status == "Rejected" { notify("sef-rej-\(sid)", "Kupac je odbio eFakturu", "\(d.number), \(d.partyName). \(comment)") }
                    if status == "Approved" { notify("sef-ok-\(sid)", "Kupac je prihvatio eFakturu", "\(d.number), \(d.partyName).") }
                }
            } catch {
                lastError = "\(firm.shownName): \(error.localizedDescription)"
            }
        }
        lastCheck = Date()
    }

    func notify(_ id: String, _ title: String, _ body: String) {
        guard Bundle.main.bundleIdentifier != nil else { return }
        let c = UNMutableNotificationContent()
        c.title = t(title); c.body = t(body); c.sound = .default
        UNUserNotificationCenter.current().add(UNNotificationRequest(identifier: id, content: c, trigger: nil))
    }
}

/// Scheduled local notifications: monthly paušal (7 days and on the day), own deadlines (7 days before),
/// contracts (30 and 7 days before the end), unpaid invoices (the day after the due date).
enum PausalReminders {
    @MainActor
    static func schedule(_ store: PausalStore) async {
        guard Bundle.main.bundleIdentifier != nil else { return }
        let center = UNUserNotificationCenter.current()
        let pending = await center.pendingNotificationRequests().map(\.identifier).filter { $0.hasPrefix("pausal-") }
        center.removePendingNotificationRequests(withIdentifiers: pending)
        guard (try? await center.requestAuthorization(options: [.alert, .sound])) == true else { return }
        let cal = Calendar.current
        var items: [(String, Date, String, String)] = []
        for firm in store.data.firms {
            let total = firm.taxes.reduce(0) { $0 + $1.amount }
            if total > 0 {
                for back in 0...1 {
                    let month = cal.date(byAdding: .month, value: -back, to: Date())!
                    let due = PausalStore.taxDue(for: month)
                    let key = store.taxKey(firm.id, month)
                    guard !store.data.taxPaid.contains(key) else { continue }
                    let name = month.formatted(.dateTime.month(.wide).locale(Locale(identifier: "sr_Latn_RS")))
                    items.append(("pausal-tax-\(key)-7", cal.date(byAdding: .day, value: -7, to: due)!, "Porez i doprinosi za \(name)", "\(firm.shownName): \(Money.format(total, "RSD")) do \(ContractText.date(due)). Uplatnice sa QR kodom su u delu Porezi."))
                    items.append(("pausal-tax-\(key)-0", due, "Danas je rok za porez i doprinose", "\(firm.shownName): \(Money.format(total, "RSD")) za \(name)."))
                }
            }
        }
        for d in store.data.deadlines {
            var date = d.date
            let year = String(cal.component(.year, from: date))
            guard !d.paid.contains(year) else { continue }
            if d.repeatYearly { while date < Date() { date = cal.date(byAdding: .year, value: 1, to: date)! } }
            items.append(("pausal-dl-\(d.id)-7", cal.date(byAdding: .day, value: -7, to: date)!, d.title, "Rok je \(ContractText.date(date))\(d.amount > 0 ? ", iznos \(Money.format(d.amount, "RSD"))" : "")."))
        }
        for p in store.data.parties {
            for c in p.contracts {
                for days in [30, 7] {
                    items.append(("pausal-ct-\(c.id)-\(days)", cal.date(byAdding: .day, value: -days, to: c.until)!, "Ugovor ističe za \(days) dana", "\(p.shownName): \(c.title.isEmpty ? "ugovor" : c.title) važi do \(ContractText.date(c.until))."))
                }
            }
        }
        for d in store.unpaid() where d.sentAt != nil {
            items.append(("pausal-due-\(d.id)", cal.date(byAdding: .day, value: 1, to: d.dueDate)!, "Faktura nije plaćena", "\(d.number), \(d.partyName): rok je bio \(ContractText.date(d.dueDate)). Opomenu možete poslati iz dela Fakture."))
        }
        for (id, date, title, body) in items where date > Date() {
            var when = cal.dateComponents([.year, .month, .day], from: date); when.hour = 9
            let c = UNMutableNotificationContent()
            c.title = t(title); c.body = t(body); c.sound = .default
            try? await center.add(UNNotificationRequest(identifier: id, content: c, trigger: UNCalendarNotificationTrigger(dateMatching: when, repeats: false)))
        }
    }
}
