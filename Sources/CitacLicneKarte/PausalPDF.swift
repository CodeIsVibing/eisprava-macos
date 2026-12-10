import SwiftUI
import CoreImage.CIFilterBuiltins

// MARK: - NBS IPS QR

/// NBS IPS QR text (ips.nbs.rs, "Smernice za generator i validator", 2023):
/// K:PR|V:01|C:1|R:<18 digits>|N:<payee>|I:RSD<amount>|P:<payer>|SF:<code>|S:<purpose>|RO:<model><reference>
enum IPSQR {
    /// "160-123456-78" -> "160000000012345678" (middle part padded to 13 digits). Nil when the control digits are wrong.
    static func account(_ s: String) -> String? {
        let parts = s.split(whereSeparator: { $0 == "-" || $0 == " " }).map(String.init)
        var digits: String
        if parts.count == 3, parts[0].count == 3, parts[2].count == 2, parts[1].count <= 13, (parts.joined()).allSatisfy(\.isNumber) {
            digits = parts[0] + String(repeating: "0", count: 13 - parts[1].count) + parts[1] + parts[2]
        } else {
            digits = s.filter(\.isNumber)
        }
        guard digits.count == 18, valid(digits) else { return nil }
        return digits
    }

    /// Control digits of a Serbian account: 98 - (first 16 digits * 100 mod 97).
    static func valid(_ digits: String) -> Bool {
        guard digits.count == 18, let body = Int64(digits.prefix(16)), let ctl = Int(digits.suffix(2)) else { return false }
        return 98 - Int((body % 97) * 100 % 97) == ctl
    }

    /// "160-0000000123456-61" for showing.
    static func pretty(_ digits18: String) -> String {
        let d = Array(digits18)
        guard d.count == 18 else { return digits18 }
        return String(d[0..<3]) + "-" + String(d[3..<16]) + "-" + String(d[16..<18])
    }

    /// Model 97 reference: the first two digits are 98 - (rest * 100 mod 97), as the NBS validator checks it.
    /// ponytail: digits only; model 97 also allows letters for some payments, add them if a user ever needs it.
    static func valid97(_ reference: String) -> Bool {
        let d = reference.filter(\.isNumber)
        guard d.count >= 3, d.count <= 22, let ctl = Int(d.prefix(2)) else { return false }
        let rest = d.dropFirst(2).reduce(0) { ($0 * 10 + Int(String($1))!) % 97 }
        return 98 - rest * 100 % 97 == ctl
    }

    /// Why no QR code can be made, for the user; nil when it can.
    static func problem(account: String, model: String, reference: String) -> String? {
        if Self.account(account) == nil { return "Račun nije ispravan, QR kod nije napravljen." }
        if model == "97", !reference.filter(\.isNumber).isEmpty, !valid97(reference) {
            return "Poziv na broj nije ispravan po modelu 97, QR kod nije napravljen. Prepišite ga ponovo sa rešenja."
        }
        return nil
    }

    static func amount(_ v: Double) -> String {
        "RSD" + String(format: "%.2f", max(0, v)).replacingOccurrences(of: ".", with: ",")
    }

    /// The NBS validator refuses Cyrillic in N, P and S and a text that ends with a space (checked 10.12.2026).
    private static func clean(_ s: String, _ max: Int) -> String {
        String(Script.latin(s).replacingOccurrences(of: "|", with: " ").trimmingCharacters(in: .whitespacesAndNewlines).prefix(max))
            .trimmingCharacters(in: .whitespacesAndNewlines)
    }

    static func text(account: String, payee: String, amount: Double, payer: String = "", code: String = "221",
                     purpose: String, model: String = "00", reference: String = "") -> String? {
        guard let r = Self.account(account) else { return nil }
        var parts = ["K:PR", "V:01", "C:1", "R:" + r, "N:" + clean(payee, 70), "I:" + Self.amount(amount)]
        if !payer.isEmpty { parts.append("P:" + clean(payer, 70)) }
        parts.append("SF:" + (code.count == 3 ? code : "221"))
        if !purpose.isEmpty { parts.append("S:" + clean(purpose, 35)) }
        guard problem(account: account, model: model, reference: reference) == nil else { return nil }
        // NBS refuses dashes in a model 97 reference ("97 47-016-..." is written on slips, the QR wants digits only)
        let ref = reference.filter { $0.isNumber || (model != "97" && $0 == "-") }
        if !ref.isEmpty { parts.append("RO:" + (model.count == 2 ? model : "00") + String(ref.prefix(22))) }
        return parts.joined(separator: "|")
    }

