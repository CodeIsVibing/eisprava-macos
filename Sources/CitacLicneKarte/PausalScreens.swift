import SwiftUI
import UniformTypeIdentifiers

// MARK: - Small shared helpers

private func card<C: View>(_ title: String, @ViewBuilder _ c: () -> C) -> some View {
    VStack(alignment: .leading, spacing: 8) {
        Text(t(title)).font(.headline)
        Panel { VStack(alignment: .leading, spacing: 10) { c() }.padding(14).frame(maxWidth: .infinity, alignment: .leading) }
    }
}

private func field(_ title: String, _ text: Binding<String>, width: CGFloat? = nil) -> some View {
    TextField(t(title), text: text).textFieldStyle(.roundedBorder).frame(maxWidth: width ?? .infinity)
}

private struct Empty: View {
    let text: String
    var body: some View { Text(t(text)).foregroundStyle(.secondary).padding(.top, 24).frame(maxWidth: .infinity) }
}

private struct BackButton: View {
    let title: String
    let action: () -> Void
    var body: some View {
        Button(action: action) { Label(t(title), systemImage: "chevron.left") }.buttonStyle(.plain).foregroundStyle(Color.brand)
    }
}

extension PausalPDF {
    /// One A4 page from a SwiftUI view (payment slips, payment order).
    @MainActor
    static func page<V: View>(_ view: V, title: String) -> Data? {
        let data = NSMutableData()
        var box = CGRect(origin: .zero, size: Output.pageSize)
        guard let consumer = CGDataConsumer(data: data),
              let ctx = CGContext(consumer: consumer, mediaBox: &box, [kCGPDFContextTitle as String: title, kCGPDFContextCreator as String: "eIsprava"] as CFDictionary)
        else { return nil }
        let r = ImageRenderer(content: view.font(.pdf(size: 11)).frame(width: Output.pageSize.width, height: Output.pageSize.height, alignment: .top).background(Color.white).environment(\.colorScheme, .light))
        r.render { _, draw in ctx.beginPDFPage(nil); draw(ctx); ctx.endPDFPage() }
        ctx.closePDF()
        return data as Data
    }
}

private func chooseFolder(_ prompt: String) -> URL? {
    let p = NSOpenPanel()
    p.canChooseDirectories = true; p.canChooseFiles = false; p.canCreateDirectories = true
    p.prompt = t(prompt)
    return p.runModal() == .OK ? p.url : nil
}

// MARK: - Parties

struct PartiesView: View {
    @ObservedObject private var store = PausalStore.shared
    @EnvironmentObject var monitor: CardMonitor
    @State private var editing: UUID?
    @State private var query = ""

    /// A buyer from the ID card in the reader: name and address only (no JMBG on an invoice).
    static func person(from d: CardDocument, firm: UUID) -> Party {
        var p = Party(firmID: firm)
        p.name = d.fullName
        p.address = d.value("Prebivalište", "Prebivalište i adresa stana")
        p.person = true
        return p
    }

    var body: some View {
        if let id = editing, store.party(id) != nil {
            PartyEditor(id: id) { editing = nil }
        } else {
            PausalScreen(title: "Kupci", subtitle: "Kupci i dobavljači. Podaci se kopiraju na dokument u trenutku izdavanja.") {
                HStack(spacing: 8) {
                    if let c = monitor.current, c.kind != .medical, c.kind != .vehicle, let f = store.firmID {
                        Button(t("Sa lične karte")) { let p = Self.person(from: c, firm: f); store.upsert(p); editing = p.id }
                            .buttonStyle(SoftButtonStyle())
                    }
                    Button { if let f = store.firmID { let p = Party(firmID: f); store.upsert(p); editing = p.id } } label: { Label(t("Novi kupac"), systemImage: "plus") }
                        .buttonStyle(SoftButtonStyle(prominent: true))
                }
            } content: {
                TextField(t("Pretraga po nazivu, PIB-u ili mestu"), text: $query).textFieldStyle(.roundedBorder).frame(maxWidth: 320)
                let list = store.parties.filter { query.isEmpty || $0.matches(query) }
                if list.isEmpty { Empty(text: store.parties.isEmpty ? "Još nema kupaca." : "Nema rezultata.") }
                else {
                    Panel {
                        LazyVStack(spacing: 0) {
                            ForEach(list) { p in
                                Button { editing = p.id } label: { row(p) }.buttonStyle(.plain)
                                if p.id != list.last?.id { Divider().padding(.leading, 46) }
                            }
                        }
                    }
                }
            }
        }
    }

    private func row(_ p: Party) -> some View {
        let docs = store.docs.filter { $0.party?.id == p.id && $0.kind.income && !$0.cancelled }
        return HStack(spacing: 12) {
            Image(systemName: p.supplier ? "shippingbox" : p.person ? "person" : "building.2").foregroundStyle(Color.brand).frame(width: 22)
            VStack(alignment: .leading, spacing: 2) {
                Text(t(p.shownName)).fontWeight(.medium)
                Text(t([p.pib.isEmpty ? "" : "PIB \(p.pib)", p.addressLine].filter { !$0.isEmpty }.joined(separator: " · "))).font(.caption).foregroundStyle(.secondary).lineLimit(1)
            }
            Spacer()
            if !docs.isEmpty { Text(Money.format(docs.reduce(0) { $0 + $1.totalRSD }, decimals: 0) + " din").monospacedDigit().foregroundStyle(.secondary) }
        }
        .padding(.horizontal, 12).padding(.vertical, 9).contentShape(Rectangle())
    }
}

struct PartyEditor: View {
    let id: UUID
    let close: () -> Void
    @ObservedObject private var store = PausalStore.shared
    @EnvironmentObject var monitor: CardMonitor
    @State private var check: String?
    @State private var confirmDelete = false

    private var p: Party { store.party(id)! }
    private func bind<V>(_ kp: WritableKeyPath<Party, V>) -> Binding<V> {
        Binding(get: { p[keyPath: kp] }, set: { v in var x = p; x[keyPath: kp] = v; store.upsert(x) })
    }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 18) {
                BackButton(title: "Svi kupci", action: close)
                HStack {
                    Text(t(p.shownName)).font(.system(size: 26, weight: .semibold)).tracking(-0.3)
                    Spacer()
                    Button(t("Nova faktura")) {
                        guard let d = store.newDoc(.invoice, party: p) else { return }
                        store.upsert(d); DocumentsView.open = d.id; monitor.route = .pausal(.documents)
                    }
                    .buttonStyle(SoftButtonStyle(prominent: true)).disabled(p.supplier)
                }
                card("Podaci") {
                    Grid(alignment: .leading, horizontalSpacing: 12, verticalSpacing: 10) {
                        FormRow(label: "Naziv") { field("Naziv firme ili ime i prezime", bind(\.name)) }
                        FormRow(label: "Vrsta") {
                            HStack {
                                Toggle(t("Fizičko lice"), isOn: bind(\.person))
                                Toggle(t("Dobavljač"), isOn: bind(\.supplier))
                            }
                        }
                        if !p.person {
                            FormRow(label: "PIB") {
                                HStack {
                                    field("9 cifara", bind(\.pib), width: 140)
                                    if !p.pib.isEmpty && !p.foreign && !Company.validPIB(p.pib) { Text(t("PIB nije ispravan")).font(.caption).foregroundStyle(.orange) }
                                    Button(t("Da li je na eFakturi?")) { Task { await checkSEF() } }.buttonStyle(SoftButtonStyle()).disabled(p.pib.isEmpty)
                                    if let check { Text(t(check)).font(.callout).foregroundStyle(.secondary) }
                                }
                            }
                            FormRow(label: "Matični broj") { field("8 cifara", bind(\.mb), width: 140) }
                            FormRow(label: "JBKJS") { field("samo javni sektor", bind(\.jbkjs), width: 140) }
                        }
                        FormRow(label: "Adresa") { field("Ulica i broj", bind(\.address)) }
                        FormRow(label: "Mesto") { HStack { field("Poštanski broj", bind(\.postal), width: 110); field("Mesto", bind(\.city)) } }
                        FormRow(label: "Država") {
                            HStack {
                                field("Država", bind(\.country), width: 180)
                                field("Kod", bind(\.countryCode), width: 60).help(t("Dvoslovni kod države: RS, DE, US…"))
                                if p.foreign { field("PDV broj (VAT ID)", bind(\.vatID), width: 180) }
                            }
                        }
                        FormRow(label: "Mejl") { field("za slanje fakture", bind(\.email)) }
                        FormRow(label: "Telefon") { field("", bind(\.phone), width: 200) }
                        FormRow(label: "Valuta") {
                            Picker("", selection: bind(\.currency)) { ForEach(["RSD", "EUR", "USD", "CHF", "GBP"], id: \.self) { Text($0).tag($0) } }
                                .labelsHidden().frame(width: 90)
                        }
                        if p.supplier { FormRow(label: "Račun") { field("za nalog za plaćanje", bind(\.account), width: 240) } }
                        FormRow(label: "Napomena") { field("", bind(\.note)) }
                    }
                }
                contracts
                history
                Button(t("Obriši kupca…"), role: .destructive) { confirmDelete = true }.buttonStyle(.plain).foregroundStyle(.red)
            }
            .padding(28).frame(maxWidth: 960, alignment: .leading).frame(maxWidth: .infinity)
        }
        .confirmationDialog(t("Obrisati \(p.shownName)?"), isPresented: $confirmDelete) {
            Button(t("Obriši"), role: .destructive) { let x = p; close(); store.delete(party: x) }
        } message: { Text(t("Izdati dokumenti ostaju nepromenjeni, jer čuvaju svoju kopiju podataka kupca.")) }
    }

    private var contracts: some View {
        card("Ugovori") {
            Text(t("Aplikacija vas podseća 30 i 7 dana pre isteka ugovora.")).font(.callout).foregroundStyle(.secondary)
            ForEach(p.contracts) { c in ContractRow(partyID: id, contractID: c.id) }
            Button { var x = p; x.contracts.append(PartyContract()); store.upsert(x) } label: { Label(t("Dodaj ugovor"), systemImage: "plus") }
                .buttonStyle(SoftButtonStyle())
        }
    }

    @ViewBuilder private var history: some View {
        let docs = store.docs.filter { $0.party?.id == id }
        if !docs.isEmpty {
            card("Dokumenti") {
                ForEach(docs) { d in
                    Button { DocumentsView.open = d.id; monitor.route = .pausal(.documents) } label: { DocRow(doc: d) }.buttonStyle(.plain)
                }
            }
        }
    }

    private func checkSEF() async {
        guard let f = store.firm, let key = PausalSecrets.apiKey(f.id) else { check = "Prvo upišite API ključ u delu eFaktura."; return }
        check = "Proveravam…"
        do {
            let ok = try await SEFClient(key: key, demo: f.sefDemo).registered(pib: p.pib, mb: p.mb, jbkjs: p.jbkjs)
            check = ok ? "Da, šaljite preko eFakture." : "Nije. Pošaljite PDF mejlom."
        } catch { check = error.localizedDescription }
    }
}

