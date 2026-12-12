import SwiftUI
import UserNotifications

// Tools for the owner of an oružni list: deadlines with reminders, what the law asks for these
// weapons, the calibres for buying ammunition and step-by-step guides. Rules and article numbers
// are from the Zakon o oružju i municiji ("Sl. glasnik RS" 63/2026), applied from 18.04.2027
// (text checked 12.12.2026, see TODO-ORUZNI-LIST.md).

// MARK: - Weapons on a card

struct Weapon: Hashable {
    let title, type, purpose, category, make, model, caliber, serial: String

    /// "ZASTAVA ZP-91, 12 / 12, fabrički broj A123456"
    var line: String {
        [[make, model].filter { !$0.isEmpty }.joined(separator: " "), type, category.isEmpty ? "" : "kategorija \(category)",
         caliber.isEmpty ? "" : "kalibar \(caliber)", serial.isEmpty ? "" : "fabrički broj \(serial)"]
            .filter { !$0.isEmpty }.joined(separator: ", ")
    }
}

extension WeaponCard {
    /// The day the new law starts to apply, and the end of its three-month transitional deadlines (čl. 120, 124).
    static let newLaw = DateComponents(calendar: .current, year: 2027, month: 4, day: 18).date!
    static let transitionEnd = DateComponents(calendar: .current, year: 2027, month: 7, day: 18).date!

    static func items(_ doc: CardDocument) -> [Weapon] {
        doc.groups.filter { $0.title.hasPrefix("Oružje") }.map { g in
            let f = { (l: String) in g.fields.first { $0.label == l }?.value ?? "" }
            return Weapon(title: String(g.title.drop { $0 != ":" }.dropFirst()).trimmingCharacters(in: .whitespaces),
                          type: f("Vrsta"), purpose: f("Namena"), category: f("Kategorija"), make: f("Marka"),
                          model: f("Model"), caliber: f("Kalibar"), serial: f("Fabrički broj"))
        }
    }

    /// Each registered calibre once, with the weapons that use it ("12 / 12" counts as 12).
    static func calibers(_ doc: CardDocument) -> [(caliber: String, weapons: [String])] {
        var out: [(caliber: String, weapons: [String])] = []
        for w in items(doc) {
            for c in Set(w.caliber.components(separatedBy: " / ").map { $0.trimmingCharacters(in: .whitespaces) }.filter { !$0.isEmpty }).sorted() {
                let name = w.title.isEmpty ? w.type : w.title
                if let i = out.firstIndex(where: { $0.caliber == c }) { out[i].weapons.append(name) } else { out.append((c, [name])) }
            }
        }
        return out
    }

    /// The weapon list as plain text, for a loss report, insurance or the hunting club.
    static func listText(_ doc: CardDocument) -> String {
        var lines = ["Oružni list broj \(doc.value("Broj oružnog lista")), izdaje \(doc.value("Dokument izdaje")), vlasnik \(doc.fullName)"]
        for (i, w) in items(doc).enumerated() { lines.append("\(i + 1). \(w.line)") }
        return lines.joined(separator: "\n")
    }

    static func has(_ doc: CardDocument, purpose words: [String]) -> Bool {
        items(doc).contains { w in words.contains { Script.plain(w.purpose).contains($0) } }
    }
    static func personalSafety(_ doc: CardDocument) -> Bool { has(doc, purpose: ["BEZBED", "LICN"]) }
    static func sport(_ doc: CardDocument) -> Bool { has(doc, purpose: ["SPORT"]) }
}

// MARK: - What the law asks for these weapons

enum WeaponAdvice {
    struct Note: Hashable { let text: String; var warn = false }

    /// Notes for this oružni list. `idCard`: the owner's ID card from the read list, to compare the address.
    static func notes(_ doc: CardDocument, idCard: CardDocument? = nil, today: Date = Date()) -> [Note] {
        var out: [Note] = []
        let items = WeaponCard.items(doc)
        if let days = doc.daysLeft {
            out.append(days < 0
                ? Note(text: "Rok na oružnom listu (\(doc.expiry)) je prošao. Obratite se policijskoj upravi za novu ispravu.", warn: true)
                : Note(text: "Isprave izdate po ranijem zakonu važe do datuma na njima i posle 18.04.2027. (čl. 112). Ovaj oružni list važi do \(doc.expiry)"))
        }
        if let mismatch = addressMismatch(doc, idCard: idCard) {
            out.append(Note(text: "Adresa na oružnom listu (\(mismatch.gun)) nije ista kao na ličnoj karti (\(mismatch.id)). Ako ste se preselili, oružni list odnesite u policiju najkasnije 15 dana od prijave nove adrese (čl. 23).", warn: true))
        }
        if items.count >= 5 {
            out.append(Note(text: "Na oružnom listu je \(items.count) komada oružja: zakon traži da se čuvaju zaključana u sefu, kasi ili ormanu od metala (čl. 43).", warn: true))
        } else {
            let b = items.contains { $0.category.uppercased().hasPrefix("B") }
            out.append(Note(text: (b ? "Oružje kategorije B čuvajte zaključano u sefu, kasi ili ormanu od čvrstog materijala. " : "Oružje čuvajte zaključano, na adresi prebivališta. ")
                + "Kada na istoj adresi vi i ukućani zajedno imate 5 ili više komada, potreban je sef, kasa ili orman od metala (čl. 43)."))
        }
        out.append(Note(text: "Municiju čuvajte zaključanu i odvojeno od oružja (čl. 37)."))
        if WeaponCard.personalSafety(doc) {
            out.append(Note(text: "Za oružje za ličnu bezbednost smete da držite najviše 100 metaka. Municiju kupujete uz odobrenje policije, koje se izdaje jednom godišnje i važi 12 meseci (čl. 36, 37)."))
            if today < WeaponCard.transitionEnd {
                out.append(Note(text: "Ako sada imate više od 100 metaka za oružje za ličnu bezbednost, višak predajte policiji ili prodajte prodavnici oružja do 18.07.2027. (čl. 120).", warn: true))
            }
        }
        if items.contains(where: { !Script.plain($0.purpose).contains("BEZBED") && !Script.plain($0.purpose).contains("LICN") }) {
            out.append(Note(text: "Municiju za lovačko i sportsko oružje kupujete uz oružni list, samo za kalibre upisane na njemu (čl. 36)."))
        }
        if WeaponCard.sport(doc) {
            out.append(Note(text: "Sportsko oružje: na svake dve godine, najkasnije do 31. januara, predajete bilten takmičenja (kratko oružje) ili potvrdu o aktivnom članstvu u klubu (dugo oružje) (čl. 49)."))
        }
        return out
    }

