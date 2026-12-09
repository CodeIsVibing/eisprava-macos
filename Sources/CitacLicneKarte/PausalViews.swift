import SwiftUI
import Charts
import UniformTypeIdentifiers

// MARK: - Router

struct PausalView: View {
    let tab: PausalTab
    @ObservedObject private var store = PausalStore.shared
    @EnvironmentObject var monitor: CardMonitor

    var body: some View {
        Group {
            if store.data.firms.isEmpty && tab != .tools {
                Prompt(symbol: "building.2", tint: Color.brand, title: "Paušal",
                       text: "Fakture, KPO knjiga, porezi i eFaktura na jednom mestu. Prvo upišite podatke firme koji idu na fakturu: naziv, adresu, PIB, matični broj i tekući račun.",
                       action: ("Upiši podatke firme", { store.addFirm(); monitor.route = .pausal(.firm) }))
                    .frame(maxWidth: .infinity, maxHeight: .infinity)
            } else {
                switch tab {
                case .overview: OverviewView()
                case .documents: DocumentsView()
                case .parties: PartiesView()
                case .products: ProductsView()
                case .activities: ActivitiesView()
                case .kpo: KPOView()
                case .taxes: TaxesView()
                case .sef: SEFView()
                case .tools: ToolsView()
                case .firm: FirmView()
                case .archive: ArchiveView()
                }
            }
        }
        .task { PausalWatcher.shared.start() }
    }
}

// MARK: - Shared pieces

/// Title, firm switcher and content; the same frame as the other screens of the app.
struct PausalScreen<Content: View, Actions: View>: View {
    let title: String
    let subtitle: String
    @ViewBuilder var actions: Actions
    @ViewBuilder var content: Content
    @ObservedObject private var store = PausalStore.shared

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 20) {
                HStack(alignment: .firstTextBaseline, spacing: 12) {
                    VStack(alignment: .leading, spacing: 6) {
                        Text(t(title)).font(.system(size: 26, weight: .semibold)).tracking(-0.3)
                        Text(t(subtitle)).foregroundStyle(.secondary).fixedSize(horizontal: false, vertical: true)
                    }
                    Spacer(minLength: 12)
                    actions
                }
                if store.data.firms.count > 1 { FirmSwitcher() }
                content
            }
            .padding(28).frame(maxWidth: 960, alignment: .leading).frame(maxWidth: .infinity)
        }
    }
}

extension PausalScreen where Actions == EmptyView {
    init(title: String, subtitle: String, @ViewBuilder content: () -> Content) {
        self.title = title; self.subtitle = subtitle; self.actions = EmptyView(); self.content = content()
    }
}

struct FirmSwitcher: View {
    @ObservedObject private var store = PausalStore.shared
    var body: some View {
        Picker(selection: Binding(get: { store.firmID ?? UUID() }, set: { store.data.selected = $0 })) {
            ForEach(store.data.firms) { f in Text(t(f.shownName)).tag(f.id) }
        } label: { Text(t("Firma")) }
        .frame(maxWidth: 420)
        .help(t("Svaka firma ima svoje fakture, kupce, brojeve i KPO knjigu."))
    }
}

struct StatusBadge: View {
    let text: String
    let color: Color
    var body: some View {
        Text(t(text)).font(.caption.weight(.medium)).foregroundStyle(color)
            .padding(.horizontal, 8).padding(.vertical, 2)
            .background(Capsule().fill(color.opacity(0.12)))
    }
}

extension PausalDoc.Status {
    var color: Color {
        switch self {
        case .draft: .secondary
        case .sent: .blue
        case .paid: .green
        case .partly: .orange
        case .cancelled: .secondary
        case .overdue: .red
        }
    }
}

/// Number field that accepts "12.345,60" as well as "12345.6".
struct AmountField: View {
    let title: String
    @Binding var value: Double
    var width: CGFloat = 110
    @State private var text = ""
    @FocusState private var focused: Bool

    var body: some View {
        TextField(t(title), text: $text)
            .textFieldStyle(.roundedBorder).multilineTextAlignment(.trailing).frame(width: width)
            .focused($focused)
            .onAppear { text = show(value) }
            .onChangeOf(value) { _, v in if !focused { text = show(v) } }
            .onChangeOf(text) { _, s in if let v = Money.parse(s), v != value { value = v } else if s.isEmpty { value = 0 } }
            .onChangeOf(focused) { _, f in if !f { text = show(value) } }
    }
    private func show(_ v: Double) -> String { v == 0 ? "" : Money.format(v, decimals: v == v.rounded() ? 0 : 2) }
}

struct FormRow<Content: View>: View {
    let label: String
    @ViewBuilder var content: Content
    var body: some View {
        GridRow {
            Text(t(label)).foregroundStyle(.secondary).gridColumnAlignment(.trailing)
            content
        }
    }
}

enum Mail {
    /// New message in the Mail app with the file attached. The user checks it and sends it.
    @MainActor
    static func compose(to: String, subject: String, body: String, files: [URL]) -> Bool {
        guard let service = NSSharingService(named: .composeEmail) else { return false }
        service.recipients = to.isEmpty ? [] : [to]
        service.subject = subject
        let items: [Any] = [body] + files
        guard service.canPerform(withItems: items) else { return false }
        service.perform(withItems: items)
        return true
    }
}

// MARK: - Overview

struct OverviewView: View {
    @ObservedObject private var store = PausalStore.shared
    @ObservedObject private var watcher = PausalWatcher.shared
    @EnvironmentObject var monitor: CardMonitor