private struct ContractRow: View {
    let partyID: UUID
    let contractID: UUID
    @ObservedObject private var store = PausalStore.shared
    private func bind<V>(_ kp: WritableKeyPath<PartyContract, V>, _ d: V) -> Binding<V> {
        Binding(get: { store.party(partyID)?.contracts.first { $0.id == contractID }?[keyPath: kp] ?? d }, set: { v in
            guard var p = store.party(partyID), let i = p.contracts.firstIndex(where: { $0.id == contractID }) else { return }
            p.contracts[i][keyPath: kp] = v; store.upsert(p)
        })
    }
    var body: some View {
        HStack(spacing: 8) {
            field("Naziv ili broj ugovora", bind(\.title, ""))
            DatePicker(t("od"), selection: bind(\.from, Date()), displayedComponents: .date).frame(width: 150)
            DatePicker(t("do"), selection: bind(\.until, Date()), displayedComponents: .date).frame(width: 150)
            AmountField(title: "iznos", value: bind(\.amount, 0))
            Button { guard var p = store.party(partyID) else { return }; p.contracts.removeAll { $0.id == contractID }; store.upsert(p) } label: { Image(systemName: "minus.circle") }
                .buttonStyle(.plain).foregroundStyle(.secondary)
        }
    }
}

// MARK: - Products

struct ProductsView: View {
    @ObservedObject private var store = PausalStore.shared
    @State private var editing: UUID?
    @State private var query = ""
    @State private var message: String?

    var body: some View {
        if let id = editing, store.product(id) != nil {
            ProductEditor(id: id) { editing = nil }
        } else {
            PausalScreen(title: "Magacin", subtitle: "Usluge i proizvodi sa cenama. Stanje zalihe se računa iz prijemnica, otpremnica i faktura.") {
                HStack(spacing: 8) {
                    Button(t("Uvoz iz Excela")) { importCSV() }.buttonStyle(SoftButtonStyle())
                        .help(t("CSV fajl sa kolonama: naziv, jedinica, cena, šifra, barkod."))
                    Button { if let f = store.firmID { let p = Product(firmID: f); store.upsert(p); editing = p.id } } label: { Label(t("Nova stavka"), systemImage: "plus") }
                        .buttonStyle(SoftButtonStyle(prominent: true))
                }
            } content: {
                if let message { Text(t(message)).foregroundStyle(.secondary) }
                let list = store.products.filter { query.isEmpty || $0.matches(query) }
                let tracked = store.products.filter(\.trackStock)
                HStack {
                    TextField(t("Pretraga po nazivu, šifri ili barkodu"), text: $query).textFieldStyle(.roundedBorder).frame(maxWidth: 320)
                    Spacer()
                    if !tracked.isEmpty {
                        let value = tracked.reduce(0) { $0 + max(0, store.stock($1)) * store.cost($1) }
                        Text(t("Vrednost zalihe: ") + Money.format(value, decimals: 0) + " din").monospacedDigit().foregroundStyle(.secondary)
                    }
                    Button(t("Izvoz u Excel")) { exportCSV() }.buttonStyle(SoftButtonStyle()).disabled(store.products.isEmpty)
                }
                if list.isEmpty { Empty(text: store.products.isEmpty ? "Upišite usluge i proizvode koje često fakturišete; na fakturi ih birate jednim klikom." : "Nema rezultata.") }
                else {
                    Panel {
                        LazyVStack(spacing: 0) {
                            ForEach(list) { p in
                                Button { editing = p.id } label: { row(p) }.buttonStyle(.plain)
                                if p.id != list.last?.id { Divider().padding(.leading, 46) }
                            }
                        }
                    }
                }
            }
        }
    }

    private func row(_ p: Product) -> some View {
        HStack(spacing: 12) {
            Image(systemName: p.kind == .goods ? "shippingbox" : "wrench.and.screwdriver").foregroundStyle(Color.brand).frame(width: 22)
            VStack(alignment: .leading, spacing: 2) {
                Text(t(p.name.isEmpty ? "Bez naziva" : p.name)).fontWeight(.medium)
                Text(t([p.code, p.unit].filter { !$0.isEmpty }.joined(separator: " · "))).font(.caption).foregroundStyle(.secondary)
            }
            Spacer()
            if p.trackStock {
                let s = store.stock(p)
                StatusBadge(text: "Stanje \(Money.format(s, decimals: s == s.rounded() ? 0 : 2)) \(p.unit)", color: s <= p.minStock ? .red : .secondary)
            }
            Text(Money.format(p.price, p.currency)).monospacedDigit()
        }
        .padding(.horizontal, 12).padding(.vertical, 9).contentShape(Rectangle())
    }

    private func exportCSV() {
        let rows = store.products.map { p in [p.name, p.unit, Money.format(p.price), p.currency, p.code, p.barcode, p.kind.title, p.trackStock ? Money.format(store.stock(p)) : ""] }
        Output.save(CSV.table([["Naziv", "Jedinica", "Cena", "Valuta", "Šifra", "Barkod", "Vrsta", "Stanje"]] + rows), name: "Magacin", type: "csv")
    }

    private func importCSV() {
        let panel = NSOpenPanel()
        panel.allowedContentTypes = [.commaSeparatedText, .plainText]
        guard panel.runModal() == .OK, let url = panel.url, let f = store.firmID,
              let text = (try? String(contentsOf: url, encoding: .utf8)) ?? (try? String(contentsOf: url, encoding: .windowsCP1250)) else { return }
        var added = 0
        for line in text.split(whereSeparator: \.isNewline) {
            let sep: Character = line.contains(";") ? ";" : ","
            let c = line.split(separator: sep, omittingEmptySubsequences: false).map { $0.trimmingCharacters(in: CharacterSet(charactersIn: "\" ")) }
            guard let name = c.first, !name.isEmpty, name.lowercased() != "naziv" else { continue }
            var p = Product(firmID: f)
            p.name = name
            if c.count > 1, !c[1].isEmpty { p.unit = c[1] }
            if c.count > 2 { p.price = Money.parse(c[2]) ?? 0 }
            if c.count > 3 { p.code = c[3] }
            if c.count > 4 { p.barcode = c[4] }
            store.upsert(p); added += 1
        }
        message = "Uvezeno stavki: \(added)."
    }
}

struct ProductEditor: View {
    let id: UUID
    let close: () -> Void
    @ObservedObject private var store = PausalStore.shared
    private var p: Product { store.product(id)! }
    private func bind<V>(_ kp: WritableKeyPath<Product, V>) -> Binding<V> {
        Binding(get: { p[keyPath: kp] }, set: { v in var x = p; x[keyPath: kp] = v; store.upsert(x) })
    }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 18) {
                BackButton(title: "Magacin", action: close)
                Text(t(p.name.isEmpty ? "Nova stavka" : p.name)).font(.system(size: 26, weight: .semibold)).tracking(-0.3)
                card("Podaci") {
                    Grid(alignment: .leading, horizontalSpacing: 12, verticalSpacing: 10) {
                        FormRow(label: "Naziv") { field("Kako piše na fakturi", bind(\.name)) }
                        FormRow(label: "Vrsta") {
                            Picker("", selection: bind(\.kind)) { ForEach(ItemKind.allCases, id: \.self) { Text(t($0.title)).tag($0) } }
                                .labelsHidden().pickerStyle(.segmented).frame(width: 220)
                        }
                        FormRow(label: "Cena") {
                            HStack {
                                AmountField(title: "cena", value: bind(\.price), width: 120)
                                Picker("", selection: bind(\.currency)) { ForEach(["RSD", "EUR", "USD"], id: \.self) { Text($0).tag($0) } }.labelsHidden().frame(width: 80)
                                Text(t("po")).foregroundStyle(.secondary)
                                field("jedinica", bind(\.unit), width: 70)
                            }
                        }
                        FormRow(label: "Šifra") { HStack { field("", bind(\.code), width: 140); field("Barkod", bind(\.barcode), width: 180) } }
                        FormRow(label: "Zaliha") {
                            HStack {
                                Toggle(t("Prati stanje"), isOn: bind(\.trackStock))
                                if p.trackStock {
                                    Text(t("upozori ispod")).foregroundStyle(.secondary)
                                    AmountField(title: "min.", value: bind(\.minStock), width: 70)
                                    Text(t("Stanje: ") + Money.format(store.stock(p))).monospacedDigit()
                                }
                            }
                        }
                    }
                }
                card("Normativ") {
                    Text(t("Proizvod sastavljen od drugih stavki: kada ga prodate, sa zalihe se skidaju sastojci.")).font(.callout).foregroundStyle(.secondary)
                    ForEach(p.components) { c in
                        HStack {
                            Text(t(store.product(c.productID)?.name ?? "Obrisana stavka"))
                            Spacer()
                            Text(Money.format(c.qty) + " " + (store.product(c.productID)?.unit ?? "")).monospacedDigit()
                            Button { var x = p; x.components.removeAll { $0.id == c.id }; store.upsert(x) } label: { Image(systemName: "minus.circle") }.buttonStyle(.plain).foregroundStyle(.secondary)
                        }
                    }
                    Menu {
                        ForEach(store.products.filter { $0.id != id && $0.trackStock }) { o in
                            Button(t(o.name)) { var x = p; x.components.append(.init(productID: o.id, qty: 1)); store.upsert(x) }
                        }
                    } label: { Label(t("Dodaj sastojak"), systemImage: "plus") }
                    .menuStyle(.borderlessButton).fixedSize()
                }
                Button(t("Obriši stavku"), role: .destructive) { let x = p; close(); store.delete(product: x) }.buttonStyle(.plain).foregroundStyle(.red)
            }
            .padding(28).frame(maxWidth: 960, alignment: .leading).frame(maxWidth: .infinity)
        }
    }
}