    /// The street on the licence is missing from the ID card's address: (licence address, ID card address).
    static func addressMismatch(_ doc: CardDocument, idCard: CardDocument?) -> (gun: String, id: String)? {
        guard let idCard, idCard.kind == .id, idCard.personalNumber == doc.personalNumber else { return nil }
        let gun = doc.value("Adresa"), id = idCard.field("Prebivalište")
        guard let street = gun.components(separatedBy: ", ").last, !street.isEmpty, !id.isEmpty else { return nil }
        let words = Script.plain(street).split(whereSeparator: { !$0.isLetter }).filter { $0.count > 1 }
        guard !words.isEmpty else { return nil }
        let other = Script.plain(id)
        return words.allSatisfy { other.contains($0) } ? nil : (gun, id)
    }
}

extension Script {
    /// Upper-case Latin without diacritics, for comparing card texts in either script ("Лична" and "LIČNA" match).
    static func plain(_ s: String) -> String {
        // Serbian transliteration first: the generic ICU one turns Љ/Њ/Џ into single letters
        (Script.latin(s).applyingTransform(.toLatin, reverse: false) ?? s)
            .folding(options: [.diacriticInsensitive, .caseInsensitive], locale: nil).uppercased()
            .replacingOccurrences(of: "Đ", with: "DJ")
    }
}

// MARK: - Deadlines with reminders

/// Dates that are not on the chip: the medical certificate, the carrying permit, the ammunition approval
/// and the sport shooters' proof. Typed once per oružni list; macOS reminds also with the app closed.
@MainActor
final class WeaponDeadlines: ObservableObject {
    static let shared = WeaponDeadlines()
    private static let key = "weaponDeadlines"

    enum Kind: String, CaseIterable {
        case licence, medical, carry, ammo, sport

        var name: String {
            switch self {
            case .licence: "Oružni list"
            case .medical: "Lekarsko uverenje za oružje"
            case .carry: "Dozvola za nošenje oružja"
            case .ammo: "Odobrenje za nabavku municije"
            case .sport: "Dokaz o sportskoj aktivnosti"
            }
        }
        var label: String {
            switch self {
            case .licence: "Oružni list važi do"
            case .medical: "Lekarsko uverenje važi do"
            case .carry: "Dozvola za nošenje važi do"
            case .ammo: "Odobrenje za municiju važi do"
            case .sport: "Dokaz predati do"
            }
        }
        var question: String {
            switch self {
            case .licence: "Oružni list važi do datuma sa kartice. Sačuvajte ga, a macOS vas podseća 90 i 30 dana ranije, da na vreme zatražite novu ispravu."
            case .medical: "Do kada važi lekarsko uverenje? Datum piše na uverenju iz ovlašćene zdravstvene ustanove (važi do 5 godina)."
            case .carry: "Do kada važi dozvola za nošenje oružja? Izdaje se na 5 godina (čl. 46)."
            case .ammo: "Do kada važi odobrenje za nabavku municije? Važi 12 meseci od izdavanja (čl. 36)."
            case .sport: "Kada ističe rok za bilten ili potvrdu o članstvu? Predaje se na svake dve godine, do 31. januara (čl. 49)."
            }
        }
        /// Days before the date when macOS reminds. The medical certificate is due 15 days before it expires (čl. 49).
        var days: [Int] {
            switch self {
            case .licence: [90, 30, 0]
            case .medical: [75, 45, 15]
            case .carry: [60, 30, 0]
            case .ammo: [30, 0]
            case .sport: [30, 7, 0]
            }
        }
        func message(_ until: Date) -> String {
            switch self {
            case .licence: "Zahtev za novu ispravu podnesite u policijskoj upravi pre isteka. Isprave po ranijem zakonu važe do datuma na njima (čl. 112)."
            case .medical: "Novo lekarsko uverenje, ne starije od mesec dana, predajte u policiji najkasnije do \(ContractText.date(WeaponDeadlines.due(.medical, until))) (15 dana pre isteka starog, čl. 49)."
            case .carry: "Zahtev za novu dozvolu podnesite na vreme u policijskoj upravi."
            case .ammo: "Neiskorišćeno odobrenje se vraća policiji (čl. 36)."
            case .sport: "Bilten takmičenja ili potvrdu o aktivnom članstvu predajte u policiji (čl. 49)."
            }
        }
        /// The first date picked when nothing is saved.
        func suggestion(_ doc: CardDocument, today: Date = Date()) -> Date {
            let cal = Calendar.current
            switch self {
            case .licence:
                let f = DateFormatter(); f.dateFormat = "dd.MM.yyyy."
                return f.date(from: doc.expiry) ?? cal.date(byAdding: .year, value: 5, to: today)!
            case .medical:
                // tag 1680 is probably this date; offered, never saved by itself
                let f = DateFormatter(); f.dateFormat = "dd.MM.yyyy."
                let hint = doc.value("Rok sa spiska oružja").components(separatedBy: " ").first.flatMap { f.date(from: $0) }
                return hint.flatMap { $0 > today ? $0 : nil } ?? cal.date(byAdding: .year, value: 5, to: today)!
            case .carry: return cal.date(byAdding: .year, value: 5, to: today)!
            case .ammo: return cal.date(byAdding: .year, value: 1, to: today)!
            case .sport:
                let y = cal.component(.year, from: today) + 1
                return DateComponents(calendar: cal, year: y, month: 1, day: 31).date!
            }
        }
    }

    @Published private(set) var dates: [String: Date]

    private init() {
        dates = (UserDefaults.standard.dictionary(forKey: Self.key) as? [String: Double] ?? [:]).mapValues { Date(timeIntervalSince1970: $0) }
    }

    nonisolated static func id(_ kind: Kind, _ doc: CardDocument) -> String {
        let no = doc.value("Broj oružnog lista")
        return "\(kind.rawValue)-\(no.isEmpty ? doc.personalNumber : no)"
    }

    /// When the owner must act: the medical certificate 15 days before it expires, everything else on the date.
    nonisolated static func due(_ kind: Kind, _ until: Date) -> Date {
        kind == .medical ? Calendar.current.date(byAdding: .day, value: -15, to: until)! : until
    }

    /// Which deadlines apply to this oružni list.
    nonisolated static func kinds(_ doc: CardDocument) -> [Kind] {
        ((doc.daysLeft ?? -1) >= 0 ? [.licence] : []) + [.medical] + (WeaponCard.personalSafety(doc) ? [.carry, .ammo] : []) + (WeaponCard.sport(doc) ? [.sport] : [])
    }