    var body: some View {
        let limits = store.limits()
        let unpaid = store.unpaid()
        let unpaidSum = unpaid.reduce(0) { $0 + store.payable($1) * $1.rate - $1.paid * $1.rate }
        PausalScreen(title: "Pregled", subtitle: "Prihod, limiti, neplaćene fakture i rokovi za \(store.firm?.shownName ?? "firmu").") {
            FirstStepsPanel()
            HStack(spacing: 12) {
                tile("Prihod ove godine", Money.format(limits.year, decimals: 0) + " din", "calendar")
                tile("Poslednjih 365 dana", Money.format(limits.last365, decimals: 0) + " din", "clock.arrow.circlepath")
                tile("Neplaćeno", Money.format(unpaidSum, decimals: 0) + " din", "exclamationmark.circle", unpaid.isEmpty ? .secondary : .orange)
            }
            Panel {
                VStack(alignment: .leading, spacing: 14) {
                    LimitBar(title: "Limit za paušal (kalendarska godina)", value: limits.year, limit: PausalStore.paušalLimit)
                    LimitBar(title: "Limit za PDV (poslednjih 365 dana)", value: limits.last365, limit: PausalStore.vatLimit)
                    Text(t("Računa se iz KPO knjige. Da li prihod od stranih klijenata ulazi u limit za PDV, proverite sa knjigovođom."))
                        .font(.caption).foregroundStyle(.secondary)
                }
                .padding(16)
            }
            Panel {
                VStack(alignment: .leading, spacing: 10) {
                    Text(t("Prihod po mesecima")).font(.headline)
                    Chart(store.monthly(), id: \.month) { m in
                        BarMark(x: .value("Mesec", m.month, unit: .month), y: .value("Prihod", m.amount))
                            .foregroundStyle(Color.brand.gradient).cornerRadius(4)
                    }
                    .chartXAxis { AxisMarks(values: .stride(by: .month)) { _ in AxisValueLabel(format: .dateTime.month(.narrow)) } }
                    .frame(height: 160)
                }
                .padding(16)
            }
            let tips = recommendations(limits)
            if !tips.isEmpty {
                section("Preporuke") {
                    ForEach(tips, id: \.self) { tip in
                        Label { Text(t(tip)).fixedSize(horizontal: false, vertical: true) } icon: { Image(systemName: "lightbulb").foregroundStyle(.orange) }
                            .padding(.horizontal, 14).padding(.vertical, 10)
                    }
                }
            }
            if !unpaid.isEmpty {
                section("Neplaćene fakture") {
                    ForEach(unpaid.prefix(8)) { d in
                        Button { DocumentsView.open = d.id; monitor.route = .pausal(.documents) } label: {
                            HStack {
                                Text(d.number).monospacedDigit()
                                Text(t(d.partyName)).lineLimit(1)
                                Spacer()
                                Text(Money.format(store.payable(d) - d.paid, d.currency)).monospacedDigit()
                                StatusBadge(text: store.status(d).rawValue, color: store.status(d).color)
                            }
                            .padding(.horizontal, 14).padding(.vertical, 9).contentShape(Rectangle())
                        }
                        .buttonStyle(.plain)
                    }
                }
            }
            let upcoming = deadlines()
            if !upcoming.isEmpty {
                section("Rokovi u narednih 30 dana") {
                    ForEach(upcoming, id: \.0) { item in
                        HStack {
                            Image(systemName: "calendar.badge.clock").foregroundStyle(Color.brand)
                            Text(t(item.1))
                            Spacer()
                            Text(ContractText.date(item.0)).monospacedDigit().foregroundStyle(.secondary)
                        }
                        .padding(.horizontal, 14).padding(.vertical, 9)
                    }
                }
            }
            let waiting = store.incoming.filter(\.open)
            if !waiting.isEmpty {
                section("Ulazne eFakture čekaju odluku") {
                    ForEach(waiting) { i in
                        Button { monitor.route = .pausal(.sef) } label: {
                            HStack {
                                Text(t(i.supplier)).lineLimit(1)
                                Spacer()
                                Text(Money.format(i.amount, i.currency)).monospacedDigit()
                                let left = RegistrationReminders.daysLeft(i.deadline)
                                StatusBadge(text: left < 0 ? "Rok prošao" : "Još \(left) d.", color: left <= 3 ? .red : .orange)
                            }
                            .padding(.horizontal, 14).padding(.vertical, 9).contentShape(Rectangle())
                        }
                        .buttonStyle(.plain)
                    }
                }
            }
        }
        .task { store.runRecurring() }
    }

    private func tile(_ title: String, _ value: String, _ symbol: String, _ tint: Color = Color.brand) -> some View {
        Panel {
            VStack(alignment: .leading, spacing: 6) {
                Label(t(title), systemImage: symbol).font(.callout).foregroundStyle(.secondary)
                Text(value).font(.system(size: 20, weight: .semibold)).monospacedDigit().foregroundStyle(tint == .secondary ? Color.primary : tint == Color.brand ? Color.primary : tint)
                    .lineLimit(1).minimumScaleFactor(0.7)
            }
            .padding(14).frame(maxWidth: .infinity, alignment: .leading)
        }
    }

    private func section<C: View>(_ title: String, @ViewBuilder _ c: () -> C) -> some View {
        VStack(alignment: .leading, spacing: 8) {
            Text(t(title)).font(.headline)
            Panel { VStack(spacing: 0) { c() } }
        }
    }

    private func recommendations(_ l: PausalStore.Limits) -> [String] {
        var out: [String] = []
        if l.year > PausalStore.paušalLimit * 0.8 { out.append("Prihod ove godine je \(Int(l.year / PausalStore.paušalLimit * 100))% limita za paušal. Razgovarajte sa knjigovođom pre sledećih faktura.") }
        if l.last365 > PausalStore.vatLimit * 0.8 { out.append("Prihod u poslednjih 365 dana je \(Int(l.last365 / PausalStore.vatLimit * 100))% limita za PDV. Preko 8 miliona ulazite u sistem PDV-a.") }
        if let top = store.topClientShare(), top.share >= 0.7 {
            out.append("\(top.name) čini \(Int(top.share * 100))% prihoda u poslednjih 12 meseci. To je jedan od 9 kriterijuma testa samostalnosti; proverite test u delu Alati.")
        }
        let late = store.unpaid().filter { store.status($0) == .overdue }
        if !late.isEmpty { out.append("Faktura sa prošlim rokom: \(late.count). Opomenu šaljete iz same fakture.") }
        if store.firm?.taxes.allSatisfy({ $0.amount == 0 }) == true { out.append("Upišite iznose sa poreskog rešenja (deo Porezi), da biste dobili uplatnice sa QR kodom i podsetnike.") }
        return out
    }