// MARK: - Activities (hours)

struct ActivitiesView: View {
    @ObservedObject private var store = PausalStore.shared
    @EnvironmentObject var monitor: CardMonitor
    @State private var draft = Activity(firmID: UUID())
    @State private var showInvoiced = false

    var body: some View {
        PausalScreen(title: "Sati rada", subtitle: "Evidencija rada po klijentu. Neplaćeni sati jednim klikom postaju faktura.") {
            card("Novi unos") {
                HStack(spacing: 8) {
                    Picker(t("Klijent"), selection: $draft.partyID) {
                        Text(t("Izaberite…")).tag(UUID?.none)
                        ForEach(store.parties.filter { !$0.supplier }) { p in Text(t(p.shownName)).tag(UUID?.some(p.id)) }
                    }
                    .frame(maxWidth: 260)
                    DatePicker("", selection: $draft.date, displayedComponents: .date).labelsHidden()
                    AmountField(title: "sati", value: $draft.hours, width: 60)
                    AmountField(title: "cena po satu", value: $draft.rate, width: 100)
                }
                HStack {
                    field("Šta je urađeno", $draft.text)
                    Button(t("Dodaj")) {
                        guard let f = store.firmID, draft.partyID != nil, draft.hours > 0 else { return }
                        var a = draft; a.id = UUID(); a.firmID = f
                        store.upsert(a)
                        draft.text = ""; draft.hours = 1
                    }
                    .buttonStyle(SoftButtonStyle(prominent: true)).disabled(draft.partyID == nil || draft.text.isEmpty)
                }
            }
            let open = store.activities.filter { $0.invoiceID == nil }
            let groups = Dictionary(grouping: open) { $0.partyID }
            if !groups.isEmpty {
                card("Za fakturisanje") {
                    ForEach(Array(groups.keys), id: \.self) { pid in
                        let items = groups[pid] ?? []
                        HStack {
                            Text(t(store.party(pid)?.shownName ?? "Bez klijenta")).fontWeight(.medium)
                            Spacer()
                            Text("\(Money.format(items.reduce(0) { $0 + $1.hours })) h · \(Money.format(items.reduce(0) { $0 + $1.hours * $1.rate }, decimals: 0))").monospacedDigit()
                            Button(t("Napravi fakturu")) { invoice(pid, items) }.buttonStyle(SoftButtonStyle()).disabled(store.party(pid) == nil)
                        }
                    }
                }
            }
            HStack {
                Toggle(t("Prikaži i fakturisane"), isOn: $showInvoiced)
                Spacer()
                Button(t("Izveštaj u Excel")) {
                    let rows = store.activities.map { a in [ContractText.date(a.date), store.party(a.partyID)?.shownName ?? "", a.text, Money.format(a.hours), Money.format(a.rate), Money.format(a.hours * a.rate), store.doc(a.invoiceID)?.number ?? ""] }
                    Output.save(CSV.table([["Datum", "Klijent", "Opis", "Sati", "Cena", "Iznos", "Faktura"]] + rows), name: "Sati rada", type: "csv")
                }
                .buttonStyle(SoftButtonStyle()).disabled(store.activities.isEmpty)
            }
            let list = store.activities.filter { showInvoiced || $0.invoiceID == nil }
            if list.isEmpty { Empty(text: "Još nema unosa.") }
            else {
                Panel {
                    LazyVStack(spacing: 0) {
                        ForEach(list) { a in
                            HStack {
                                Text(ContractText.date(a.date)).monospacedDigit().frame(width: 90, alignment: .leading)
                                Text(t(store.party(a.partyID)?.shownName ?? "")).frame(width: 180, alignment: .leading).lineLimit(1)
                                Text(t(a.text)).lineLimit(1)
                                Spacer()
                                Text(Money.format(a.hours) + " h").monospacedDigit()
                                if let n = store.doc(a.invoiceID)?.number { StatusBadge(text: n, color: .green) }
                                else {
                                    Button { store.delete(activity: a) } label: { Image(systemName: "minus.circle") }.buttonStyle(.plain).foregroundStyle(.secondary)
                                }
                            }
                            .padding(.horizontal, 12).padding(.vertical, 8)
                        }
                    }
                }
            }
        }
        .onAppear { if draft.partyID == nil { draft.partyID = store.parties.first { !$0.supplier }?.id } }
    }

    private func invoice(_ pid: UUID?, _ items: [Activity]) {
        guard var d = store.newDoc(.invoice, party: store.party(pid)) else { return }
        d.lines = items.sorted { $0.date < $1.date }.map { DocLine(name: "\($0.text) (\(ContractText.date($0.date)))", unit: "sat", qty: $0.hours, price: $0.rate) }
        store.upsert(d)
        for var a in items { a.invoiceID = d.id; store.upsert(a) }
        DocumentsView.open = d.id
        monitor.route = .pausal(.documents)
    }
}

// MARK: - KPO

struct KPOView: View {
    @ObservedObject private var store = PausalStore.shared
    @EnvironmentObject var monitor: CardMonitor
    @State private var year = Calendar.current.component(.year, from: Date())
    @State private var manual = KPOManual(firmID: UUID())
    @State private var message: String?

    private var years: [Int] {
        let now = Calendar.current.component(.year, from: Date())
        let first = store.docs.map { Calendar.current.component(.year, from: $0.tradeDate) }.min() ?? now
        return Array(min(first, now)...now).reversed()
    }

    var body: some View {
        let rows = store.kpo(year: year)
        PausalScreen(title: "KPO knjiga", subtitle: "Knjiga o ostvarenom prometu paušalno oporezovanih obveznika, popunjena iz izdatih faktura.") {
            HStack(spacing: 8) {
                Picker("", selection: $year) { ForEach(years, id: \.self) { Text(String($0)).tag($0) } }.labelsHidden().frame(width: 90)
                Menu {
                    Button(t("Sačuvaj PDF")) { if let d = pdf(rows) { Output.save(d, name: "KPO \(year)", type: "pdf") } }
                    Button(t("Štampaj")) { if let d = pdf(rows) { Output.print(pdf: d) } }
                    Button(t("Izvoz u Excel")) { Output.save(csv(rows), name: "KPO \(year)", type: "csv") }
                    Divider()
                    Menu(t("Paket za knjigovođu")) {
                        Button(t("Cela \(String(year)). godina")) { bookkeeper(months: 1...12) }
                        Divider()
                        ForEach(1...4, id: \.self) { q in Button(t("\(q). kvartal")) { bookkeeper(months: (q * 3 - 2)...(q * 3)) } }
                        Divider()
                        ForEach(1...12, id: \.self) { m in Button(t(Self.monthName(m))) { bookkeeper(months: m...m) } }
                    }
                } label: { Label(t("Izvoz"), systemImage: "square.and.arrow.up") }
                .menuStyle(.borderlessButton).fixedSize()
            }
        } content: {
            if let message { Label(t(message), systemImage: "checkmark.circle.fill").foregroundStyle(.green) }
            Panel {
                VStack(spacing: 0) {
                    kpoRow("Rb.", "Datum", "Opis knjiženja", "Proizvodi", "Usluge", "Ukupno", head: true)
                    Divider()
                    ForEach(Array(rows.enumerated()), id: \.element.id) { i, r in
                        Button { if let d = r.docID { DocumentsView.open = d; monitor.route = .pausal(.documents) } } label: {
                            kpoRow("\(i + 1)", ContractText.date(r.date), r.text, money(r.goods), money(r.services), money(r.total), head: false)
                        }
                        .buttonStyle(.plain).disabled(r.docID == nil)
                    }
                    Divider()
                    kpoRow("", "", "Ukupno", money(rows.reduce(0) { $0 + $1.goods }), money(rows.reduce(0) { $0 + $1.services }), money(rows.reduce(0) { $0 + $1.total }), head: true)
                }
            }
            card("Ručni unos") {
                Text(t("Za promet koji nije fakturisan ovde (gotovina, prodaja preko kase)."))
                    .font(.callout).foregroundStyle(.secondary)
                HStack(spacing: 8) {
                    DatePicker("", selection: $manual.date, displayedComponents: .date).labelsHidden()
                    field("Opis", $manual.text)
                    AmountField(title: "proizvodi", value: $manual.goods)
                    AmountField(title: "usluge", value: $manual.services)
                    Button(t("Dodaj")) {
                        guard let f = store.firmID, manual.goods + manual.services != 0 else { return }
                        var k = manual; k.id = UUID(); k.firmID = f; store.upsert(k)
                        manual = KPOManual(firmID: f)
                    }
                    .buttonStyle(SoftButtonStyle(prominent: true))
                }
                ForEach(store.data.kpo.filter { $0.firmID == store.firmID && Calendar.current.component(.year, from: $0.date) == year }) { k in
                    HStack {
                        Text(ContractText.date(k.date)).monospacedDigit()
                        Text(t(k.text))
                        Spacer()
                        Text(money(k.goods + k.services)).monospacedDigit()
                        Button { store.delete(kpo: k) } label: { Image(systemName: "minus.circle") }.buttonStyle(.plain).foregroundStyle(.secondary)
                    }
                }
            }
            Text(t("Iznosi u stranoj valuti preračunati su po srednjem kursu NBS sa dokumenta. Način knjiženja (datum prometa, avansi) potvrdite sa knjigovođom."))
                .font(.caption).foregroundStyle(.secondary)
        }
    }