    func date(_ kind: Kind, _ doc: CardDocument) -> Date? { dates[Self.id(kind, doc)] }

    nonisolated static func kind(of id: String) -> Kind? { Kind(rawValue: String(id.prefix { $0 != "-" })) }

    /// Removes a saved date by its id, for the "Sačuvani podsetnici" list, which has no card at hand.
    func remove(_ id: String) {
        dates[id] = nil
        UserDefaults.standard.set(dates.mapValues(\.timeIntervalSince1970), forKey: Self.key)
        guard Bundle.main.bundleIdentifier != nil, let kind = Self.kind(of: id) else { return }
        UNUserNotificationCenter.current().removePendingNotificationRequests(withIdentifiers: kind.days.map { "weapon-\(id)-\($0)" })
    }

    /// Saves the date (nil removes it) and schedules the notifications. Returns a message when macOS refuses them.
    func set(_ kind: Kind, _ doc: CardDocument, until: Date?) async -> String? {
        let id = Self.id(kind, doc)
        dates[id] = until
        UserDefaults.standard.set(dates.mapValues(\.timeIntervalSince1970), forKey: Self.key)
        guard Bundle.main.bundleIdentifier != nil else { return nil }   // debug builds have no notification center
        let center = UNUserNotificationCenter.current()
        center.removePendingNotificationRequests(withIdentifiers: kind.days.map { "weapon-\(id)-\($0)" })
        guard let until else { return nil }
        guard (try? await center.requestAuthorization(options: [.alert, .sound])) == true else {
            return "Datum je sačuvan, ali obaveštenja su isključena. Uključite ih u System Settings › Notifications › eIsprava."
        }
        for days in kind.days {
            guard let day = Calendar.current.date(byAdding: .day, value: -days, to: until), day > Date() else { continue }
            var when = Calendar.current.dateComponents([.year, .month, .day], from: day)
            when.hour = 10
            let content = UNMutableNotificationContent()
            content.title = t(kind == .medical && days == 15 ? "Danas predajte novo lekarsko uverenje za oružje"
                              : days == 0 ? "\(kind.name) ističe danas" : "\(kind.name) ističe za \(days) dana")
            content.body = t("\(doc.fullName): \(kind.label.lowercased()) \(ContractText.date(until)). \(kind.message(until))")
            content.sound = .default
            try? await center.add(UNNotificationRequest(identifier: "weapon-\(id)-\(days)", content: content,
                                                        trigger: UNCalendarNotificationTrigger(dateMatching: when, repeats: false)))
        }
        return nil
    }

    /// "Važi do 12.05.2029. (još 880 dana)" and its color; for the medical certificate counted to the day it is due.
    nonisolated static func status(_ kind: Kind, _ until: Date, today: Date = Date()) -> (String, Color) {
        let due = due(kind, until), n = RegistrationReminders.daysLeft(due, from: today)
        let tail = kind == .medical ? " · novo predati do \(ContractText.date(due))" : ""
        if RegistrationReminders.daysLeft(until, from: today) < 0 { return ("\(kind.label) \(ContractText.date(until)): rok je prošao", .red) }
        if n < 0 { return ("\(kind.label) \(ContractText.date(until)): rok za predaju je prošao \(ContractText.date(due))", .red) }
        if n <= 30 { return ("\(kind.label) \(ContractText.date(until))\(tail) (još \(n) \(n == 1 ? "dan" : "dana"))", .orange) }
        return ("\(kind.label) \(ContractText.date(until))\(tail)", .green)
    }
}

struct WeaponDeadlineRow: View {
    let kind: WeaponDeadlines.Kind
    let doc: CardDocument
    @ObservedObject private var store = WeaponDeadlines.shared
    @State private var editing = false
    @State private var picked = Date()
    @State private var message: String?

    var body: some View {
        VStack(alignment: .leading, spacing: 6) {
            if let d = store.date(kind, doc), !editing {
                let (text, color) = WeaponDeadlines.status(kind, d)
                HStack(spacing: 10) {
                    Label(t(text), systemImage: "bell.fill").foregroundStyle(color).fontWeight(.semibold)
                    Button(t("Promeni")) { picked = d; editing = true }.buttonStyle(.plain).foregroundStyle(Color.brand)
                }
            } else {
                Text(t(kind.question)).fixedSize(horizontal: false, vertical: true)
                HStack(spacing: 10) {
                    DatePicker(t(kind.label), selection: $picked, displayedComponents: .date).datePickerStyle(.field).fixedSize()
                    Button(t("Sačuvaj i podseti me")) { save(picked) }.buttonStyle(SoftButtonStyle(prominent: true))
                        .help(t("macOS vas obaveštava pre roka, i kada je aplikacija zatvorena."))
                    if store.date(kind, doc) != nil {
                        Button(t("Ukloni")) { save(nil) }.buttonStyle(SoftButtonStyle())
                        Button(t("Odustani")) { editing = false }.buttonStyle(.plain).foregroundStyle(.secondary)
                    }
                }
            }
            if let message { Text(t(message)).font(.callout).foregroundStyle(.orange).fixedSize(horizontal: false, vertical: true) }
        }
        .onAppear { picked = store.date(kind, doc) ?? kind.suggestion(doc) }
    }

    private func save(_ d: Date?) {
        Task {
            message = await store.set(kind, doc, until: d)
            editing = false
        }
    }
}

// MARK: - Panel on the oružni list screen

struct WeaponNote: View {
    let doc: CardDocument
    @EnvironmentObject var monitor: CardMonitor
    @ObservedObject private var license = License.shared
    @State private var guide: WeaponGuide.Topic?
    @State private var copied = false

    private var idCard: CardDocument? { monitor.history.first { $0.kind == .id && $0.personalNumber == doc.personalNumber } }