    private func deadlines() -> [(Date, String)] {
        let cal = Calendar.current, now = Date(), limit = cal.date(byAdding: .day, value: 30, to: now)!
        var out: [(Date, String)] = []
        if let f = store.firm, f.taxes.contains(where: { $0.amount > 0 }) {
            for back in 0...1 {
                let m = cal.date(byAdding: .month, value: -back, to: now)!
                let due = PausalStore.taxDue(for: m)
                if !store.taxPaid(m), due <= limit { out.append((due, "Porez i doprinosi za " + m.formatted(.dateTime.month(.wide).year().locale(Locale(identifier: "sr_Latn_RS"))))) }
            }
        }
        for d in store.deadlines where d.date <= limit && !d.paid.contains(String(cal.component(.year, from: d.date))) { out.append((d.date, d.title)) }
        for p in store.parties { for c in p.contracts where c.until >= now && c.until <= limit { out.append((c.until, "Ugovor ističe: \(p.shownName)")) } }
        for d in store.unpaid() where d.dueDate >= now && d.dueDate <= limit { out.append((d.dueDate, "Rok plaćanja: \(d.number), \(d.partyName)")) }
        return out.sorted { $0.0 < $1.0 }
    }
}

struct LimitBar: View {
    let title: String
    let value: Double
    let limit: Double
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    var body: some View {
        let share = min(1, value / limit)
        let color: Color = share >= 0.9 ? .red : share >= 0.75 ? .orange : .green
        VStack(alignment: .leading, spacing: 6) {
            HStack {
                Text(t(title))
                Spacer()
                Text("\(Money.format(value, decimals: 0)) / \(Money.format(limit, decimals: 0)) din").monospacedDigit().foregroundStyle(.secondary)
            }
            .font(.callout)
            GeometryReader { g in
                ZStack(alignment: .leading) {
                    Capsule().fill(Color.primary.opacity(0.08))
                    Capsule().fill(color.gradient).frame(width: max(6, g.size.width * share))
                        .animation(reduceMotion ? nil : .spring(response: 0.5, dampingFraction: 1), value: share)
                }
            }
            .frame(height: 8)
        }
        .accessibilityElement(children: .combine)
        .accessibilityValue("\(Int(share * 100))%")
    }
}

// MARK: - Documents

struct DocumentsView: View {
    /// A document to open when the screen appears (from Pregled or from a client).
    static var open: UUID?
    @ObservedObject private var store = PausalStore.shared
    @State private var filter: DocKind?
    @State private var query = ""
    @State private var editing: UUID?

    var body: some View {
        if let id = editing, store.doc(id) != nil {
            DocEditor(id: id) { withAnimation(.easeOut(duration: 0.2)) { editing = nil } }
                .transition(.opacity)
        } else {
            list.onAppear { if let id = Self.open { Self.open = nil; editing = id } }
        }
    }

    private var shown: [PausalDoc] {
        store.docs.filter { d in
            (filter == nil || d.kind == filter) &&
            (query.isEmpty || [d.number, d.partyName, d.note].joined(separator: " ").range(of: query, options: [.caseInsensitive, .diacriticInsensitive]) != nil)
        }
    }

    private var list: some View {
        PausalScreen(title: "Fakture", subtitle: "Fakture, predračuni, avansni računi, knjižna odobrenja, ponude, otpremnice, narudžbenice i prijemnice.") {
            Menu {
                ForEach(DocKind.allCases) { k in
                    Button { create(k) } label: { Label(t(k.title), systemImage: k.symbol) }
                }
            } label: { Label(t("Novi dokument"), systemImage: "plus") }
            .menuStyle(.borderlessButton).fixedSize()
            .help(t("Nova faktura, predračun, ponuda, otpremnica…"))
        } content: {
            HStack(spacing: 10) {
                Picker(t("Vrsta"), selection: $filter) {
                    Text(t("Svi dokumenti")).tag(DocKind?.none)
                    Divider()
                    ForEach(DocKind.allCases) { k in Text(t(k.plural)).tag(DocKind?.some(k)) }
                }
                .frame(maxWidth: 260)
                TextField(t("Pretraga po broju ili kupcu"), text: $query).textFieldStyle(.roundedBorder).frame(maxWidth: 280)
                Spacer()
                Button(t("Izvoz u Excel")) {
                    let rows = shown.map { d in [d.kind.title, d.number, ContractText.date(d.issueDate), d.partyName, Money.format(d.total), d.currency, Money.format(d.paid), store.status(d).rawValue] }
                    Output.save(CSV.table([["Vrsta", "Broj", "Datum", "Kupac", "Iznos", "Valuta", "Plaćeno", "Status"]] + rows), name: "Dokumenti", type: "csv")
                }
                .buttonStyle(SoftButtonStyle()).disabled(shown.isEmpty)
            }
            if shown.isEmpty {
                Text(t(store.docs.isEmpty ? "Još nema dokumenata. Napravite prvu fakturu dugmetom „Novi dokument“." : "Nema dokumenata za ovaj izbor."))
                    .foregroundStyle(.secondary).padding(.top, 30).frame(maxWidth: .infinity)
            } else {
                Panel {
                    LazyVStack(spacing: 0) {
                        ForEach(shown) { d in
                            Button { editing = d.id } label: { DocRow(doc: d) }
                                .buttonStyle(.plain)
                            if d.id != shown.last?.id { Divider().padding(.leading, 46) }
                        }
                    }
                }
            }
        }
    }

    private func create(_ k: DocKind) {
        guard let d = store.newDoc(k) else { return }
        store.upsert(d)
        editing = d.id
    }
}