    static func image(_ text: String, size: CGFloat = 220) -> NSImage? {
        let f = CIFilter.qrCodeGenerator()
        f.message = Data(text.utf8)
        f.correctionLevel = "M"
        guard let out = f.outputImage else { return nil }
        let scaled = out.transformed(by: CGAffineTransform(scaleX: size / out.extent.width, y: size / out.extent.height))
        guard let cg = CIContext().createCGImage(scaled, from: scaled.extent) else { return nil }
        return NSImage(cgImage: cg, size: NSSize(width: size, height: size))
    }
}

// MARK: - Document text

/// Labels on the document: Serbian (Latin or Cyrillic) or English.
struct DocLabels {
    let english: Bool
    let cyrillic: Bool
    func callAsFunction(_ sr: String, _ en: String) -> String {
        english ? en : cyrillic ? Script.cyrillic(sr) : sr
    }
}

// MARK: - PDF

enum PausalPDF {
    static let firstRows = 14
    static let nextRows = 30
    /// Room the totals, notes and payment block need on the last page, in table rows.
    static let tail = 11

    @MainActor
    static func render(_ doc: PausalDoc, store: PausalStore) -> Data? {
        guard let firm = store.data.firms.first(where: { $0.id == doc.firmID }) else { return nil }
        var chunks: [[DocLine]] = []
        var rest = doc.lines[...]
        var cap = firstRows
        while !rest.isEmpty { chunks.append(Array(rest.prefix(cap))); rest = rest.dropFirst(cap); cap = nextRows }
        if chunks.isEmpty { chunks = [[]] }
        if let last = chunks.last, last.count > (chunks.count == 1 ? firstRows : nextRows) - tail { chunks.append([]) }
        let pages = chunks.count
        let data = NSMutableData()
        var box = CGRect(origin: .zero, size: Output.pageSize)
        guard let consumer = CGDataConsumer(data: data),
              let ctx = CGContext(consumer: consumer, mediaBox: &box, [
                  kCGPDFContextTitle as String: "\(doc.kind.title) \(doc.number)",
                  kCGPDFContextCreator as String: "eIsprava",
                  kCGPDFContextAuthor as String: firm.name,
              ] as CFDictionary) else { return nil }
        var start = 0
        for (i, chunk) in chunks.enumerated() {
            let page = InvoicePage(doc: doc, firm: firm, store: store, lines: chunk, startIndex: start, page: i + 1, pages: pages)
            start += chunk.count
            let renderer = ImageRenderer(content: page.frame(width: Output.pageSize.width, height: Output.pageSize.height))
            renderer.render { _, draw in
                ctx.beginPDFPage(nil)
                draw(ctx)
                ctx.endPDFPage()
            }
        }
        ctx.closePDF()
        return data as Data
    }

    /// Writes the PDF to a temporary file with a readable name (mail attachment, signing).
    @MainActor
    static func file(_ doc: PausalDoc, store: PausalStore) -> URL? {
        guard let data = render(doc, store: store) else { return nil }
        let name = "\(doc.kind.title) \(doc.number)".replacingOccurrences(of: "/", with: "-")
        let dir = FileManager.default.temporaryDirectory.appendingPathComponent("eIsprava dokumenti", isDirectory: true)
        try? FileManager.default.createDirectory(at: dir, withIntermediateDirectories: true)
        let url = dir.appendingPathComponent(name + ".pdf")
        do { try data.write(to: url, options: .atomic); return url } catch { return nil }
    }