    var body: some View {
        VStack(alignment: .leading, spacing: 14) {
            section("Rokovi", "calendar.badge.clock") {
                if license.allows(.reminder) {
                    ForEach(WeaponDeadlines.kinds(doc), id: \.self) { WeaponDeadlineRow(kind: $0, doc: doc) }
                } else {
                    Label(t("Podsetnici za lekarsko uverenje i dozvole: paket Lični"), systemImage: "lock").foregroundStyle(.secondary)
                }
            }
            Divider()
            section("Šta zakon traži za ovo oružje", "checklist") {
                ForEach(WeaponAdvice.notes(doc, idCard: idCard), id: \.self) { n in
                    Label { Text(t(n.text)).fixedSize(horizontal: false, vertical: true) }
                        icon: { Image(systemName: n.warn ? "exclamationmark.triangle.fill" : "checkmark.circle").foregroundStyle(n.warn ? .orange : .secondary) }
                }
                if Date() < WeaponCard.newLaw {
                    Text(t("Pravila su iz novog Zakona o oružju i municiji, koji se primenjuje od 18.04.2027. Do tada važi raniji zakon, sa sličnim pravilima."))
                        .font(.caption).foregroundStyle(.tertiary).fixedSize(horizontal: false, vertical: true)
                }
            }
            let cals = WeaponCard.calibers(doc)
            if !cals.isEmpty {
                Divider()
                section("Kalibri za municiju", "circle.grid.cross") {
                    Text(t("Municiju smete da kupite samo za ove kalibre (čl. 36):")).foregroundStyle(.secondary)
                    ForEach(cals, id: \.caliber) { c in
                        HStack(spacing: 8) {
                            Text(c.caliber).font(.body.monospaced().weight(.semibold))
                            Text(t(c.weapons.joined(separator: ", "))).foregroundStyle(.secondary)
                        }
                    }
                }
            }
            Divider()
            section("Prodaja, selidba, nestanak", "arrow.left.arrow.right") {
                HStack(spacing: 8) {
                    Button(t("Ugovor o kupoprodaji")) { open(ContractTemplate.weaponSale, .contract) }
                    .buttonStyle(SoftButtonStyle(prominent: true))
                    .help(t("Ugovor sa podacima oružja sa ovog oružnog lista. Zatim ubacite lične karte prodavca i kupca."))
                    Menu(t("Vodiči")) {
                        ForEach(WeaponGuide.Topic.allCases, id: \.self) { topic in Button(t(topic.title)) { guide = topic } }
                    }
                    .fixedSize()
                    .help(t("Šta se radi korak po korak: prodaja, selidba, nestanak, nasleđe, čuvanje, posluga, lekarsko uverenje."))
                    Button(t(copied ? "Kopirano" : "Kopiraj spisak oružja")) {
                        NSPasteboard.general.clearContents()
                        NSPasteboard.general.setString(t(WeaponCard.listText(doc)), forType: .string)
                        copied = true
                    }
                    .buttonStyle(SoftButtonStyle())
                    .help(t("Broj oružnog lista i svako oružje sa markom, kalibrom i fabričkim brojem: za prijavu nestanka, osiguranje ili lovačko udruženje."))
                }
                HStack(spacing: 8) {
                    Button(t("Izjava o nestanku")) { open(ContractTemplate.weaponLoss, .contract) }.buttonStyle(SoftButtonStyle())
                        .help(t("Izjava za policiju sa svim podacima sa oružnog lista. Nestanak se prijavljuje najkasnije za 24 sata (čl. 55)."))
                    Button(t("Komisiona prodaja")) { open(ContractTemplate.weaponConsignment, .forms) }.buttonStyle(SoftButtonStyle())
                        .help(t("Ugovor sa prodavnicom oružja koja prodaje oružje za vlasnika."))
                    Button(t("Prijemnica za servis")) { open(ContractTemplate.weaponService, .forms) }.buttonStyle(SoftButtonStyle())
                        .help(t("Za servisere: vlasnik i oružje sa ovog oružnog lista, kvar i zamenjeni delovi."))
                    Button(t("Upiši u evidenciju")) { WeaponBook.shared.pending = doc; monitor.route = .weaponBook }.buttonStyle(SoftButtonStyle())
                        .help(t("Za prodavnice, servise i strelišta: novi upis u evidenciju oružja sa podacima sa ovog oružnog lista."))
                }
            }
        }
        .font(.callout)
        .padding(14)
        .background(RoundedRectangle(cornerRadius: 12).fill(.panelFill))
        .overlay(RoundedRectangle(cornerRadius: 12).stroke(.separator.opacity(0.6), lineWidth: 0.5))
        .sheet(item: $guide) { WeaponGuide(topic: $0, doc: doc) }
    }

    private func section<C: View>(_ title: String, _ symbol: String, @ViewBuilder _ content: () -> C) -> some View {
        VStack(alignment: .leading, spacing: 8) {
            Label(t(title), systemImage: symbol).font(.subheadline.weight(.semibold)).foregroundStyle(.secondary)
            content()
        }
    }
    private func open(_ template: ContractTemplate, _ route: Route) {
        ContractDraft.shared.start(template)
        ContractDraft.shared.take(doc)
        monitor.route = route
    }
}

// MARK: - Guides

/// What an owner does, step by step. Summaries of the law's articles; the footer sends to the police for details.
struct WeaponGuide: View {
    enum Topic: String, CaseIterable, Identifiable {
        case sale, move, loss, inheritance, storage, lending, medical, service, transition
        var id: String { rawValue }

        var title: String {
            switch self {
            case .sale: "Prodaja oružja"
            case .move: "Promena adrese"
            case .loss: "Nestanak oružja ili oružnog lista"
            case .inheritance: "Nasleđe"
            case .storage: "Čuvanje oružja i municije"
            case .lending: "Posluga oružja"
            case .medical: "Lekarsko uverenje"
            case .service: "Servis i prepravka"
            case .transition: "Novi zakon: rokovi 2027."
            }
        }