struct DocRow: View {
    let doc: PausalDoc
    @ObservedObject private var store = PausalStore.shared
    @State private var hover = false
    var body: some View {
        let st = store.status(doc)
        HStack(spacing: 12) {
            Image(systemName: doc.kind.symbol).foregroundStyle(Color.brand).frame(width: 22)
            VStack(alignment: .leading, spacing: 2) {
                Text("\(t(doc.kind.title)) \(doc.number)").fontWeight(.medium)
                Text(t(doc.partyName) + " · " + ContractText.date(doc.issueDate)).font(.caption).foregroundStyle(.secondary).lineLimit(1)
            }
            Spacer()
            if doc.sef != nil { Image(systemName: "paperplane").font(.caption).foregroundStyle(.secondary).help(t("Poslato preko eFakture")) }
            if doc.recurringMonths > 0 { Image(systemName: "repeat").font(.caption).foregroundStyle(.secondary).help(t("Ponavljajuća faktura")) }
            if doc.kind != .delivery { Text(Money.format(doc.total, doc.currency)).monospacedDigit() }
            StatusBadge(text: st.rawValue, color: st.color).frame(width: 130, alignment: .trailing)
        }
        .padding(.horizontal, 12).padding(.vertical, 9)
        .background(Color.primary.opacity(hover ? 0.05 : 0))
        .contentShape(Rectangle())
        .onHover { hover = $0 }
        .animation(.easeOut(duration: 0.2), value: hover)
    }
}

// MARK: - Document editor

struct DocEditor: View {
    let id: UUID
    let close: () -> Void
    @ObservedObject private var store = PausalStore.shared
    @EnvironmentObject var monitor: CardMonitor
    @State private var message: (String, Bool)?
    @State private var busy = false
    @State private var payment = 0.0
    @State private var paymentDate = Date()
    @State private var confirmCancel = false
    @State private var sefCheck: [String] = []
    @State private var confirmSEF = false
    /// PDF, print, mail and signing issue a draft; this holds the action until the user confirms.
    @State private var pendingOutput: (verb: String, run: () -> Void)?

    private var doc: PausalDoc { store.doc(id)! }
    private var firm: Firm? { store.data.firms.first { $0.id == doc.firmID } }
    /// Issued documents are locked; corrections go through a credit note or cancellation.
    private var locked: Bool { doc.sentAt != nil || doc.cancelled }