    private func money(_ v: Double) -> String { v == 0 ? "" : Money.format(v) }

    private func kpoRow(_ a: String, _ b: String, _ c: String, _ d: String, _ e: String, _ f: String, head: Bool) -> some View {
        HStack(spacing: 8) {
            Text(head ? t(a) : a).frame(width: 34, alignment: .leading)
            Text(head ? t(b) : b).frame(width: 90, alignment: .leading)
            Text(t(c)).frame(maxWidth: .infinity, alignment: .leading).lineLimit(1)
            Text(head ? t(d) : d).frame(width: 110, alignment: .trailing)
            Text(head ? t(e) : e).frame(width: 110, alignment: .trailing)
            Text(head ? t(f) : f).frame(width: 120, alignment: .trailing)
        }
        .font(head ? .callout.weight(.semibold) : .callout).monospacedDigit()
        .padding(.horizontal, 12).padding(.vertical, 7).contentShape(Rectangle())
    }

    private func csv(_ rows: [PausalStore.KPORow]) -> Data {
        let body = rows.enumerated().map { i, r in ["\(i + 1)", ContractText.date(r.date), r.text, Money.format(r.goods), Money.format(r.services), Money.format(r.total)] }
        return CSV.table([["Redni broj", "Datum", "Opis knjiženja", "Prihod od prodaje proizvoda", "Prihod od izvršenih usluga", "Svega prihodi"]] + body)
    }

    private func pdf(_ rows: [PausalStore.KPORow]) -> Data? {
        guard let f = store.firm else { return nil }
        let s = NSMutableAttributedString()
        let font = NSFont.systemFont(ofSize: 8.5), bold = NSFont.boldSystemFont(ofSize: 8.5)
        let style = NSMutableParagraphStyle()
        style.tabStops = [NSTextTab(textAlignment: .left, location: 24), NSTextTab(textAlignment: .left, location: 80),
                          NSTextTab(textAlignment: .right, location: 330), NSTextTab(textAlignment: .right, location: 405), NSTextTab(textAlignment: .right, location: 483)]
        func add(_ text: String, _ fnt: NSFont, _ ps: NSParagraphStyle? = nil) {
            var a: [NSAttributedString.Key: Any] = [.font: fnt]
            if let ps { a[.paragraphStyle] = ps }
            s.append(NSAttributedString(string: text + "\n", attributes: a))
        }
        add("KNJIGA O OSTVARENOM PROMETU PAUŠALNO OPOREZOVANIH OBVEZNIKA (obrazac KPO) za \(year). godinu", .boldSystemFont(ofSize: 11))
        add("\(f.name), PIB \(f.pib), MB \(f.mb), \([f.address, f.city].filter { !$0.isEmpty }.joined(separator: ", ")), šifra delatnosti \(f.activity)\n", font)
        add("Rb.\tDatum\tOpis knjiženja\tProizvodi\tUsluge\tSvega", bold, style)
        for (i, r) in rows.enumerated() {
            let text = r.text.count > 52 ? String(r.text.prefix(50)) + "…" : r.text
            add("\(i + 1)\t\(ContractText.date(r.date))\t\(text)\t\(money(r.goods))\t\(money(r.services))\t\(Money.format(r.total))", font, style)
        }
        add("\tUKUPNO\t\t\(Money.format(rows.reduce(0) { $0 + $1.goods }))\t\(Money.format(rows.reduce(0) { $0 + $1.services }))\t\(Money.format(rows.reduce(0) { $0 + $1.total }))", bold, style)
        return try? Output.pdf(s, margin: 40)
    }

    static func monthName(_ m: Int) -> String {
        ["Januar", "Februar", "Mart", "April", "Maj", "Jun", "Jul", "Avgust", "Septembar", "Oktobar", "Novembar", "Decembar"][m - 1]
    }

    /// A folder for the bookkeeper: KPO book, document list with the PDF of every issued document and its attachments,
    /// incoming eFaktura invoices and archived documents, for the chosen months of the year.
    private func bookkeeper(months: ClosedRange<Int>) {
        guard let base = chooseFolder("Sačuvaj ovde"), let f = store.firm else { return }
        let cal = Calendar.current
        let inPeriod = { (d: Date) in cal.component(.year, from: d) == year && months.contains(cal.component(.month, from: d)) }
        let period = months.count == 12 ? "\(year)" : months.count == 1 ? "\(Self.monthName(months.lowerBound)) \(year)" : "\(months.lowerBound / 3 + 1). kvartal \(year)"
        let dir = base.appendingPathComponent("\(f.shownName) za knjigovođu, \(period)".replacingOccurrences(of: "/", with: "-"), isDirectory: true)
        let fm = FileManager.default
        let docsDir = dir.appendingPathComponent("Izdati dokumenti", isDirectory: true)
        try? fm.createDirectory(at: docsDir, withIntermediateDirectories: true)
        let rows = store.kpo(year: year).filter { inPeriod($0.date) }
        try? csv(rows).write(to: dir.appendingPathComponent("KPO \(period).csv"))
        if let p = pdf(rows) { try? p.write(to: dir.appendingPathComponent("KPO \(period).pdf")) }
        let docs = store.docs.filter { $0.sentAt != nil && inPeriod($0.issueDate) }
        let list = docs.map { d in [d.kind.title, d.number, ContractText.date(d.issueDate), ContractText.date(d.tradeDate), d.partyName, d.party?.pib ?? "", Money.format(d.total), d.currency, Money.format(d.totalRSD), Money.format(d.paid), store.status(d).rawValue] }
        try? CSV.table([["Vrsta", "Broj", "Datum izdavanja", "Datum prometa", "Kupac", "PIB", "Iznos", "Valuta", "Iznos u dinarima", "Plaćeno", "Status"]] + list)
            .write(to: dir.appendingPathComponent("Izdati dokumenti \(period).csv"))
        for d in docs {
            let name = "\(d.kind.title) \(d.number)".replacingOccurrences(of: "/", with: "-")
            if let p = PausalPDF.render(d, store: store) { try? p.write(to: docsDir.appendingPathComponent(name + ".pdf")) }
            for u in store.attachments(d.id) { try? fm.copyItem(at: u, to: docsDir.appendingPathComponent("\(name), prilog \(u.lastPathComponent)")) }
        }
        let incoming = store.incoming.filter { inPeriod($0.sent) }
        if !incoming.isEmpty {
            let rows = incoming.map { i in [i.number, i.supplier, i.supplierPIB, ContractText.date(i.sent), Money.format(i.amount), i.currency, SEFClient.statusTitle(i.status)] }
            try? CSV.table([["Broj", "Dobavljač", "PIB", "Datum slanja", "Iznos", "Valuta", "Status"]] + rows)
                .write(to: dir.appendingPathComponent("Ulazne eFakture \(period).csv"))
        }
        let archived = store.archive.filter { inPeriod($0.date) }
        if !archived.isEmpty {
            let arch = dir.appendingPathComponent("Arhiva", isDirectory: true)
            try? fm.createDirectory(at: arch, withIntermediateDirectories: true)
            for a in archived { try? fm.copyItem(at: store.archiveURL(a), to: arch.appendingPathComponent("\(a.category), \(a.file)")) }
        }
        NSWorkspace.shared.activateFileViewerSelecting([dir])
        message = "Paket za \(period) je sačuvan: KPO knjiga, \(docs.count) dokumenata, \(incoming.count) ulaznih eFaktura i \(archived.count) dokumenata iz arhive."
    }
}

// MARK: - Taxes

struct TaxesView: View {
    @ObservedObject private var store = PausalStore.shared
    @State private var slip: Date?
    @State private var order = PaymentOrder()
    @State private var showOrder = false
    @State private var showDecisionGuide = false
    @State private var newDeadline = Deadline(firmID: UUID())

    struct PaymentOrder {
        var payee = "", account = "", amount = 0.0, purpose = "", code = "221", model = "", reference = ""
    }

    private var months: [Date] {
        let cal = Calendar.current
        let start = cal.date(from: cal.dateComponents([.year], from: Date()))!
        return (0..<12).compactMap { cal.date(byAdding: .month, value: $0, to: start) }.filter { $0 <= Date() }.reversed()
    }