    static func qrText(_ doc: PausalDoc, firm: Firm, amount: Double) -> String? {
        guard doc.kind.payable, doc.currency == "RSD", amount > 0, !firm.account.isEmpty, !doc.cancelled else { return nil }
        return IPSQR.text(account: firm.account, payee: [firm.name, firm.city].filter { !$0.isEmpty }.joined(separator: "\n"),
                          amount: amount, payer: doc.party?.shownName ?? "", code: "221",
                          purpose: "\(doc.kind.title) \(doc.number)", model: "00", reference: doc.number.filter { $0.isNumber || $0 == "-" })
    }
}

/// One A4 page of a document.
struct InvoicePage: View {
    let doc: PausalDoc
    let firm: Firm
    let store: PausalStore
    let lines: [DocLine]
    let startIndex: Int
    let page: Int
    let pages: Int

    private var L: DocLabels { DocLabels(english: doc.language == .english, cyrillic: firm.cyrillic) }
    private var last: Bool { page == pages }
    private var showPrices: Bool { doc.kind != .delivery }
    private var showDiscount: Bool { doc.lines.contains { $0.discount != 0 } }
    private var supplierSide: Bool { doc.kind.supplierSide }

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            header
            if page == 1 {
                partiesBlock.padding(.top, 22)
            }
            table.padding(.top, page == 1 ? 18 : 10)
            if last { totals.padding(.top, 12); notes.padding(.top, 14) }
            Spacer(minLength: 0)
            footer
        }
        .font(.system(size: 9.5))
        .foregroundStyle(.black)
        .padding(.horizontal, 48).padding(.top, 44).padding(.bottom, 30)
        .frame(width: Output.pageSize.width, height: Output.pageSize.height, alignment: .topLeading)
        .background(.white)
        .environment(\.colorScheme, .light)
    }

    private var title: String { L(doc.kind.title, doc.kind.english) }

    private func ids(_ pib: String, _ mb: String) -> String {
        let a: String = L("PIB", "Tax ID") + " " + pib
        let b: String = mb.isEmpty ? "" : "   " + L("MB", "Reg. No.") + " " + mb
        return a + b
    }

    private var accountsLine: String {
        let label: String = L(firm.accounts.count > 1 ? "Tekući računi" : "Tekući račun", firm.accounts.count > 1 ? "Bank accounts" : "Bank account")
        return label + " " + firm.accounts.joined(separator: ", ")
    }

    private var header: some View {
        HStack(alignment: .top, spacing: 16) {
            VStack(alignment: .leading, spacing: 2) {
                if let logo = firm.logo.flatMap(NSImage.init(data:)) {
                    Image(nsImage: logo).resizable().aspectRatio(contentMode: .fit).frame(maxWidth: 130, maxHeight: 54, alignment: .leading)
                        .padding(.bottom, 6)
                }
                Text(firm.name).font(.system(size: 11, weight: .semibold)).fixedSize(horizontal: false, vertical: true)
                Text([firm.address, [firm.postal, firm.city].filter { !$0.isEmpty }.joined(separator: " ")].filter { !$0.isEmpty }.joined(separator: ", "))
                Text(ids(firm.pib, firm.mb))
                if !firm.accounts.isEmpty { Text(accountsLine) }
                let contact = [firm.email, firm.phone, firm.website].filter { !$0.isEmpty }.joined(separator: " · ")
                if !contact.isEmpty { Text(contact) }
            }
            .foregroundStyle(.black.opacity(0.85))
            Spacer(minLength: 10)
            VStack(alignment: .trailing, spacing: 3) {
                Text(title.uppercased()).font(.system(size: 17, weight: .semibold)).tracking(0.4)
                Text(L("Broj", "No.") + " " + doc.number).font(.system(size: 11, weight: .medium))
                if doc.cancelled { Text(L("STORNIRANO", "CANCELLED")).font(.system(size: 11, weight: .bold)).foregroundStyle(.red) }
                if pages > 1 { Text(L("Strana", "Page") + " \(page)/\(pages)").foregroundStyle(.black.opacity(0.55)) }
            }
        }
    }

    private var partiesBlock: some View {
        HStack(alignment: .top, spacing: 20) {
            VStack(alignment: .leading, spacing: 3) {
                Text((supplierSide ? L("Dobavljač", "Supplier") : L("Kupac", "Bill to")).uppercased())
                    .font(.system(size: 8, weight: .semibold)).foregroundStyle(.black.opacity(0.55)).tracking(0.6)
                if let p = doc.party {
                    Text(p.shownName).font(.system(size: 11, weight: .semibold)).fixedSize(horizontal: false, vertical: true)
                    if !p.addressLine.isEmpty { Text(p.addressLine).fixedSize(horizontal: false, vertical: true) }
                    if !p.pib.isEmpty { Text(ids(p.pib, p.mb)) }
                    if !p.vatID.isEmpty { Text(L("PDV broj", "VAT ID") + " " + p.vatID) }
                    if !p.jbkjs.isEmpty { Text("JBKJS " + p.jbkjs) }
                } else {
                    Text("—")
                }
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding(10)
            .background(RoundedRectangle(cornerRadius: 6).fill(Color.black.opacity(0.035)))
            Grid(alignment: .leading, horizontalSpacing: 10, verticalSpacing: 3) {
                row(L("Datum izdavanja", "Issue date"), ContractText.date(doc.issueDate))
                if doc.kind.income || doc.kind == .delivery { row(L("Datum prometa", "Date of supply"), ContractText.date(doc.tradeDate)) }
                if !doc.place.isEmpty { row(L("Mesto izdavanja", "Place of issue"), doc.place) }
                if doc.kind == .offer { row(L("Ponuda važi do", "Valid until"), ContractText.date(doc.dueDate)) }
                else if doc.kind.payable { row(L("Rok plaćanja", "Due date"), ContractText.date(doc.dueDate)) }
                if !doc.contractNumber.isEmpty { row(L("Broj ugovora", "Contract No."), doc.contractNumber) }
                if doc.kind == .credit, let r = store.doc(doc.relatedID) { row(L("Za dokument", "Corrects"), r.number) }
                if doc.currency != "RSD" { row(L("Valuta", "Currency"), doc.currency) }
            }
            .frame(width: 210, alignment: .leading)
        }
    }

    private func row(_ a: String, _ b: String) -> some View {
        GridRow {
            Text(a).foregroundStyle(.black.opacity(0.6))
            Text(b).fontWeight(.medium)
        }
    }

    private var table: some View {
        VStack(spacing: 0) {
            tableRow(no: L("R.br.", "No."), name: L("Opis", "Description"), unit: L("Jed.", "Unit"), qty: L("Kol.", "Qty"),
                     price: L("Cena", "Price"), discount: L("Rabat", "Disc."), amount: L("Iznos", "Amount"), head: true)
                .background(Color.black.opacity(0.06))
            ForEach(Array(lines.enumerated()), id: \.element.id) { i, l in
                lineRow(i, l)
                Rectangle().fill(Color.black.opacity(0.08)).frame(height: 0.5)
            }
        }
    }

    private func lineRow(_ i: Int, _ l: DocLine) -> some View {
        let qty: String = Money.format(l.qty, decimals: l.qty == l.qty.rounded() ? 0 : 2)
        let disc: String = l.discount == 0 ? "" : Money.format(l.discount, decimals: 0) + "%"
        return tableRow(no: "\(startIndex + i + 1).", name: l.name, unit: l.unit, qty: qty,
                        price: Money.format(l.price), discount: disc, amount: Money.format(l.amount), head: false)
    }

    private func tableRow(no: String, name: String, unit: String, qty: String, price: String, discount: String, amount: String, head: Bool) -> some View {
        HStack(alignment: .firstTextBaseline, spacing: 6) {
            Text(no).frame(width: 26, alignment: .leading)
            Text(name).lineLimit(3).frame(maxWidth: .infinity, alignment: .leading)
            Text(unit).frame(width: 34, alignment: .leading)
            Text(qty).frame(width: 46, alignment: .trailing)
            if showPrices {
                Text(price).frame(width: 70, alignment: .trailing)
                if showDiscount { Text(discount).frame(width: 36, alignment: .trailing) }
                Text(amount).frame(width: 78, alignment: .trailing)
            }
        }
        .font(.system(size: head ? 8.5 : 9.5, weight: head ? .semibold : .regular))
        .padding(.horizontal, 6).padding(.vertical, head ? 5 : 4.5)
    }

    @ViewBuilder private var totals: some View {
        if showPrices {
            let adv = store.advancesTotal(doc)
            let payable = store.payable(doc)
            HStack {
                Spacer()
                Grid(alignment: .trailing, horizontalSpacing: 14, verticalSpacing: 4) {
                    GridRow { Text(L("Ukupno", "Total")); Text(Money.format(doc.total, doc.currency)) }
                    ForEach(doc.advanceIDs, id: \.self) { id in
                        if let a = store.doc(id) {
                            GridRow { Text(L("Avans", "Advance") + " " + a.number); Text("−" + Money.format(a.total, doc.currency)) }
                        }
                    }
                    if adv > 0 || doc.kind.payable {
                        GridRow {
                            Text(L("Za uplatu", "Amount due")).font(.system(size: 11, weight: .semibold))
                            Text(Money.format(doc.kind.payable ? payable : doc.total, doc.currency)).font(.system(size: 13, weight: .bold))
                        }
                    }
                    if doc.currency != "RSD" && doc.rate > 0 {
                        GridRow {
                            Text(L("U dinarima", "In RSD") + " (1 \(doc.currency) = \(Money.format(doc.rate, decimals: 4)))").foregroundStyle(.black.opacity(0.6))
                            Text(Money.format(doc.totalRSD, "RSD")).foregroundStyle(.black.opacity(0.6))
                        }
                    }
                }
                .padding(10)
                .background(RoundedRectangle(cornerRadius: 6).stroke(Color.black.opacity(0.15), lineWidth: 0.7))
            }
        }
    }

    @ViewBuilder private var notes: some View {
        let payable = store.payable(doc)
        HStack(alignment: .top, spacing: 18) {
            VStack(alignment: .leading, spacing: 5) {
                if doc.kind.income || doc.kind == .proforma || doc.kind == .offer {
                    Text(L("PDV nije obračunat: obveznik nije u sistemu PDV-a (član 33 Zakona o PDV-u).",
                           "VAT not charged: the issuer is not registered for VAT (Article 33 of the Serbian VAT Law)."))
                }
                if doc.kind == .proforma { Text(L("Predračun nije faktura. Faktura se izdaje posle uplate ili prometa.", "This proforma is not an invoice.")) }
                if !doc.note.isEmpty { Text(doc.note).fixedSize(horizontal: false, vertical: true) }
                if doc.kind.payable, !firm.account.isEmpty {
                    Text(L("Uplata na račun", "Payment to account") + " " + firm.account + ", " + L("poziv na broj", "reference") + " " + doc.number)
                        .fontWeight(.medium)
                }
                if doc.kind == .delivery {
                    HStack(spacing: 40) { sign(L("Robu izdao", "Issued by")); sign(L("Robu primio", "Received by")) }.padding(.top, 18)
                }
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            if let text = PausalPDF.qrText(doc, firm: firm, amount: payable), let img = IPSQR.image(text, size: 240) {
                VStack(spacing: 3) {
                    Image(nsImage: img).interpolation(.none).resizable().frame(width: 92, height: 92)
                    Text("NBS IPS QR").font(.system(size: 7)).foregroundStyle(.black.opacity(0.55))
                }
            }
        }
    }

    private func sign(_ title: String) -> some View {
        VStack(alignment: .leading, spacing: 4) {
            Rectangle().frame(width: 150, height: 0.6)
            Text(title).font(.system(size: 8)).foregroundStyle(.black.opacity(0.6))
        }
    }

    private var footer: some View {
        HStack {
            Text(L("Dokument izdao", "Issued by") + ": " + (firm.owner.isEmpty ? firm.name : firm.owner))
            Spacer()
            if pages > 1 { Text("\(page)/\(pages)") }
        }
        .font(.system(size: 8)).foregroundStyle(.black.opacity(0.55))
    }
}