        var steps: [(String, String)] {
            switch self {
            case .sale: [
                ("Kupac", "Kupac mora imati odobrenje policije za nabavku oružja (važi šest meseci) ili kolekcionarsku dozvolu. Vlasnici oružja kategorije B mogu oružje iste vrste da razmene i bez odobrenja (čl. 21, 33)."),
                ("Ugovor", "Napravite ugovor u aplikaciji (Ugovori › Kupoprodaja oružja): prodavac i kupac sa ličnih karata, oružje sa ovog oružnog lista. Odštampajte ga u tri primerka."),
                ("Overa", "Za oružje kategorije B potpisi na ugovoru se overavaju kod javnog beležnika (čl. 33)."),
                ("Registracija", "Kupac u roku od 8 dana od zaključenja ugovora podnosi policiji zahtev za registraciju oružja. Policija tada sama evidentira promenu vlasnika (čl. 33)."),
                ("Municija", "Prodavac municiju nabavljenu za prodato oružje predaje policiji, bez naknade, uz potvrdu (čl. 37)."),
                ("Preko prodavnice", "Oružje možete dati i prodavnici oružja na komisionu prodaju. Prodavnica ga upisuje u svoju evidenciju (čl. 94)."),
            ]
            case .move: [
                ("Nova adresa", "Prijavite novo prebivalište i izvadite novu ličnu kartu."),
                ("Rok 15 dana", "Najkasnije 15 dana od prijave nove adrese oružni list odnesite u policiju, radi upisa promene (čl. 23)."),
                ("Uslovi za čuvanje", "Policija proverava da li na novoj adresi oružje i municiju možete da čuvate kako zakon traži (čl. 23, 43)."),
                ("Provera u aplikaciji", "Ubacite novu ličnu kartu, pa oružni list: aplikacija upozorava kada adrese nisu iste."),
            ]
            case .loss: [
                ("Odmah", "Nestanak oružja, oružnog lista ili opreme prijavite policiji odmah, a najkasnije za 24 sata (čl. 55). Hitan broj policije je 192."),
                ("Podaci", "Za prijavu su potrebni marka, model, kalibar i fabrički broj oružja i broj oružnog lista. Dugme „Kopiraj spisak oružja“ ih kopira odjednom."),
                ("Ako se nađe", "Pronađeno oružje se vraća vlasniku koji i dalje ispunjava uslove, osim ako je predmet drugog postupka (čl. 55)."),
            ]
            case .inheritance: [
                ("Preuzimanje", "Kada vlasnik umre, policija po službenoj dužnosti preuzima oružje i municiju i čuva ih do određivanja naslednika, najduže pet godina, odnosno do kraja ostavinskog postupka (čl. 53)."),
                ("Rok godinu dana", "Naslednik oružja kategorije B ili C ima godinu dana od pravnosnažnosti rešenja o nasleđivanju da podnese zahtev za registraciju, ili da oružje onesposobi, proda ili preda državi (čl. 53)."),
                ("Maloletni naslednik", "Rok teče od punoletstva, a za oružje za ličnu bezbednost od navršene 21. godine (čl. 53)."),
                ("Propušten rok", "Ako naslednik ne postupi u roku, oružje postaje vlasništvo Republike Srbije (čl. 53)."),
            ]
            case .storage: [
                ("Zaključano", "Oružje se čuva zaključano, na adresi prebivališta ili prijavljenog boravišta, tako da ne dođe u ruke neovlašćenih lica (čl. 43)."),
                ("Kategorija B", "Oružje kategorije B, staro oružje i vazdušno oružje kategorija C i D čuvaju se u sefu, kasi ili ormanu od čvrstog materijala (čl. 43)."),
                ("Pet i više komada", "Ko ima najmanje pet komada, čuva ih u sefu, kasi ili ormanu od metala. Isto važi kada više vlasnika na istoj adresi zajedno ima pet ili više komada; oružje iste vrste mogu da drže u istom sefu (čl. 43)."),
                ("Municija", "Municija se čuva zaključana, odvojeno od oružja. Za oružje za ličnu bezbednost najviše 100 metaka (čl. 37)."),
                ("Lov i sport", "Kada oružje nosite u lov ili na takmičenje, čuvajte ga tako da ne dođe u ruke neovlašćenih lica (čl. 43)."),
            ]
            case .lending: [
                ("Šta sme", "Na poslugu se daje samo registrovano lovačko i sportsko oružje (čl. 45)."),
                ("Kome", "Lovcu, odnosno sportskom strelcu koji i sam ima oružni list za tu vrstu oružja, uz vaše prisustvo (čl. 45). Opremu za vatreno oružje lovac može dati drugom lovcu i bez prisustva."),
                ("Bez vašeg prisustva", "Samo uz prethodnu prijavu policiji, i najduže šest meseci u kalendarskoj godini (čl. 45)."),
                ("Klubovi", "Streljački klub daje oružje članovima uz prisustvo predstavnika kluba ili saveza; vazdušno i oružje sa ivičnim paljenjem i bez prisustva (čl. 45)."),
            ]
            case .medical: [
                ("Gde", "Lekarsko uverenje izdaje zdravstvena ustanova ovlašćena za preglede za držanje oružja (čl. 14)."),
                ("Koliko važi", "Uverenje se izdaje sa rokom do pet godina. Uz zahtev se predaje uverenje koje nije starije od mesec dana (čl. 14)."),
                ("Rok za predaju", "Novo uverenje predajte policiji najkasnije 15 dana pre isteka starog (čl. 49). Upišite datum u aplikaciji i macOS vas podseća 75, 45 i 15 dana ranije."),
                ("Provera", "Kada predate uverenje, policija proverava i ostale uslove za držanje oružja (čl. 49)."),
            ]
            case .service: [
                ("Ko sme", "Popravlja se i prepravlja samo registrovano oružje, kod servisera sa odobrenjem (čl. 58, 60)."),
                ("Prepravka", "Serviser prijavljuje svaku prepravku policiji u roku od 15 dana, sa oznakama zamenjenih delova (čl. 60)."),
                ("Zamenjeni deo", "Serviser vam vraća zamenjeni obeleženi osnovni deo, a vi ga predajete policiji u roku od 8 dana od popravke (čl. 60)."),
            ]
            case .transition: [
                ("18.04.2027.", "Počinje primena novog Zakona o oružju i municiji. Do tada važi raniji zakon."),
                ("Stare isprave", "Oružni listovi izdati po ranijem zakonu važe do datuma na njima (čl. 112). Oružni list za konvertibilno oružje zamenjuje se do 18.04.2028."),
                ("Municija do 18.07.2027.", "Višak preko 100 metaka za oružje za ličnu bezbednost predajte policiji ili prodajte prodavnici oružja (čl. 120)."),
                ("Neregistrovano oružje do 18.07.2027.", "Oružje bez isprave može da se registruje ili preda državi, bez dokazivanja porekla i bez kazne (čl. 124). Pre toga se raspitajte u policiji kako se predaje; ne nosite oružje sami u stanicu."),
            ]
            }
        }
    }