    var body: some View {
        PausalScreen(title: "Porezi", subtitle: "Mesečni porez i doprinosi sa poreskog rešenja, uplatnice sa QR kodom i podsetnici za rokove.") {
            Button(t("Kako se preuzima rešenje")) { showDecisionGuide = true }.buttonStyle(SoftButtonStyle())
            Button(t("Nalog za plaćanje")) { showOrder = true }.buttonStyle(SoftButtonStyle())
                .help(t("Bilo koji nalog za plaćanje sa NBS IPS QR kodom, za skeniranje u m-banking aplikaciji."))
        } content: {
            if let f = store.firm { decision(f) }
            card("Uplate po mesecima") {
                Text(t("Rok je 15. u mesecu za prethodni mesec. Podsetnik stiže 7 dana ranije i na dan roka.")).font(.callout).foregroundStyle(.secondary)
                ForEach(months, id: \.self) { m in
                    let paid = store.taxPaid(m)
                    let due = PausalStore.taxDue(for: m)
                    HStack {
                        Text(t(m.formatted(.dateTime.month(.wide).year().locale(Locale(identifier: "sr_Latn_RS"))).capitalized)).frame(width: 150, alignment: .leading)
                        Text(t("rok ") + ContractText.date(due)).monospacedDigit().foregroundStyle(.secondary)
                        Spacer()
                        Button(t("Uplatnice")) { slip = m }.buttonStyle(SoftButtonStyle())
                        Toggle(t("Plaćeno"), isOn: Binding(get: { paid }, set: { store.setTaxPaid(m, $0) }))
                    }
                }
            }
            deadlines
        }
        .sheet(item: Binding(get: { slip.map { SlipMonth(date: $0) } }, set: { slip = $0?.date })) { m in
            if let f = store.firm { TaxSlips(firm: f, month: m.date) }
        }
        .sheet(isPresented: $showOrder) { PaymentOrderSheet(order: $order) }
        .sheet(isPresented: $showDecisionGuide) { Guide.taxDecision }
    }

    struct SlipMonth: Identifiable { let date: Date; var id: Date { date } }

    private func decision(_ f: Firm) -> some View {
        card("Poresko rešenje") {
            Text(t("Prepišite iznose i račune sa rešenja Poreske uprave (ePorezi). Poziv na broj je vaš lični broj sa rešenja.")).font(.callout).foregroundStyle(.secondary)
            ForEach(f.taxes) { line in TaxLineRow(lineID: line.id) }
            HStack {
                Text(t("Ukupno mesečno")).fontWeight(.medium)
                Spacer()
                Text(Money.format(f.taxes.reduce(0) { $0 + $1.amount }, "RSD")).monospacedDigit().fontWeight(.medium)
            }
        }
    }

    private var deadlines: some View {
        card("Ostali rokovi") {
            Text(t("Komunalna taksa, članarine, godišnje obaveze… Podsetnik stiže 7 dana ranije.")).font(.callout).foregroundStyle(.secondary)
            ForEach(store.deadlines) { d in
                HStack {
                    Text(ContractText.date(d.date)).monospacedDigit().frame(width: 90, alignment: .leading)
                    Text(t(d.title))
                    if d.repeatYearly { Image(systemName: "repeat").font(.caption).foregroundStyle(.secondary) }
                    Spacer()
                    if d.amount > 0 { Text(Money.format(d.amount, "RSD")).monospacedDigit() }
                    Button { store.delete(deadline: d) } label: { Image(systemName: "minus.circle") }.buttonStyle(.plain).foregroundStyle(.secondary)
                }
            }
            HStack(spacing: 8) {
                field("Naziv obaveze", $newDeadline.title)
                DatePicker("", selection: $newDeadline.date, displayedComponents: .date).labelsHidden()
                AmountField(title: "iznos", value: $newDeadline.amount)
                Toggle(t("Svake godine"), isOn: $newDeadline.repeatYearly)
                Button(t("Dodaj")) {
                    guard let f = store.firmID, !newDeadline.title.isEmpty else { return }
                    var d = newDeadline; d.id = UUID(); d.firmID = f; store.upsert(d)
                    newDeadline = Deadline(firmID: f)
                }
                .buttonStyle(SoftButtonStyle(prominent: true))
            }
        }
    }
}

private struct TaxLineRow: View {
    let lineID: UUID
    @ObservedObject private var store = PausalStore.shared
    private func bind<V>(_ kp: WritableKeyPath<TaxLine, V>, _ d: V) -> Binding<V> {
        Binding(get: { store.firm?.taxes.first { $0.id == lineID }?[keyPath: kp] ?? d }, set: { v in
            guard var f = store.firm, let i = f.taxes.firstIndex(where: { $0.id == lineID }) else { return }
            f.taxes[i][keyPath: kp] = v; store.update(f)
        })
    }
    var body: some View {
        VStack(alignment: .leading, spacing: 6) {
            Text(t(store.firm?.taxes.first { $0.id == lineID }?.title ?? "")).font(.callout.weight(.medium))
            HStack(spacing: 8) {
                AmountField(title: "iznos", value: bind(\.amount, 0), width: 110)
                field("Račun primaoca", bind(\.account, ""), width: 200)
                field("Model", bind(\.model, "97"), width: 50)
                field("Poziv na broj", bind(\.reference, ""))
            }
        }
    }
}

/// The four payment slips for one month, each with an NBS IPS QR code.
private struct TaxSlips: View {
    let firm: Firm
    let month: Date
    @Environment(\.dismiss) private var dismiss

    private var monthName: String { month.formatted(.dateTime.month(.wide).year().locale(Locale(identifier: "sr_Latn_RS"))) }

    var body: some View {
        VStack(alignment: .leading, spacing: 14) {
            Text(t("Uplatnice za \(monthName)")).font(.title2.weight(.semibold))
            if firm.taxes.allSatisfy({ $0.amount == 0 }) {
                Text(t("Prvo upišite iznose i račune sa poreskog rešenja.")).foregroundStyle(.secondary)
            }
            ScrollView { SlipsPage(firm: firm, month: monthName, light: false) }
            HStack {
                Text(t("Skenirajte QR kod u aplikaciji banke, u delu „IPS skeniraj“.")).font(.caption).foregroundStyle(.secondary)
                Spacer()
                Button(t("Sačuvaj PDF")) {
                    if let d = PausalPDF.page(SlipsPage(firm: firm, month: monthName, light: true).padding(40), title: "Uplatnice \(monthName)") {
                        Output.save(d, name: "Uplatnice \(monthName)", type: "pdf")
                    }
                }
                .buttonStyle(SoftButtonStyle())
                Button(t("Zatvori")) { dismiss() }.buttonStyle(SoftButtonStyle(prominent: true)).keyboardShortcut(.defaultAction)
            }
        }
        .padding(24).frame(width: 640, height: 640)
    }
}

private struct SlipsPage: View {
    let firm: Firm
    let month: String
    let light: Bool
    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            if light { Text("Uplatnice za \(month), \(firm.name)").font(.pdf(size: 13, weight: .semibold)) }
            ForEach(firm.taxes.filter { $0.amount > 0 }) { l in
                let qr = IPSQR.text(account: l.account, payee: "Poreska uprava", amount: l.amount,
                                    payer: [firm.owner.isEmpty ? firm.name : firm.owner, firm.address, firm.city].filter { !$0.isEmpty }.joined(separator: "\n"),
                                    code: "253", purpose: "\(l.title) \(month)", model: l.model, reference: l.reference)
                HStack(alignment: .top, spacing: 14) {
                    VStack(alignment: .leading, spacing: 3) {
                        Text(l.title).font(.pdf(size: 12, weight: .semibold))
                        slipLine("Iznos", Money.format(l.amount, "RSD"))
                        slipLine("Račun primaoca", IPSQR.account(l.account).map(IPSQR.pretty) ?? l.account)
                        slipLine("Šifra plaćanja", "253")
                        slipLine("Model i poziv na broj", "\(l.model) \(l.reference)")
                        slipLine("Svrha", "\(l.title), \(month)")
                        if qr == nil { Text(IPSQR.problem(account: l.account, model: l.model, reference: l.reference) ?? "QR kod nije napravljen.").font(.pdf(size: 10)).foregroundStyle(.orange) }
                    }
                    Spacer()
                    if let qr, let img = IPSQR.image(qr, size: 110) { Image(nsImage: img).interpolation(.none).resizable().frame(width: 110, height: 110) }
                }
                .padding(12)
                .background(RoundedRectangle(cornerRadius: 8).stroke(Color.gray.opacity(0.4), lineWidth: 0.5))
            }
        }
        .foregroundStyle(light ? Color.black : Color.primary)
    }
    private func slipLine(_ a: String, _ b: String) -> some View {
        HStack(spacing: 6) { Text(a + ":").foregroundStyle(.secondary); Text(b).textSelection(.enabled) }.font(.pdf(size: 11))
    }
}

private struct PaymentOrderSheet: View {
    @Binding var order: TaxesView.PaymentOrder
    @ObservedObject private var store = PausalStore.shared
    @Environment(\.dismiss) private var dismiss
    @State private var codeQuery = ""