    private func edit(_ change: (inout PausalDoc) -> Void) {
        var d = doc
        change(&d)
        store.upsert(d)
    }
    private func bind<V>(_ kp: WritableKeyPath<PausalDoc, V>) -> Binding<V> {
        Binding(get: { doc[keyPath: kp] }, set: { v in edit { $0[keyPath: kp] = v } })
    }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 18) {
                Button { close() } label: { Label(t("Svi dokumenti"), systemImage: "chevron.left") }
                    .buttonStyle(.plain).foregroundStyle(Color.brand)
                header
                actions
                if let (m, ok) = message {
                    Label(t(m), systemImage: ok ? "checkmark.circle.fill" : "exclamationmark.triangle.fill")
                        .foregroundStyle(ok ? .green : .orange).fixedSize(horizontal: false, vertical: true)
                }
                partyPanel
                datesPanel
                linesPanel
                if doc.kind == .invoice { advancesPanel }
                notePanel
                attachmentsPanel
                if doc.kind.payable && doc.sentAt != nil { paymentsPanel }
                if doc.kind == .invoice { recurringPanel }
                if let s = doc.sef { sefPanel(s) }
            }
            .padding(28).frame(maxWidth: 960, alignment: .leading).frame(maxWidth: .infinity)
        }
        .task { if doc.currency != "RSD" && doc.rate <= 0 { await fetchRate() } }
        .confirmationDialog(t("Stornirati dokument \(doc.number)?"), isPresented: $confirmCancel) {
            Button(t("Storniraj"), role: .destructive) { Task { await cancelDoc() } }
        } message: {
            Text(t(doc.sef != nil ? "Dokument se stornira i u eFakturi. Broj ostaje zauzet, a iznos se ne računa u KPO." : "Broj ostaje zauzet, a iznos se ne računa u KPO. Ovo ne može da se vrati."))
        }
        .confirmationDialog(t("\(pendingOutput?.verb ?? "") izdaje dokument \(doc.number)."),
                            isPresented: Binding(get: { pendingOutput != nil }, set: { if !$0 { pendingOutput = nil } })) {
            Button(t("Izdaj i nastavi")) { let run = pendingOutput?.run; pendingOutput = nil; run?() }
        } message: {
            Text(t("Posle izdavanja dokument ne može da se menja ni da se obriše\(doc.kind.income ? ", a upisuje se u KPO knjigu" : ""). Ispravka ide knjižnim odobrenjem ili storniranjem."))
        }
        .confirmationDialog(t("Poslati \(doc.number) u eFakturu?"), isPresented: $confirmSEF) {
            Button(t("Pošalji u eFakturu")) { Task { await sendSEF() } }
        } message: {
            Text(t((firm?.sefDemo == true ? "Demo okruženje. " : "") + "Posle slanja dokument više ne može da se menja; ispravka ide preko otkazivanja ili knjižnog odobrenja."))
        }
    }

    private var header: some View {
        HStack(alignment: .firstTextBaseline, spacing: 12) {
            Image(systemName: doc.kind.symbol).font(.title2).foregroundStyle(Color.brand)
            Text(t(doc.kind.title)).font(.system(size: 26, weight: .semibold)).tracking(-0.3)
            TextField(t("Broj"), text: bind(\.number)).textFieldStyle(.roundedBorder).font(.title3.monospacedDigit()).frame(width: 160)
                .disabled(locked).help(t("Broj se dodeljuje sam, po godini. Možete ga promeniti dok dokument nije izdat."))
            let st = store.status(doc)
            StatusBadge(text: st.rawValue, color: st.color)
            Spacer()
            if doc.kind != .delivery {
                Text(Money.format(doc.kind.payable ? store.payable(doc) : doc.total, doc.currency)).font(.title2.weight(.semibold)).monospacedDigit()
            }
        }
    }

    // MARK: Actions

    private var actions: some View {
        HStack(spacing: 8) {
            if !locked {
                Button(t("Izdaj")) { issue() }.buttonStyle(SoftButtonStyle(prominent: true))
                    .help(t("Zaključava dokument i upisuje ga u KPO knjigu (fakture). Posle toga se ne menja; ispravka ide knjižnim odobrenjem ili storniranjem."))
            }
            Button(t("PDF")) { output("Čuvanje PDF-a", savePDF) }.buttonStyle(SoftButtonStyle()).help(t("Čuva dokument kao PDF."))
            Button(t("Štampaj")) { output("Štampa", printDoc) }.buttonStyle(SoftButtonStyle())
            Button(t("Pošalji mejlom")) { output("Slanje mejlom", mail) }.buttonStyle(SoftButtonStyle())
                .help(t("Otvara novu poruku u programu Mail, sa PDF-om u prilogu."))
            Menu {
                Button(t("Potpiši ličnom kartom")) { output("Potpis", sign) }
                if doc.kind == .invoice || doc.kind == .advance || doc.kind == .credit {
                    Button(t("Pošalji u eFakturu (SEF)…")) { prepareSEF() }.disabled(doc.sef != nil || doc.cancelled)
                }
                Divider()
                ForEach(conversions, id: \.self) { k in
                    Button(t("Napravi: \(k.title)")) { convert(k) }
                }
                if doc.kind.payable, store.status(doc) == .overdue || store.status(doc) == .sent || store.status(doc) == .partly {
                    Button(t("Pošalji opomenu…")) { remind() }
                }
                Button(t("Napravi kopiju")) { duplicate() }
                Divider()
                if locked && !doc.cancelled { Button(t("Storniraj…"), role: .destructive) { confirmCancel = true } }
                if !locked { Button(t("Obriši nacrt"), role: .destructive) { store.delete(doc: doc); close() } }
                // Before 2.43.5 PDF, print, mail and signing issued a draft without any check, so an empty document
                // could get stuck as issued; such a document (no item text, zero amount, not in eFaktura) may be deleted
                if locked, !doc.cancelled, doc.sef == nil, doc.total == 0,
                   doc.lines.allSatisfy({ $0.name.trimmingCharacters(in: .whitespaces).isEmpty }) {
                    Button(t("Obriši prazan dokument"), role: .destructive) { store.delete(doc: doc); close() }
                }
            } label: { Label(t("Još"), systemImage: "ellipsis.circle") }
            .menuStyle(.borderlessButton).fixedSize()
            if busy { ProgressView().controlSize(.small) }
        }
    }

    private var conversions: [DocKind] {
        switch doc.kind {
        case .offer, .proforma: [.invoice, .advance]
        case .invoice: [.delivery, .credit]
        case .advance: [.invoice]
        case .order: [.receipt]
        default: []
        }
    }

    /// Why the draft cannot be issued yet; nil when it can. "Izdaj" and every output that issues use it.
    private func issueProblem() -> String? {
        if let f = firm, case let missing = FirstSteps.firmProblems(f), !missing.isEmpty {
            return "Pre izdavanja upišite podatke firme (deo Firma): " + missing.joined(separator: ", ") + "."
        }
        if doc.party == nil && !doc.kind.supplierSide && doc.kind != .receipt { return "Izaberite kupca pre izdavanja." }
        if doc.lines.isEmpty { return "Dodajte bar jednu stavku." }
        if doc.lines.contains(where: { $0.name.trimmingCharacters(in: .whitespaces).isEmpty }) { return "Svaka stavka mora imati opis." }
        if doc.kind != .delivery && doc.total == 0 { return "Upišite cenu bar jednoj stavci." }
        if doc.currency != "RSD" && doc.rate <= 0 { return "Upišite kurs ili ga preuzmite dugmetom „Srednji kurs NBS“." }
        return nil
    }

    /// An issued document goes out at once; a draft is checked, then issued only after confirmation.
    private func output(_ verb: String, _ run: @escaping () -> Void) {
        if locked { run(); return }
        if let p = issueProblem() { message = (p, false); return }
        message = nil
        pendingOutput = (verb, run)
    }

    private func issue() {
        if let p = issueProblem() { message = (p, false); return }
        edit { $0.sentAt = Date() }
        message = ("Dokument je izdat\(doc.kind.income ? " i upisan u KPO knjigu" : "").", true)
    }

    private func markIssued() { if doc.sentAt == nil { edit { $0.sentAt = Date() } } }

    private func savePDF() {
        guard let data = PausalPDF.render(doc, store: store) else { return }
        if Output.save(data, name: "\(doc.kind.title) \(doc.number)".replacingOccurrences(of: "/", with: "-"), type: "pdf") != nil { markIssued() }
    }

    private func printDoc() {
        guard let data = PausalPDF.render(doc, store: store) else { return }
        Output.print(pdf: data)
        markIssued()
    }

    private func mail() {
        guard let url = PausalPDF.file(doc, store: store) else { return }
        let english = doc.language == .english
        let body = english
            ? "Hello,\n\nplease find attached \(doc.kind.english.lowercased()) \(doc.number).\n\nKind regards,\n\(firm?.owner ?? "")"
            : "Poštovani,\n\nu prilogu je \(doc.kind.title.lowercased()) \(doc.number).\n\nSrdačan pozdrav,\n\(firm?.owner ?? "")"
        if Mail.compose(to: doc.party?.email ?? "", subject: "\(english ? doc.kind.english : doc.kind.title) \(doc.number)", body: body, files: [url] + store.attachments(id)) {
            markIssued()
        } else { message = ("Program Mail nije podešen. Sačuvajte PDF i pošaljite ga iz svog programa za poštu.", false) }
    }

    private func remind() {
        guard let url = PausalPDF.file(doc, store: store) else { return }
        let left = store.payable(doc) - doc.paid
        let body = "Poštovani,\n\npodsećamo da \(doc.kind.title.lowercased()) \(doc.number) od \(ContractText.date(doc.issueDate)), sa rokom plaćanja \(ContractText.date(doc.dueDate)), nije plaćena. Preostali iznos je \(Money.format(left, doc.currency)).\n\nUplatu možete izvršiti na račun \(firm?.account ?? ""), sa pozivom na broj \(doc.number). Ako ste već platili, zanemarite ovu poruku.\n\nSrdačan pozdrav,\n\(firm?.owner ?? "")"
        if Mail.compose(to: doc.party?.email ?? "", subject: "Podsetnik: \(doc.kind.title.lowercased()) \(doc.number)", body: body, files: [url]) {
            edit { $0.reminded = Date() }
        }
    }

    private func sign() {
        guard let url = PausalPDF.file(doc, store: store) else { return }
        markIssued()
        SignPDFView.pending = [url]
        monitor.route = .sign
    }

    private func convert(_ k: DocKind) {
        guard let d = store.convert(doc, to: k) else { return }
        store.upsert(d)
        DocumentsView.open = d.id
        close()
    }

    private func duplicate() {
        guard var d = store.newDoc(doc.kind, party: doc.party) else { return }
        d.lines = doc.lines.map { var l = $0; l.id = UUID(); return l }
        d.currency = doc.currency; d.rate = doc.rate; d.language = doc.language; d.note = doc.note; d.contractNumber = doc.contractNumber
        store.upsert(d)
        DocumentsView.open = d.id
        close()
    }

    private func cancelDoc() async {
        if let s = doc.sef, let sid = s.salesInvoiceID, let f = firm, let key = PausalSecrets.apiKey(f.id) {
            busy = true; defer { busy = false }
            let c = SEFClient(key: key, demo: f.sefDemo)
            do {
                // Not yet accepted: cancel; accepted: storno
                if s.status == "Approved" { try await c.storno(sid, number: doc.number, comment: "Storno") }
                else { try await c.cancel(sid, comment: "Otkazano") }
            } catch { message = (error.localizedDescription, false); return }
            edit { $0.sef?.status = s.status == "Approved" ? "Storno" : "Cancelled" }
        }
        edit { $0.cancelled = true; $0.recurringMonths = 0 }
        message = ("Dokument je storniran.", true)
    }

    private func prepareSEF() {
        guard let f = firm else { return }
        guard PausalSecrets.apiKey(f.id) != nil else { message = ("Upišite API ključ za eFakturu u delu eFaktura.", false); return }
        sefCheck = UBL.problems(doc, firm: f, store: store)
        if sefCheck.isEmpty { confirmSEF = true } else { message = ("Pre slanja ispravite: " + sefCheck.joined(separator: " "), false) }
    }

    private func sendSEF() async {
        guard let f = firm, let key = PausalSecrets.apiKey(f.id) else { return }
        busy = true; defer { busy = false }
        let c = SEFClient(key: key, demo: f.sefDemo)
        do {
            if let p = doc.party, !(try await c.registered(pib: p.pib, mb: p.mb, jbkjs: p.jbkjs)) {
                message = ("Kupac nije korisnik eFakture. Pošaljite mu PDF mejlom.", false); return
            }
            let ex = try await c.smallBusinessExemption()
            let request = UUID().uuidString
            let xml = UBL.build(doc, firm: f, store: store, exemption: ex)
            let sid = try await c.send(ubl: xml, requestID: request)
            edit { $0.sef = SefState(salesInvoiceID: sid, requestID: request, status: "Sent"); if $0.sentAt == nil { $0.sentAt = Date() } }
            message = ("Poslato u eFakturu (broj u SEF-u \(sid)). Status se proverava sam svakih 30 minuta.", true)
        } catch { message = (error.localizedDescription, false) }
    }

    // MARK: Panels

    private func panel<C: View>(_ title: String, @ViewBuilder _ c: () -> C) -> some View {
        VStack(alignment: .leading, spacing: 8) {
            Text(t(title)).font(.headline)
            Panel { VStack(alignment: .leading, spacing: 10) { c() }.padding(14) }
        }
    }

    private var partyPanel: some View {
        panel(doc.kind.supplierSide ? "Dobavljač" : "Kupac") {
            HStack(spacing: 10) {
                Picker(t(doc.kind.supplierSide ? "Dobavljač" : "Kupac"), selection: Binding(get: { doc.party?.id }, set: { id in
                    let p = store.party(id)
                    edit { d in
                        d.party = p
                        if let p, p.currency != d.currency, d.lines.allSatisfy({ $0.price == 0 }) { d.currency = p.currency; d.language = p.foreign ? .english : .serbian }
                    }
                    if let p, p.currency != "RSD" { Task { await fetchRate() } }
                })) {
                    Text(t("Izaberite…")).tag(UUID?.none)
                    ForEach(store.parties.filter { doc.kind.supplierSide ? $0.supplier : !$0.supplier || true }) { p in Text(t(p.shownName)).tag(UUID?.some(p.id)) }
                }
                .frame(maxWidth: 360).disabled(locked)
                if !locked, let card = monitor.current, card.kind != .medical, card.kind != .vehicle {
                    Button(t("Sa lične karte")) {
                        let p = PartiesView.person(from: card, firm: doc.firmID)
                        store.upsert(p)
                        edit { $0.party = p }
                    }
                    .buttonStyle(SoftButtonStyle()).help(t("Kupac fizičko lice: ime i adresa sa kartice u čitaču. JMBG se ne upisuje na fakturu."))
                }
                Spacer()
            }
            if let p = doc.party {
                Text(t([p.addressLine, p.pib.isEmpty ? "" : "PIB \(p.pib)", p.email].filter { !$0.isEmpty }.joined(separator: " · ")))
                    .font(.callout).foregroundStyle(.secondary)
            }
        }
    }

    private var datesPanel: some View {
        panel("Datumi i valuta") {
            Grid(alignment: .leading, horizontalSpacing: 12, verticalSpacing: 10) {
                FormRow(label: "Datum izdavanja") { DatePicker("", selection: bind(\.issueDate), displayedComponents: .date).labelsHidden().disabled(locked) }
                if doc.kind.income || doc.kind == .delivery {
                    FormRow(label: doc.kind == .advance ? "Datum uplate avansa" : "Datum prometa") {
                        DatePicker("", selection: bind(\.tradeDate), displayedComponents: .date).labelsHidden().disabled(locked)
                    }
                }
                if doc.kind.payable || doc.kind == .offer {
                    FormRow(label: doc.kind == .offer ? "Važi do" : "Rok plaćanja") { DatePicker("", selection: bind(\.dueDate), displayedComponents: .date).labelsHidden().disabled(locked) }
                }
                FormRow(label: "Mesto izdavanja") { TextField("", text: bind(\.place)).textFieldStyle(.roundedBorder).frame(width: 220).disabled(locked) }
                FormRow(label: "Broj ugovora") {
                    TextField(t("za javni sektor obavezno"), text: bind(\.contractNumber)).textFieldStyle(.roundedBorder).frame(width: 220).disabled(locked)
                }
                FormRow(label: "Valuta") {
                    HStack(spacing: 8) {
                        Picker("", selection: Binding(get: { doc.currency }, set: { c in edit { $0.currency = c; if c == "RSD" { $0.rate = 1 } }; if c != "RSD" { Task { await fetchRate() } } })) {
                            ForEach(["RSD", "EUR", "USD", "CHF", "GBP"], id: \.self) { Text($0).tag($0) }
                        }
                        .labelsHidden().frame(width: 90).disabled(locked)
                        if doc.currency != "RSD" {
                            Text(t("kurs")).foregroundStyle(.secondary)
                            AmountField(title: "kurs", value: bind(\.rate), width: 100).disabled(locked)
                            Button(t("Srednji kurs NBS")) { Task { await fetchRate() } }.buttonStyle(SoftButtonStyle()).disabled(locked)
                                .help(t("Srednji kurs NBS na datum prometa. Za KPO se iznos preračunava u dinare po ovom kursu."))
                        }
                    }
                }
                FormRow(label: "Jezik") {
                    Picker("", selection: bind(\.language)) { ForEach(DocLanguage.allCases, id: \.self) { Text(t($0.title)).tag($0) } }
                        .labelsHidden().pickerStyle(.segmented).frame(width: 200)
                }
            }
        }
    }

    private func fetchRate() async {
        if let r = await ExchangeRate.middle(doc.currency, on: doc.tradeDate) { edit { $0.rate = r } }
        else { message = ("Kurs nije preuzet (nema interneta?). Upišite ga ručno.", false) }
    }

    private var linesPanel: some View {
        panel("Stavke") {
            HStack(spacing: 6) {
                Text(t("Opis")).frame(maxWidth: .infinity, alignment: .leading)
                Text(t("Jed.")).frame(width: 60, alignment: .leading)
                Text(t("Kol.")).frame(width: 70, alignment: .trailing)
                if doc.kind != .delivery {
                    Text(t("Cena")).frame(width: 100, alignment: .trailing)
                    Text(t("Rabat %")).frame(width: 60, alignment: .trailing)
                    Text(t("Iznos")).frame(width: 100, alignment: .trailing)
                }
                Color.clear.frame(width: 50)
            }
            .font(.caption).foregroundStyle(.secondary)
            ForEach(doc.lines) { l in LineRow(docID: id, lineID: l.id, locked: locked, prices: doc.kind != .delivery) }
            if !locked {
                HStack {
                    Button { edit { $0.lines.append(DocLine()) } } label: { Label(t("Dodaj stavku"), systemImage: "plus") }
                        .buttonStyle(SoftButtonStyle())
                    if !store.products.isEmpty {
                        Menu {
                            ForEach(store.products) { p in
                                Button(t(p.name) + " · " + Money.format(p.price, p.currency)) {
                                    edit { d in
                                        d.lines.removeAll { $0.name.isEmpty && $0.price == 0 }
                                        d.lines.append(DocLine(productID: p.id, name: p.name, unit: p.unit, qty: 1, price: p.price, kind: p.kind))
                                    }
                                }
                            }
                        } label: { Label(t("Iz magacina"), systemImage: "shippingbox") }
                        .menuStyle(.borderlessButton).fixedSize()
                    }
                    let open = store.activities.filter { $0.invoiceID == nil && $0.partyID == doc.party?.id && doc.party != nil }
                    if doc.kind == .invoice && !open.isEmpty {
                        Button(t("Dodaj sate rada (\(open.count))")) {
                            edit { d in
                                d.lines.removeAll { $0.name.isEmpty && $0.price == 0 }
                                for a in open { d.lines.append(DocLine(name: "\(a.text) (\(ContractText.date(a.date)))", unit: "sat", qty: a.hours, price: a.rate)) }
                            }
                            for var a in open { a.invoiceID = id; store.upsert(a) }
                        }
                        .buttonStyle(SoftButtonStyle()).help(t("Neplaćeni sati rada za ovog kupca postaju stavke fakture."))
                    }
                    Spacer()
                }
            }
        }
    }

    @ViewBuilder private var advancesPanel: some View {
        let open = store.openAdvances(for: doc.party, excluding: doc)
        if !open.isEmpty || !doc.advanceIDs.isEmpty {
            panel("Avansi") {
                Text(t("Plaćeni avansni računi ovog kupca. Označeni se odbijaju od iznosa za uplatu.")).font(.callout).foregroundStyle(.secondary)
                ForEach(open + doc.advanceIDs.compactMap { id in open.contains { $0.id == id } ? nil : store.doc(id) }) { a in
                    Toggle(isOn: Binding(get: { doc.advanceIDs.contains(a.id) }, set: { on in
                        edit { d in if on { d.advanceIDs.append(a.id) } else { d.advanceIDs.removeAll { $0 == a.id } } }
                    })) { Text("\(a.number) · \(Money.format(a.total, a.currency))") }
                    .disabled(locked)
                }
            }
        }
    }

    private var notePanel: some View {
        panel("Napomena") {
            TextEditor(text: bind(\.note)).font(.body).frame(minHeight: 60).scrollContentBackground(.hidden)
                .disabled(locked)
            Text(t("Na fakturi uvek piše da PDV nije obračunat jer obveznik nije u sistemu PDV-a (član 33).")).font(.caption).foregroundStyle(.secondary)
        }
    }

    private var attachmentsPanel: some View {
        panel("Prilozi") {
            let files = store.attachments(id)
            if files.isEmpty { Text(t("Specifikacija, ugovor ili izveštaj koji ide uz dokument. Šalje se u istom mejlu.")).font(.callout).foregroundStyle(.secondary) }
            ForEach(files, id: \.self) { u in
                HStack {
                    Image(systemName: "paperclip").foregroundStyle(.secondary)
                    Button(u.lastPathComponent) { NSWorkspace.shared.open(u) }.buttonStyle(.plain)
                    Spacer()
                    Button { store.detach(u.lastPathComponent, from: id) } label: { Image(systemName: "minus.circle") }
                        .buttonStyle(.plain).foregroundStyle(.secondary).help(t("Ukloni prilog"))
                }
            }
            Button {
                let p = NSOpenPanel(); p.allowsMultipleSelection = true
                if p.runModal() == .OK { for u in p.urls { store.attach(u, to: id) } }
            } label: { Label(t("Dodaj prilog"), systemImage: "paperclip") }
            .buttonStyle(SoftButtonStyle())
        }
    }

    private var paymentsPanel: some View {
        panel("Uplate") {
            ForEach(doc.payments) { p in
                HStack {
                    Text(ContractText.date(p.date)).monospacedDigit()
                    Spacer()
                    Text(Money.format(p.amount, doc.currency)).monospacedDigit()
                    Button { edit { $0.payments.removeAll { $0.id == p.id } } } label: { Image(systemName: "minus.circle") }
                        .buttonStyle(.plain).foregroundStyle(.secondary).help(t("Ukloni uplatu"))
                }
            }
            HStack(spacing: 8) {
                DatePicker("", selection: $paymentDate, displayedComponents: .date).labelsHidden()
                AmountField(title: "iznos", value: $payment, width: 120)
                Button(t("Evidentiraj uplatu")) {
                    let left = store.payable(doc) - doc.paid
                    let amount = payment > 0 ? payment : left
                    guard amount > 0 else { return }
                    edit { $0.payments.append(Payment(date: paymentDate, amount: amount)) }
                    payment = 0
                }
                .buttonStyle(SoftButtonStyle(prominent: true))
                .help(t("Bez iznosa se evidentira ceo preostali iznos."))
                Spacer()
                Text(t("Preostalo: ") + Money.format(max(0, store.payable(doc) - doc.paid), doc.currency)).monospacedDigit().foregroundStyle(.secondary)
            }
        }
    }

    private var recurringPanel: some View {
        panel("Ponavljanje") {
            HStack(spacing: 10) {
                Picker(t("Ponovi"), selection: Binding(get: { doc.recurringMonths }, set: { m in
                    edit { d in
                        d.recurringMonths = m
                        d.nextRecurring = m == 0 ? nil : Calendar.current.date(byAdding: .month, value: m, to: d.issueDate)
                    }
                })) {
                    Text(t("Ne ponavlja se")).tag(0)
                    Text(t("Svakog meseca")).tag(1)
                    Text(t("Svaka 3 meseca")).tag(3)
                    Text(t("Svakih 6 meseci")).tag(6)
                    Text(t("Svake godine")).tag(12)
                }
                .frame(maxWidth: 300)
                if let n = doc.nextRecurring { Text(t("Sledeći nacrt: \(ContractText.date(n))")).foregroundStyle(.secondary) }
            }
            Text(t("Na taj dan aplikacija pravi nacrt nove fakture sa istim stavkama i javlja vam obaveštenjem.")).font(.caption).foregroundStyle(.secondary)
        }
    }

    private func sefPanel(_ s: SefState) -> some View {
        panel("eFaktura") {
            HStack {
                Text(t("Status u SEF-u:"))
                StatusBadge(text: SEFClient.statusTitle(s.status), color: s.status == "Rejected" ? .red : s.status == "Approved" ? .green : .blue)
                Spacer()
                Text(t("Poslato \(CSV.time(s.sent))")).font(.caption).foregroundStyle(.secondary)
            }
            if !s.comment.isEmpty { Text(t("Komentar kupca: ") + s.comment).font(.callout) }
        }
    }
}