    let topic: Topic
    let doc: CardDocument
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            Text(t(topic.title)).font(.title2.weight(.semibold))
            ForEach(Array(topic.steps.enumerated()), id: \.offset) { i, s in
                HStack(alignment: .firstTextBaseline, spacing: 12) {
                    Text("\(i + 1)").font(.headline.monospacedDigit()).foregroundStyle(.white)
                        .frame(width: 24, height: 24).background(Circle().fill(Color.brand))
                    VStack(alignment: .leading, spacing: 3) {
                        Text(t(s.0)).font(.headline)
                        Text(t(s.1)).foregroundStyle(.secondary).fixedSize(horizontal: false, vertical: true)
                    }
                }
            }
            Text(t("Sažetak Zakona o oružju i municiji („Sl. glasnik RS“ 63/2026). Pre odlaska proverite detalje u policijskoj upravi."))
                .font(.callout).foregroundStyle(.tertiary)
            HStack {
                if topic == .loss {
                    Button(t("Kopiraj spisak oružja")) {
                        NSPasteboard.general.clearContents()
                        NSPasteboard.general.setString(t(WeaponCard.listText(doc)), forType: .string)
                    }
                    .buttonStyle(SoftButtonStyle())
                }
                Button(t("MUP: oružje")) { NSWorkspace.shared.open(URL(string: "https://www.mup.gov.rs/wps/portal/sr/gradjani/dokumenta/")!) }
                    .buttonStyle(SoftButtonStyle())
                Spacer()
                Button(t("Zatvori")) { dismiss() }.buttonStyle(SoftButtonStyle(prominent: true)).keyboardShortcut(.defaultAction)
            }
        }
        .padding(24).frame(width: 620)
    }
}

// MARK: - Forms

extension ContractDraft {
    /// The owner from the oružni list in the "weapon" role: name, JMBG, address and the licence.
    var weaponOwner: String {
        guard let w = parties["weapon"] else { return "____________________" }
        return [w.fullName, "JMBG \(w.personalNumber)", w.value("Adresa").isEmpty ? "" : "sa prebivalištem: \(w.value("Adresa"))",
                "oružni list broj \(w.value("Broj oružnog lista"))", w.value("Dokument izdaje").isEmpty ? "" : "izdat od \(w.value("Dokument izdaje"))"]
            .filter { !$0.isEmpty }.joined(separator: ", ")
    }

    /// Every weapon on the licence, one per line ("1. ZASTAVA ZP-91, …").
    var allWeaponsText: String {
        guard let w = parties["weapon"] else { return "____________________" }
        return WeaponCard.items(w).enumerated().map { "\($0.offset + 1). \($0.element.line)" }.joined(separator: "\n")
    }

    func plusDays(_ key: String, _ n: Int) -> String {
        ContractText.date(Calendar.current.date(byAdding: .day, value: n, to: dates[key] ?? Date())!)
    }
}

enum WeaponForms {
    /// Why this person may not use a shooting range (čl. 67): under 18, or an expired ID card.
    static func rangeNotice(_ doc: CardDocument, today: Date = Date()) -> String? {
        let f = DateFormatter(); f.dateFormat = "dd.MM.yyyy."
        if let born = f.date(from: doc.field("Datum rođenja")),
           let age = Calendar.current.dateComponents([.year], from: born, to: today).year, age < 18 {
            return "Korisnik ima \(age) godina. Strelište smeju da koriste samo punoletna lica (čl. 67); za maloletne važe posebni uslovi (čl. 68)."
        }
        if let days = doc.daysLeft, days < 0 {
            return "Lična karta je istekla \(doc.expiry). Korisnik strelišta mora imati važeću ličnu kartu ili pasoš (čl. 67)."
        }
        return nil
    }
}

extension ContractTemplate {
    static let weaponChoice = Input(key: "which", label: "Oružje sa oružnog lista (redni broj)", kind: .choice((1...9).map(String.init)))

    static let rangeUser = ContractTemplate(
        id: "range", title: "Korisnik strelišta", symbol: "target",
        summary: "Za civilna strelišta: upis korisnika sa lične karte, oružje, kalibar i municija, izjava o bezbednom rukovanju.",
        roles: [Role(key: "user", title: "Korisnik")],
        inputs: [Input(key: "firm", label: "Strelište", placeholder: "npr. Strelište Primer, Beograd", kind: .text, remember: true),
                 Input(key: "time", label: "Vreme korišćenja", placeholder: "npr. od 14:00 do 15:30", kind: .text),
                 Input(key: "weapon", label: "Korišćeno oružje", placeholder: "npr. pištolj CZ 75, fabrički broj ...", kind: .text),
                 Input(key: "caliber", label: "Kalibar", placeholder: "npr. 9x19 mm", kind: .text),
                 Input(key: "rounds", label: "Potrošeno metaka", placeholder: "npr. 50", kind: .text),
                 Input(key: "licence", label: "Upoznavanje sa bezbednim rukovanjem",
                       kind: .choice(["Korisnik je upoznat sa osnovama bezbednog korišćenja oružja", "Korisnik ima oružni list", "Korisnik je sportski strelac"])),
                 Input(key: "staff", label: "Instruktor", placeholder: "ime i prezime", kind: .text, remember: true)],
        copies: 1,
        note: "Korisnik mora imati 18 godina i važeću ličnu kartu ili pasoš (čl. 67). Ako korisnik ima oružni list, ubacite i njega: upoznavanje sa bezbednim rukovanjem tada nije obavezno. Strelište vodi evidenciju korisnika (čl. 96).",
        business: true, staff: [("Instruktor", "staff")],
        body: { d in
            d.articleCount = 0
            let briefed = d.text("licence").hasPrefix("Korisnik je upoznat")
            return [.title("EVIDENCIJA KORIŠĆENJA STRELIŠTA I IZJAVA KORISNIKA"),
                    .intro("Datum: \(ContractText.date(d.date)) godine\(d.place.isEmpty ? "" : ", \(d.place)")"),
                    .field("Strelište", d.text("firm"))]
                + d.personFields("user", ["Ime", "Prezime", "JMBG", "Broj dokumenta"])
                + [.field("Vreme korišćenja", d.text("time")), .field("Korišćeno oružje", d.text("weapon")),
                   .field("Kalibar", d.text("caliber")), .field("Potrošena municija", d.text("rounds").isEmpty ? "" : d.text("rounds") + " kom."),
                   .field("Bezbedno rukovanje", d.text("licence")),
                   .article("Izjava korisnika"),
                   .para("Izjavljujem da imam navršenih 18 godina"
                         + (briefed ? ", da me je instruktor pre upotrebe oružja upoznao sa osnovama bezbednog korišćenja oružja" : "")
                         + ", da ću oružje koristiti samo na vatrenoj liniji i po uputstvima instruktora, da nisam pod uticajem alkohola ili psihoaktivnih supstanci i da odgovaram za štetu koju prouzrokujem nepoštovanjem pravila strelišta."),
                   .para("Podaci se upisuju u evidenciju korisnika strelišta, u skladu sa članom 96 Zakona o oružju i municiji.")]
        })