    private var qr: String? {
        guard order.amount > 0, !order.payee.isEmpty else { return nil }
        let f = store.firm
        return IPSQR.text(account: order.account, payee: order.payee, amount: order.amount,
                          payer: [f?.name ?? "", f?.city ?? ""].filter { !$0.isEmpty }.joined(separator: "\n"),
                          code: order.code, purpose: order.purpose, model: order.model.isEmpty ? "00" : order.model, reference: order.reference)
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 14) {
            HStack {
                Text(t("Nalog za plaćanje")).font(.title2.weight(.semibold))
                Spacer()
                if !store.payees.isEmpty {
                    Menu {
                        ForEach(store.payees) { p in
                            Button(t(p.name)) { order.payee = p.name; order.account = p.account; order.code = p.code; order.model = p.model; order.reference = p.reference; order.purpose = p.purpose }
                        }
                        Divider()
                        Menu(t("Obriši primaoca")) {
                            ForEach(store.payees) { p in Button(t(p.name), role: .destructive) { store.data.payees.removeAll { $0.id == p.id } } }
                        }
                    } label: { Label(t("Sačuvani primaoci"), systemImage: "person.crop.rectangle.stack") }
                    .menuStyle(.borderlessButton).fixedSize()
                }
            }
            HStack(alignment: .top, spacing: 20) {
                Grid(alignment: .leading, horizontalSpacing: 10, verticalSpacing: 10) {
                    FormRow(label: "Primalac") { field("Naziv primaoca", $order.payee) }
                    FormRow(label: "Račun") {
                        HStack {
                            field("160-0000000123456-54", $order.account)
                            if !order.account.isEmpty { Image(systemName: IPSQR.account(order.account) == nil ? "xmark.circle" : "checkmark.circle").foregroundStyle(IPSQR.account(order.account) == nil ? .orange : .green) }
                        }
                    }
                    FormRow(label: "Iznos") { AmountField(title: "RSD", value: $order.amount, width: 140) }
                    FormRow(label: "Svrha") { field("", $order.purpose) }
                    FormRow(label: "Šifra") {
                        Picker("", selection: $order.code) { ForEach(PaymentCodes.all, id: \.0) { c in Text("\(c.0) \(t(c.1))").tag(c.0) } }.labelsHidden()
                    }
                    FormRow(label: "Poziv na broj") { HStack { field("Model", $order.model, width: 50); field("", $order.reference) } }
                    if order.amount > 0, !order.payee.isEmpty,
                       let p = IPSQR.problem(account: order.account, model: order.model, reference: order.reference) {
                        Text(t(p)).font(.caption).foregroundStyle(.orange)
                    }
                }
                VStack {
                    if let qr, let img = IPSQR.image(qr, size: 180) { Image(nsImage: img).interpolation(.none).resizable().frame(width: 180, height: 180) }
                    else { RoundedRectangle(cornerRadius: 8).fill(.quaternary).frame(width: 180, height: 180).overlay(Text(t("QR kod")).foregroundStyle(.secondary)) }
                }
            }
            HStack {
                Button(t("Sačuvaj primaoca")) {
                    guard let f = store.firmID, !order.payee.isEmpty else { return }
                    store.data.payees.removeAll { $0.firmID == f && $0.name == order.payee }
                    store.data.payees.append(Payee(firmID: f, name: order.payee, account: order.account, code: order.code, model: order.model, reference: order.reference, purpose: order.purpose))
                }
                .buttonStyle(SoftButtonStyle()).disabled(order.payee.isEmpty || IPSQR.account(order.account) == nil)
                .help(t("Primalac, račun, šifra, model i poziv na broj se pamte za sledeći nalog."))
                if let qr, let img = IPSQR.image(qr, size: 180) {
                    Button(t("Sačuvaj PDF")) {
                        let page = VStack(alignment: .leading, spacing: 8) {
                            Text("Nalog za plaćanje").font(.pdf(size: 14, weight: .semibold))
                            Text("Primalac: \(order.payee)"); Text("Račun: \(IPSQR.account(order.account).map(IPSQR.pretty) ?? order.account)")
                            Text("Iznos: \(Money.format(order.amount, "RSD"))"); Text("Šifra plaćanja: \(order.code)")
                            Text("Svrha: \(order.purpose)"); Text("Model i poziv na broj: \(order.model) \(order.reference)")
                            Image(nsImage: img).interpolation(.none).resizable().frame(width: 150, height: 150)
                        }
                        .font(.pdf(size: 11)).foregroundStyle(.black).padding(40)
                        if let d = PausalPDF.page(page, title: "Nalog za plaćanje") { Output.save(d, name: "Nalog \(order.payee)", type: "pdf") }
                    }
                    .buttonStyle(SoftButtonStyle())
                }
                Spacer()
                Button(t("Zatvori")) { dismiss() }.buttonStyle(SoftButtonStyle(prominent: true)).keyboardShortcut(.defaultAction)
            }
        }
        .padding(24).frame(width: 700)
    }
}

// MARK: - SEF

struct SEFView: View {
    @ObservedObject private var store = PausalStore.shared
    @ObservedObject private var watcher = PausalWatcher.shared
    @EnvironmentObject var monitor: CardMonitor
    @State private var key = ""
    @State private var keySaved = false
    @State private var message: (String, Bool)?
    @State private var reject: IncomingInvoice?
    @State private var comment = ""
    @State private var showGuide = false

    var body: some View {
        PausalScreen(title: "eFaktura", subtitle: "Sistem elektronskih faktura (SEF): slanje faktura firmama i javnom sektoru i ulazne fakture sa rokom od 15 dana.") {
            Button(t("Kako se otvara eFaktura")) { showGuide = true }.buttonStyle(SoftButtonStyle())
            Button(t("Proveri sada")) { Task { await watcher.checkSEF(store); if let e = watcher.lastError { message = (e, false) } } }
                .buttonStyle(SoftButtonStyle()).disabled(!keySaved || watcher.busy)
        } content: {
            if let f = store.firm { settings(f) }
            if let (m, ok) = message {
                Label(t(m), systemImage: ok ? "checkmark.circle.fill" : "exclamationmark.triangle.fill").foregroundStyle(ok ? .green : .orange)
            }
            if let c = watcher.lastCheck {
                Text(t("Poslednja provera: ") + CSV.time(c) + (watcher.lastError.map { " · " + $0 } ?? "")).font(.caption).foregroundStyle(.secondary)
            }
            incoming
            sent
        }
        .onAppear { if let f = store.firmID { keySaved = PausalSecrets.apiKey(f) != nil } }
        .onChangeOf(store.firmID) { _, f in keySaved = f.map { PausalSecrets.apiKey($0) != nil } ?? false; key = "" }
        .sheet(isPresented: $showGuide) { Guide.sef }
        .sheet(item: $reject) { i in
            VStack(alignment: .leading, spacing: 12) {
                Text(t("Odbiti fakturu \(i.number)?")).font(.title3.weight(.semibold))
                Text(t("Razlog odbijanja vidi dobavljač.")).foregroundStyle(.secondary)
                TextField(t("Razlog"), text: $comment).textFieldStyle(.roundedBorder)
                HStack {
                    Spacer()
                    Button(t("Otkaži")) { reject = nil }.buttonStyle(SoftButtonStyle())
                    Button(t("Odbij fakturu")) { let x = i; reject = nil; Task { await decide(x, accept: false) } }
                        .buttonStyle(SoftButtonStyle(prominent: true)).disabled(comment.trimmingCharacters(in: .whitespaces).isEmpty)
                }
            }
            .padding(24).frame(width: 440)
        }
    }

    private func settings(_ f: Firm) -> some View {
        card("Pristup") {
            Text(t("API ključ pravite na portalu eFaktura: Podešavanja, API upravljanje. Čuva se u Keychain-u ovog Mac-a.")).font(.callout).foregroundStyle(.secondary)
            HStack(spacing: 8) {
                SecureField(t(keySaved ? "Ključ je sačuvan; upišite novi da ga zamenite" : "API ključ"), text: $key).textFieldStyle(.roundedBorder)
                Button(t("Sačuvaj i proveri")) { Task { await saveKey(f) } }.buttonStyle(SoftButtonStyle(prominent: true)).disabled(key.isEmpty && !keySaved)
                if keySaved {
                    Button(t("Ukloni")) { PausalSecrets.setAPIKey(nil, firm: f.id); keySaved = false; message = nil }.buttonStyle(SoftButtonStyle())
                }
            }
            Toggle(t("Demo okruženje (demoefaktura.mfin.gov.rs), za probu bez pravih faktura"), isOn: Binding(get: { f.sefDemo }, set: { var x = f; x.sefDemo = $0; store.update(x) }))
        }
    }

    private func saveKey(_ f: Firm) async {
        let k = key.trimmingCharacters(in: .whitespacesAndNewlines)
        if !k.isEmpty { PausalSecrets.setAPIKey(k, firm: f.id) }
        guard let use = PausalSecrets.apiKey(f.id) else { return }
        do {
            try await SEFClient(key: use, demo: f.sefDemo).test()
            keySaved = true; key = ""
            message = ("Ključ radi. Ulazne fakture se proveravaju same svakih 30 minuta.", true)
        } catch {
            keySaved = true
            message = ("Ključ je sačuvan, ali provera nije uspela: \(error.localizedDescription)", false)
        }
    }

    @ViewBuilder private var incoming: some View {
        let list = store.incoming
        card("Ulazne fakture") {
            if list.isEmpty { Text(t(keySaved ? "Nema ulaznih faktura u poslednjih 45 dana." : "Upišite API ključ da biste videli ulazne fakture.")).foregroundStyle(.secondary) }
            ForEach(list) { i in
                HStack(spacing: 10) {
                    VStack(alignment: .leading, spacing: 2) {
                        Text(t(i.supplier)).fontWeight(.medium).lineLimit(1)
                        Text("\(i.number) · \(ContractText.date(i.sent))").font(.caption).foregroundStyle(.secondary)
                    }
                    Spacer()
                    Text(Money.format(i.amount, i.currency)).monospacedDigit()
                    if i.open {
                        let left = RegistrationReminders.daysLeft(i.deadline)
                        StatusBadge(text: left < 0 ? "Rok prošao" : "Još \(left) d.", color: left <= 3 ? .red : .orange)
                        Button(t("Prihvati")) { Task { await decide(i, accept: true) } }.buttonStyle(SoftButtonStyle(prominent: true))
                        Button(t("Odbij…")) { comment = ""; reject = i }.buttonStyle(SoftButtonStyle())
                    } else {
                        StatusBadge(text: SEFClient.statusTitle(i.status), color: i.status == "Approved" ? .green : .secondary)
                    }
                    Button { Task { await openPDF(i) } } label: { Image(systemName: "doc.richtext") }.buttonStyle(.plain).help(t("Otvori PDF"))
                }
            }
        }
    }