/// One line of a document; edits go straight to the store.
struct LineRow: View {
    let docID: UUID
    let lineID: UUID
    let locked: Bool
    let prices: Bool
    @ObservedObject private var store = PausalStore.shared

    private var line: DocLine? { store.doc(docID)?.lines.first { $0.id == lineID } }
    private func bind<V>(_ kp: WritableKeyPath<DocLine, V>, _ fallback: V) -> Binding<V> {
        Binding(get: { line?[keyPath: kp] ?? fallback }, set: { v in
            guard var d = store.doc(docID), let i = d.lines.firstIndex(where: { $0.id == lineID }) else { return }
            d.lines[i][keyPath: kp] = v
            store.upsert(d)
        })
    }

    var body: some View {
        if let l = line {
            HStack(spacing: 6) {
                TextField(t("Opis usluge ili proizvoda"), text: bind(\.name, "")).textFieldStyle(.roundedBorder)
                TextField("", text: bind(\.unit, "kom")).textFieldStyle(.roundedBorder).frame(width: 60)
                AmountField(title: "kol.", value: bind(\.qty, 1), width: 70)
                if prices {
                    AmountField(title: "cena", value: bind(\.price, 0), width: 100)
                    AmountField(title: "%", value: bind(\.discount, 0), width: 60)
                    Text(Money.format(l.amount)).monospacedDigit().frame(width: 100, alignment: .trailing)
                }
                Menu {
                    Picker(t("Vrsta (za KPO)"), selection: bind(\.kind, .service)) {
                        ForEach(ItemKind.allCases, id: \.self) { Text(t($0.title)).tag($0) }
                    }
                    Button(t("Ukloni stavku"), role: .destructive) {
                        guard var d = store.doc(docID) else { return }
                        d.lines.removeAll { $0.id == lineID }
                        store.upsert(d)
                    }
                } label: { Image(systemName: l.kind == .goods ? "shippingbox" : "wrench.and.screwdriver") }
                .menuStyle(.borderlessButton).frame(width: 44)
                .help(t(l.kind == .goods ? "Proizvod (KPO kolona proizvoda)" : "Usluga (KPO kolona usluga)"))
            }
            .disabled(locked)
        }
    }
}