    static let weaponService = ContractTemplate(
        id: "gunservice", title: "Prijemnica oružja za servis", symbol: "wrench.and.screwdriver",
        summary: "Za servisere oružja: vlasnik i oružje sa oružnog lista, kvar, radovi, zamenjeni delovi i cena.",
        roles: [Role(key: "weapon", title: "Vlasnik", kind: .weapon)],
        inputs: [Input(key: "firm", label: "Servis", placeholder: "npr. Oružar Primer, Kragujevac, tel. 034 000 000", kind: .text, remember: true),
                 Input(key: "number", label: "Broj prijemnice", placeholder: "npr. 42", kind: .text),
                 weaponChoice,
                 Input(key: "complaint", label: "Kvar ili zahtev", placeholder: "npr. ne izbacuje čauru", kind: .longText),
                 Input(key: "work", label: "Izvršeni radovi", placeholder: "popunjava se pri predaji; prazno ostaje za upis rukom", kind: .longText, optional: true),
                 Input(key: "parts", label: "Zamenjeni osnovni delovi i njihove oznake", placeholder: "npr. zatvarač, oznaka 12345", kind: .longText, optional: true),
                 Input(key: "price", label: "Cena", placeholder: "npr. 4000", kind: .amount, optional: true),
                 Input(key: "staff", label: "Serviser", placeholder: "ime i prezime", kind: .text, remember: true)],
        copies: 2,
        note: "Prepravku serviser prijavljuje policiji u roku od 15 dana, sa oznakama zamenjenih delova (čl. 60). Zamenjeni obeleženi deo se vraća vlasniku: za to postoji „Potvrda o vraćenom delu oružja“.",
        business: true, staff: [("Serviser", "staff")],
        body: { d in
            d.articleCount = 0
            let lines = "______________________________________________________________________________\n______________________________________________________________________________"
            return [.title("PRIJEMNICA ORUŽJA ZA SERVIS br. \(d.text("number"))"),
                    .intro("Datum prijema: \(ContractText.date(d.date)) godine\(d.place.isEmpty ? "" : ", \(d.place)")"),
                    .field("Servis", d.text("firm")),
                    .article("Vlasnik"), .para(d.weaponOwner),
                    .article("Oružje"), .para(d.weaponText),
                    .article("Kvar ili zahtev"), .para(d.text("complaint")),
                    .article("Izvršeni radovi"), .para(d.text("work").isEmpty ? lines : d.text("work")),
                    .article("Zamenjeni osnovni delovi i oznake"), .para(d.text("parts").isEmpty ? lines : d.text("parts")),
                    .field("Cena", d.text("price").isEmpty ? "" : d.amount("price")),
                    .para(""),
                    .para("Oružje se čuva u servisu i ne iznosi se iz prostora za rad do predaje vlasniku, osim radi dodatnog popravljanja, upucavanja na strelištu, ispitivanja, obeležavanja ili žigosanja (čl. 60 Zakona o oružju i municiji). Zamenjeni obeleženi osnovni deo serviser vraća vlasniku, a vlasnik ga predaje policiji u roku od 8 dana od popravke.")]
        })

    static let weaponPartReturn = ContractTemplate(
        id: "gunpart", title: "Potvrda o vraćenom delu oružja", symbol: "arrow.uturn.backward.circle",
        summary: "Serviser vraća vlasniku zamenjeni obeleženi deo; vlasnik ga predaje policiji u roku od 8 dana.",
        roles: [Role(key: "weapon", title: "Vlasnik", kind: .weapon)],
        inputs: [Input(key: "firm", label: "Servis", placeholder: "npr. Oružar Primer, Kragujevac", kind: .text, remember: true),
                 weaponChoice,
                 Input(key: "part", label: "Zamenjeni deo i njegova oznaka", placeholder: "npr. cev, oznaka 12345", kind: .text),
                 Input(key: "repaired", label: "Datum popravke", kind: .date),
                 Input(key: "staff", label: "Serviser", placeholder: "ime i prezime", kind: .text, remember: true)],
        copies: 2,
        note: "Vlasnik deo predaje policiji u roku od 8 dana od popravke; potvrda navodi tačan datum (čl. 60).",
        business: true, staff: [("Serviser", "staff")],
        body: { d in
            d.articleCount = 0
            return [.title("POTVRDA O VRAĆANJU ZAMENJENOG OSNOVNOG DELA ORUŽJA"),
                    .intro("Datum: \(ContractText.date(d.date)) godine\(d.place.isEmpty ? "" : ", \(d.place)")"),
                    .field("Servis", d.text("firm")),
                    .article("Vlasnik"), .para(d.weaponOwner),
                    .article("Oružje"), .para(d.weaponText),
                    .field("Zamenjeni deo i oznaka", d.text("part")),
                    .field("Datum popravke", d.date("repaired")),
                    .para(""),
                    .para("Servis vraća vlasniku zamenjeni obeleženi osnovni deo navedenog oružja. Vlasnik potpisom potvrđuje da je deo primio i da ga, kao nefunkcionalan, predaje nadležnoj policijskoj upravi, odnosno stanici, najkasnije do \(d.plusDays("repaired", 8)) godine (8 dana od popravke, čl. 60 Zakona o oružju i municiji). Predati deo postaje vlasništvo Republike Srbije.")]
        })