    @ViewBuilder private var sent: some View {
        let list = store.docs.filter { $0.sef != nil }
        if !list.isEmpty {
            card("Poslate fakture") {
                ForEach(list) { d in
                    Button { DocumentsView.open = d.id; monitor.route = .pausal(.documents) } label: { DocRow(doc: d) }.buttonStyle(.plain)
                }
            }
        }
    }

    private func client() -> SEFClient? {
        guard let f = store.firm, let k = PausalSecrets.apiKey(f.id) else { return nil }
        return SEFClient(key: k, demo: f.sefDemo)
    }

    private func decide(_ i: IncomingInvoice, accept: Bool) async {
        guard let c = client() else { return }
        do {
            try await c.decide(i.id, accept: accept, comment: accept ? "" : comment)
            if let idx = store.data.incoming.firstIndex(where: { $0.id == i.id && $0.firmID == i.firmID }) { store.data.incoming[idx].status = accept ? "Approved" : "Rejected" }
            message = (accept ? "Faktura je prihvaćena." : "Faktura je odbijena.", true)
        } catch { message = (error.localizedDescription, false) }
    }

    private func openPDF(_ i: IncomingInvoice) async {
        guard let c = client() else { return }
        do {
            let data = try await c.incomingPDF(i.id)
            let url = FileManager.default.temporaryDirectory.appendingPathComponent("eFaktura \(i.number)".replacingOccurrences(of: "/", with: "-") + ".pdf")
            try data.write(to: url)
            NSWorkspace.shared.open(url)
        } catch { message = (error.localizedDescription, false) }
    }
}

// MARK: - Tools

enum PaymentCodes {
    /// Non-cash payment codes (NBS, SifrePlacanjaDinarske.xml). Cash codes are the same with 1 in front.
    static let all: [(String, String)] = [
        ("220", "Promet robe i usluga – međufazna potrošnja"), ("221", "Promet robe i usluga – finalna potrošnja"),
        ("222", "Usluge javnih preduzeća"), ("223", "Investicije u objekte i opremu"), ("224", "Investicije – ostalo"),
        ("225", "Zakupnine stvari u javnoj svojini"), ("226", "Zakupnine"), ("227", "Subvencije"), ("228", "Subvencije"),
        ("231", "Carine i druge uvozne dažbine"), ("240", "Zarade i druga primanja zaposlenih"), ("241", "Neoporeziva primanja zaposlenih"),
        ("242", "Naknade zarada na teret poslodavca"), ("244", "Isplate preko omladinskih i studentskih zadruga"), ("245", "Penzije"),
        ("246", "Obustave od penzija i zarada"), ("247", "Naknade zarada na teret drugih isplatilaca"),
        ("248", "Prihodi fizičkih lica od kapitala i drugih imovinskih prava"), ("249", "Ostali prihodi fizičkih lica"),
        ("253", "Uplata javnih prihoda izuzev poreza i doprinosa po odbitku"), ("254", "Uplata poreza i doprinosa po odbitku"),
        ("257", "Povraćaj više naplaćenih ili pogrešno naplaćenih tekućih prihoda"),
        ("258", "Preknjižavanje više uplaćenih ili pogrešno uplaćenih tekućih prihoda"), ("260", "Premije osiguranja i nadoknada štete"),
        ("261", "Raspored tekućih prihoda"), ("262", "Transferi u okviru državnih organa"), ("263", "Ostali transferi"),
        ("264", "Prenos sredstava iz budžeta za obezbeđenje povraćaja više naplaćenih tekućih prihoda"), ("265", "Uplata pazara"),
        ("266", "Isplata gotovine"), ("270", "Kratkoročni krediti"), ("271", "Dugoročni krediti"), ("272", "Aktivna kamata"),
        ("273", "Polaganje oročenih depozita"), ("275", "Ostali plasmani"), ("276", "Otplata kratkoročnih kredita"),
        ("277", "Otplata dugoročnih kredita"), ("278", "Povraćaj oročenih depozita"), ("279", "Pasivna kamata"),
        ("280", "Eskont hartija od vrednosti"), ("281", "Pozajmice osnivača za likvidnost"), ("282", "Povraćaj pozajmice za likvidnost osnivaču"),
        ("283", "Naplata čekova građana"), ("284", "Platne kartice"), ("285", "Menjački poslovi"), ("286", "Kupoprodaja deviza"),
        ("287", "Donacije i sponzorstva"), ("288", "Donacije"), ("289", "Transakcije po nalogu građana"), ("290", "Druge transakcije"),
    ]
}

struct ToolsView: View {
    @ObservedObject private var store = PausalStore.shared
    @AppStorage("independenceTest") private var answers = ""     // indexes of the checked criteria, "0,5,8"
    @AppStorage("calcRates") private var ratesText = "10;24;10.3;0.75"
    @State private var taxBase = 0.0
    @State private var contribBase = 0.0
    @State private var revenue = 0.0
    @State private var codeQuery = ""

    static let criteria = [
        "Nalogodavac određuje radno vreme, odmore ili odsustva.",
        "Radite u prostorijama nalogodavca ili na mestu koje on odredi.",
        "Nalogodavac vas obučava ili organizuje vaše stručno usavršavanje.",
        "Angažovani ste preko oglasa za posao ili agencije za zapošljavanje.",
        "Nalogodavac obezbeđuje alat i opremu ili vas usmerava i kontroliše u radu.",
        "Od jednog nalogodavca imate 70% ili više prihoda u poslednjih 12 meseci.",
        "Ugovorom nije predviđen vaš poslovni rizik (npr. odgovornost za grešku).",
        "Ugovorom vam je zabranjeno da radite za druge nalogodavce.",
        "Za istog nalogodavca radite 130 ili više radnih dana u 12 meseci.",
    ]

    private var checked: Set<Int> { Set(answers.split(separator: ",").compactMap { Int($0) }) }
    private func toggle(_ i: Int, _ on: Bool) {
        var s = checked; if on { s.insert(i) } else { s.remove(i) }
        answers = s.sorted().map(String.init).joined(separator: ",")
    }
    private var rates: [Double] { ratesText.split(separator: ";").map { Double($0) ?? 0 } + [0, 0, 0, 0] }

    var body: some View {
        PausalScreen(title: "Alati", subtitle: "Test samostalnosti, kalkulator obaveza, šifre plaćanja i šifre delatnosti.") {
            test
            calculator
            codes
            card("Šifre delatnosti") { ActivityCodeList() }
        }
    }

    private var test: some View {
        card("Test samostalnosti") {
            Text(t("Ako je ispunjeno 5 ili više od 9 kriterijuma za istog nalogodavca, prihod se oporezuje kao prihod iz radnog odnosa (član 85 Zakona o porezu na dohodak građana). Proverite za svakog većeg klijenta.")).font(.callout).foregroundStyle(.secondary).fixedSize(horizontal: false, vertical: true)
            ForEach(Self.criteria.indices, id: \.self) { i in
                Toggle(isOn: Binding(get: { checked.contains(i) }, set: { toggle(i, $0) })) {
                    VStack(alignment: .leading, spacing: 2) {
                        Text(t("\(i + 1). " + Self.criteria[i]))
                        if i == 5, let top = store.topClientShare() {
                            Text(t("Iz vaših faktura: \(top.name) čini \(Int(top.share * 100))% prihoda.")).font(.caption).foregroundStyle(top.share >= 0.7 ? .orange : .secondary)
                        }
                    }
                }
            }
            let n = checked.count
            Label(t(n >= 5 ? "Ispunjeno \(n) od 9: test nije prošao. Razgovarajte sa knjigovođom o ugovoru i načinu rada." : "Ispunjeno \(n) od 9: test je prošao (granica je 5)."),
                  systemImage: n >= 5 ? "exclamationmark.triangle.fill" : "checkmark.circle.fill")
                .foregroundStyle(n >= 5 ? .red : .green).fontWeight(.medium)
        }
    }

    private var calculator: some View {
        let r = rates
        let tax = taxBase * r[0] / 100
        let pio = contribBase * r[1] / 100, health = contribBase * r[2] / 100, unemp = contribBase * r[3] / 100
        let monthly = tax + pio + health + unemp
        return card("Kalkulator obaveza") {
            Text(t("Osnovice su na poreskom rešenju. Stope možete promeniti ako se zakon promeni.")).font(.callout).foregroundStyle(.secondary)
            Grid(alignment: .leading, horizontalSpacing: 12, verticalSpacing: 8) {
                FormRow(label: "Osnovica za porez") { AmountField(title: "mesečno", value: $taxBase, width: 140) }
                FormRow(label: "Osnovica za doprinose") { AmountField(title: "mesečno", value: $contribBase, width: 140) }
                FormRow(label: "Očekivani prihod") { AmountField(title: "mesečno", value: $revenue, width: 140) }
                FormRow(label: "Stope u %") {
                    TextField("", text: $ratesText).textFieldStyle(.roundedBorder).frame(width: 200)
                        .help(t("Porez; PIO; zdravstvo; nezaposlenost, odvojeno tačka-zarezom."))
                }
            }
            Divider()
            line("Porez (\(Money.format(r[0]))%)", tax)
            line("PIO (\(Money.format(r[1]))%)", pio)
            line("Zdravstvo (\(Money.format(r[2]))%)", health)
            line("Nezaposlenost (\(Money.format(r[3]))%)", unemp)
            line("Ukupno mesečno", monthly).fontWeight(.semibold)
            line("Ukupno godišnje", monthly * 12)
            if revenue > 0 { line("Ostaje vam mesečno", revenue - monthly).foregroundStyle(Color.brand) }
        }
    }