    static let weaponConsignment = ContractTemplate(
        id: "gunconsign", title: "Komisiona prodaja oružja", symbol: "scope",
        summary: "Vlasnik daje oružje prodavnici na prodaju: oružje sa oružnog lista, najniža cena, provizija i rok.",
        roles: [Role(key: "owner", title: "Komitent"), Role(key: "dealer", title: "Komisionar"),
                Role(key: "weapon", title: "Oružje", kind: .weapon, signs: false)],
        inputs: [weaponChoice,
                 Input(key: "minPrice", label: "Najniža prodajna cena", placeholder: "npr. 500", kind: .amount),
                 Input(key: "commission", label: "Provizija", placeholder: "npr. 10% od postignute cene", kind: .text),
                 Input(key: "until", label: "Rok za prodaju", kind: .date)],
        copies: 2,
        note: "Prodavnica je obično firma: kod Komisionara uključite „Zastupa firmu“. Oružje se upisuje u evidenciju oružja primljenog na komisionu prodaju (čl. 94).",
        business: true,
        body: { d in
            d.articleCount = 0
            var b: [Block] = [.title("UGOVOR O KOMISIONOJ PRODAJI ORUŽJA")]
            b += d.intro(["owner": "Komitent", "dealer": "Komisionar"])
            b += d.article("Komitent daje nalog Komisionaru da u svoje ime, a za račun Komitenta, proda oružje sa sledećim podacima: \(d.weaponText).")
            b += d.article("Komitent izjavljuje da je vlasnik oružja, da je oružje upisano u njegov oružni list, da na njemu ne postoje prava trećih lica i da oružje nije predmet spora.")
            b += d.article("Komisionar oružje upisuje u evidenciju oružja primljenog na komisionu prodaju i prodaje ga samo licu koje ima odobrenje za nabavku oružja, oružni list za držanje i nošenje oružja ili kolekcionarsku dozvolu, u skladu sa Zakonom o oružju i municiji.")
            b += d.article("Komisionar ne sme prodati oružje po ceni nižoj od \(d.amount("minPrice")) bez pisane saglasnosti Komitenta. Za izvršen nalog Komisionaru pripada provizija: \(d.text("commission")), koja se naplaćuje iz postignute cene.")
            b += d.article("Komitent danom potpisivanja ovog ugovora predaje Komisionaru oružje. Komisionar čuva oružje u skladu sa propisima i odgovara za štetu nastalu dok je oružje kod njega.")
            b += d.article("Komisionar isplaćuje Komitentu postignutu cenu umanjenu za proviziju u roku od 3 dana od prodaje i obaveštava ga o kupcu radi promene u evidenciji nadležnog organa.")
            b += d.article("Ako oružje ne bude prodato do \(d.date("until")) godine, Komisionar ga vraća Komitentu, bez naknade, osim ako ugovorne strane pisano produže rok.")
            return b + closing(d, copies: 2)
        })

    static let weaponLoss = ContractTemplate(
        id: "gunloss", title: "Izjava o nestanku oružja", symbol: "exclamationmark.shield",
        summary: "Za vlasnika: šta je nestalo, kada i gde, sa svim podacima sa oružnog lista, spremno za policiju.",
        roles: [Role(key: "weapon", title: "Vlasnik", kind: .weapon)],
        inputs: [Input(key: "what", label: "Šta je nestalo", kind: .choice(["Oružje", "Oružni list", "Oružje i oružni list"])),
                 Input(key: "which", label: "Koje oružje", kind: .choice(["Sve sa oružnog lista"] + (1...9).map(String.init))),
                 Input(key: "when", label: "Kada", placeholder: "npr. 11.12.2026. između 18 i 22 časa", kind: .text),
                 Input(key: "where", label: "Gde", placeholder: "npr. stan na adresi prebivališta", kind: .text),
                 Input(key: "how", label: "Okolnosti", placeholder: "kako ste primetili nestanak, ko je imao pristup", kind: .longText, optional: true)],
        copies: 2,
        note: "Nestanak oružja ili oružnog lista prijavljuje se policiji odmah, najkasnije za 24 sata (čl. 55). Izjavu ponesite u policijsku stanicu.",
        body: { d in
            d.articleCount = 0
            let what = d.text("what"), gunGone = what != "Oružni list"
            let guns = d.text("which").hasPrefix("Sve") ? d.allWeaponsText : d.weaponText
            var b: [Block] = [.title("IZJAVA O NESTANKU \(what == "Oružni list" ? "ORUŽNOG LISTA" : what == "Oružje" ? "ORUŽJA" : "ORUŽJA I ORUŽNOG LISTA")"),
                              .intro("Policijskoj upravi, odnosno stanici __________________, dana \(ContractText.date(d.date)) godine"),
                              .para("Ja, \(d.weaponOwner), izjavljujem da je nestalo: \(what.lowercased()).")]
            if gunGone { b += [.article("Oružje"), .para(guns)] }
            b += [.field("Vreme nestanka", d.text("when")), .field("Mesto", d.text("where"))]
            if !d.text("how").isEmpty { b += [.article("Okolnosti"), .para(d.text("how"))] }
            b += [.para(""), .para("Nestanak prijavljujem u skladu sa članom 55 Zakona o oružju i municiji. Ako oružje ili isprava budu pronađeni, odmah ću obavestiti policiju.")]
            return b
        })

    static let contestNotice = ContractTemplate(
        id: "contest", title: "Obaveštenje o takmičenju", symbol: "flag.checkered",
        summary: "Za strelišta: obaveštenje policiji o streljačkom takmičenju, najkasnije 72 sata pre početka.",
        roles: [],
        inputs: [Input(key: "firm", label: "Organizator", placeholder: "npr. Streljački klub Primer, Novi Sad, PIB 100000000", kind: .text, remember: true),
                 Input(key: "unit", label: "Policijska uprava", placeholder: "npr. Policijska uprava u Novom Sadu", kind: .text, remember: true),
                 Input(key: "range", label: "Strelište", placeholder: "naziv i adresa", kind: .text, remember: true),
                 Input(key: "due", label: "Početak takmičenja", kind: .date),
                 Input(key: "hours", label: "Vreme", placeholder: "npr. od 9 do 16 časova", kind: .text),
                 Input(key: "participants", label: "Broj prijavljenih učesnika", placeholder: "npr. 45", kind: .text),
                 Input(key: "discipline", label: "Disciplina", placeholder: "npr. pištolj 25 m, puška 50 m ležeći", kind: .text),
                 Input(key: "staff", label: "Ovlašćeno lice", placeholder: "ime i prezime", kind: .text, remember: true)],
        copies: 1,
        note: "Obaveštenje stiže policiji najkasnije 72 sata pre početka takmičenja (čl. 71).",
        business: true, staff: [("Za organizatora", "staff")],
        body: { d in
            d.articleCount = 0
            let deadline = Calendar.current.date(byAdding: .day, value: -3, to: d.dates["due"] ?? Date())!
            return [.title("OBAVEŠTENJE O ODRŽAVANJU STRELJAČKOG TAKMIČENJA"),
                    .intro("\(d.text("unit")), dana \(ContractText.date(d.date)) godine"),
                    .para("Na osnovu člana 71 Zakona o oružju i municiji obaveštavamo vas da \(d.text("firm")) organizuje streljačko takmičenje:"),
                    .field("Strelište", d.text("range")),
                    .field("Vreme održavanja", "\(d.date("due")) godine, \(d.text("hours"))"),
                    .field("Broj prijavljenih učesnika", d.text("participants")),
                    .field("Takmičarska disciplina", d.text("discipline")),
                    .para(""),
                    .para("Obaveštenje se dostavlja najkasnije 72 sata pre početka takmičenja, odnosno do \(ContractText.date(deadline)) godine.")]
        })
}