    private func line(_ a: String, _ v: Double) -> some View {
        HStack { Text(t(a)); Spacer(); Text(Money.format(v, "RSD")).monospacedDigit() }
    }

    private var codes: some View {
        card("Šifre plaćanja") {
            TextField(t("Pretraga: broj ili reč (zakup, porez, zarada…)"), text: $codeQuery).textFieldStyle(.roundedBorder).frame(maxWidth: 360)
            let list = PaymentCodes.all.filter { codeQuery.isEmpty || $0.0.hasPrefix(codeQuery) || $0.1.range(of: codeQuery, options: [.caseInsensitive, .diacriticInsensitive]) != nil }
            ForEach(list, id: \.0) { c in
                HStack(alignment: .firstTextBaseline) { Text(c.0).monospacedDigit().fontWeight(.medium).frame(width: 40, alignment: .leading); Text(t(c.1)) }
            }
            Text(t("Gotovinske uplate imaju 1 na početku (npr. 153). Paušalni porez i doprinosi: 253.")).font(.caption).foregroundStyle(.secondary)
        }
    }
}

// MARK: - Firm

struct FirmView: View {
    @ObservedObject private var store = PausalStore.shared
    @State private var newAccount = ""
    @State private var confirmDelete = false
    @State private var pickCode = false

    private func bind<V>(_ kp: WritableKeyPath<Firm, V>) -> Binding<V> {
        Binding(get: { store.firm![keyPath: kp] }, set: { v in guard var f = store.firm else { return }; f[keyPath: kp] = v; store.update(f) })
    }

    var body: some View {
        if let f = store.firm {
            PausalScreen(title: "Firma", subtitle: "Podaci koji idu na svaki dokument. Za više firmi, svaka ima svoje kupce, brojeve i KPO knjigu.") {
                Button { store.addFirm() } label: { Label(t("Nova firma"), systemImage: "plus") }.buttonStyle(SoftButtonStyle())
            } content: {
                card("Podaci za fakturu") {
                    Grid(alignment: .leading, horizontalSpacing: 12, verticalSpacing: 10) {
                        FormRow(label: "Naziv") { field("Ime Prezime PR Naziv Mesto, kao u APR-u", bind(\.name)) }
                        FormRow(label: "Preduzetnik") { field("Ime i prezime, potpisuje dokumente", bind(\.owner)) }
                        FormRow(label: "Adresa") { field("Ulica i broj", bind(\.address)) }
                        FormRow(label: "Mesto") { HStack { field("Poštanski broj", bind(\.postal), width: 110); field("Mesto", bind(\.city)) } }
                        FormRow(label: "PIB") {
                            HStack {
                                field("9 cifara", bind(\.pib), width: 140)
                                if !f.pib.isEmpty && !Company.validPIB(f.pib) { Text(t("PIB nije ispravan")).font(.caption).foregroundStyle(.orange) }
                            }
                        }
                        FormRow(label: "Matični broj") {
                            HStack {
                                field("8 cifara", bind(\.mb), width: 140)
                                if !f.mb.isEmpty && !Company.validMB(f.mb) { Text(t("Matični broj ima 8 cifara")).font(.caption).foregroundStyle(.orange) }
                            }
                        }
                        FormRow(label: "Šifra delatnosti") {
                            VStack(alignment: .leading, spacing: 4) {
                                HStack {
                                    field("npr. 6210", bind(\.activity), width: 140)
                                    Button(t("Izaberi sa spiska…")) { pickCode = true }.buttonStyle(.plain).foregroundStyle(Color.brand)
                                }
                                if let c = ActivityCodes.code(f.activity) { Text(t(c.name)).font(.caption).foregroundStyle(.secondary) }
                                let change = ActivityCodes.change(f.activity)
                                if !change.isEmpty {
                                    Text(t("Od 1.1.2027. važi nova klasifikacija (KD 2025) i ova šifra prelazi u: \(change.map { "\($0.code) \($0.name)" }.joined(separator: "; ")). APR šifru menja sam, bez zahteva. Izaberite novu kada je APR potvrdi."))
                                        .font(.caption).foregroundStyle(.orange).fixedSize(horizontal: false, vertical: true)
                                } else if !f.activity.isEmpty && ActivityCodes.code(f.activity) == nil {
                                    Text(t("Šifra ne postoji u klasifikaciji KD 2025.")).font(.caption).foregroundStyle(.orange)
                                }
                            }
                            .sheet(isPresented: $pickCode) { ActivityCodePicker { code in var x = f; x.activity = code.filter(\.isNumber); store.update(x) } }
                        }
                        FormRow(label: "Kontakt") { HStack { field("Mejl", bind(\.email)); field("Telefon", bind(\.phone), width: 160) } }
                        FormRow(label: "Sajt") { field("", bind(\.website)) }
                    }
                }
                card("Tekući računi") {
                    ForEach(f.accounts, id: \.self) { a in
                        HStack {
                            Text(IPSQR.account(a).map(IPSQR.pretty) ?? a).monospacedDigit()
                            if a == f.account { StatusBadge(text: "Na fakturi", color: Color.brand) }
                            Spacer()
                            if a != f.account { Button(t("Stavi na fakturu")) { var x = f; x.accounts.removeAll { $0 == a }; x.accounts.insert(a, at: 0); store.update(x) }.buttonStyle(.plain).foregroundStyle(Color.brand) }
                            Button { var x = f; x.accounts.removeAll { $0 == a }; store.update(x) } label: { Image(systemName: "minus.circle") }.buttonStyle(.plain).foregroundStyle(.secondary)
                        }
                    }
                    HStack {
                        field("160-0000000123456-54", $newAccount, width: 260)
                        Button(t("Dodaj račun")) {
                            guard let r = IPSQR.account(newAccount) else { return }
                            var x = f; x.accounts.append(IPSQR.pretty(r)); store.update(x); newAccount = ""
                        }
                        .buttonStyle(SoftButtonStyle()).disabled(IPSQR.account(newAccount) == nil)
                        if !newAccount.isEmpty && IPSQR.account(newAccount) == nil { Text(t("Kontrolni broj računa nije ispravan")).font(.caption).foregroundStyle(.orange) }
                    }
                }
                card("Izgled dokumenata") {
                    Grid(alignment: .leading, horizontalSpacing: 12, verticalSpacing: 10) {
                        FormRow(label: "Logo") {
                            HStack {
                                if let d = f.logo, let img = NSImage(data: d) { Image(nsImage: img).resizable().scaledToFit().frame(height: 40) }
                                Button(t(f.logo == nil ? "Izaberi sliku…" : "Promeni…")) { pickLogo() }.buttonStyle(SoftButtonStyle())
                                if f.logo != nil { Button(t("Ukloni")) { var x = f; x.logo = nil; store.update(x) }.buttonStyle(SoftButtonStyle()) }
                            }
                        }
                        FormRow(label: "Mesto izdavanja") { field("podrazumevano mesto firme", bind(\.place), width: 220) }
                        FormRow(label: "Numeracija") {
                            HStack {
                                field("{n}/{yyyy}", bind(\.numbering), width: 140)
                                Text("{n} " + t("redni broj") + ", {yyyy} " + t("godina") + ", {yy} " + t("kratka godina")).font(.caption).foregroundStyle(.secondary)
                            }
                        }
                        FormRow(label: "Rok plaćanja") {
                            Stepper(value: bind(\.dueDays), in: 0...120) { Text(t("\(f.dueDays) dana")) }
                        }
                        FormRow(label: "Pismo") { Toggle(t("Dokumenti na ćirilici"), isOn: bind(\.cyrillic)) }
                        FormRow(label: "Napomena") { field("ide na svaku fakturu", bind(\.note)) }
                    }
                }
                if store.data.firms.count > 1 {
                    Button(t("Obriši ovu firmu…"), role: .destructive) { confirmDelete = true }.buttonStyle(.plain).foregroundStyle(.red)
                        .disabled(store.data.docs.contains { $0.firmID == f.id })
                        .help(t("Firma sa dokumentima ne može da se obriše."))
                }
            }
            .confirmationDialog(t("Obrisati \(f.shownName)?"), isPresented: $confirmDelete) {
                Button(t("Obriši"), role: .destructive) {
                    store.data.firms.removeAll { $0.id == f.id }
                    store.data.parties.removeAll { $0.firmID == f.id }
                    store.data.products.removeAll { $0.firmID == f.id }
                    store.data.selected = store.data.firms.first?.id
                }
            }
        }
    }

    private func pickLogo() {
        let p = NSOpenPanel()
        p.allowedContentTypes = [.image]
        guard p.runModal() == .OK, let url = p.url, let img = NSImage(contentsOf: url), var f = store.firm else { return }
        // Keep the stored logo small: 600 px on the long side, PNG
        let scale = min(1, 600 / max(img.size.width, img.size.height))
        let size = NSSize(width: img.size.width * scale, height: img.size.height * scale)
        let out = NSImage(size: size)
        out.lockFocus(); img.draw(in: NSRect(origin: .zero, size: size)); out.unlockFocus()
        guard let tiff = out.tiffRepresentation, let rep = NSBitmapImageRep(data: tiff), let png = rep.representation(using: .png, properties: [:]) else { return }
        f.logo = png
        store.update(f)
    }
}
