import SwiftUI

// MARK: - Screens of "Zakazivanje termina" (free)

struct BookingView: View {
    @EnvironmentObject var monitor: CardMonitor
    @State private var session: BookingSession?

    private var isDemo: Bool { CommandLine.arguments.contains("--demo") }
    private var card: CardDocument? {
        guard let d = monitor.current, d.kind == .id else { return nil }
        if isDemo { return d }
        if case .read = monitor.state { return d }
        return nil
    }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 20) {
                VStack(alignment: .leading, spacing: 6) {
                    Text(t("Zakazivanje termina")).font(.system(size: 26, weight: .semibold)).tracking(-0.3)
                    Text(t("Nova lična karta ili pasoš, u policijskoj stanici. Termin se zakazuje na eUpravi, a vi sve radite ovde."))
                        .foregroundStyle(.secondary).fixedSize(horizontal: false, vertical: true)
                }
                if let session {
                    BookingFlow(session: session, restart: restart)
                        .transition(.opacity.combined(with: .scale(scale: 0.98, anchor: .top)))
                } else if let card {
                    start(card)
                } else {
                    Panel {
                        Label(t(monitor.current.map { $0.kind == .id } == false
                                ? "Za prijavu na eUpravu treba lična karta. U čitaču je druga kartica."
                                : "Ubacite svoju ličnu kartu u čitač. Njome se prijavljujete na eUpravu."), systemImage: "creditcard")
                            .foregroundStyle(.secondary).fixedSize(horizontal: false, vertical: true)
                            .padding(16).frame(maxWidth: .infinity, alignment: .leading)
                    }
                }
                BookingChecklist()
            }
            .padding(28).frame(maxWidth: 640, alignment: .leading).frame(maxWidth: .infinity)
            .animation(.easeOut(duration: 0.25), value: session == nil)
        }
        .background { if let session { HiddenPage(web: session.web).frame(width: 1, height: 1).allowsHitTesting(false).accessibilityHidden(true) } }
        .onDisappear { session?.discard() }
        .task { demo() }
    }

    private func start(_ card: CardDocument) -> some View {
        Panel {
            HStack(alignment: .top, spacing: 14) {
                Image(systemName: "calendar.badge.plus").font(.title2).foregroundStyle(Color.brand).frame(width: 28)
                VStack(alignment: .leading, spacing: 4) {
                    Text(t("Prijava ličnom kartom")).font(.headline)
                    Text(t(expiryText(card))).font(.callout).foregroundStyle(.secondary).fixedSize(horizontal: false, vertical: true)
                    Text(t("Upisaćete PIN lične karte, kao kod prijave na eUpravu. Pre potvrde vidite sve što se šalje."))
                        .font(.callout).foregroundStyle(.secondary).fixedSize(horizontal: false, vertical: true)
                }
                Spacer(minLength: 8)
                Button(t("Prijavi se")) { session = BookingSession() }
                    .buttonStyle(SoftButtonStyle(prominent: true))
                    .keyboardShortcut(.defaultAction)
                    .help(t("Prijava na eUpravu sertifikatom sa lične karte iz čitača."))
            }
            .padding(16)
        }
    }

    private func expiryText(_ card: CardDocument) -> String {
        guard let until = WebCheck.date(card.expiry) else { return "\(card.fullName)" }
        let days = Calendar.current.dateComponents([.day], from: Calendar.current.startOfDay(for: Date()), to: until).day ?? 0
        let shown = card.expiry.hasSuffix(".") ? card.expiry : card.expiry + "."
        if days < 0 { return "\(card.fullName): lična karta je istekla \(shown) Zahtev za novu treba podneti u roku od 15 dana od isteka." }
        return "\(card.fullName): lična karta važi do \(shown)"
    }

    private func restart() {
        session?.discard()
        session = nil
    }

    /// --demo --show-booking=form|calendar|review|done: screenshots without eUprava.
    private func demo() {
        guard isDemo, let a = CommandLine.arguments.first(where: { $0.hasPrefix("--show-booking=") }) else { return }
        session = BookingSession(demo: String(a.dropFirst("--show-booking=".count)))
    }
}

/// One session, step by step, in the app's own look.
private struct BookingFlow: View {
    @ObservedObject var session: BookingSession
    let restart: () -> Void

    var body: some View {
        Group {
            switch session.step {
            case .working(let text): Panel { waiting(text) }
            case .form: BookingForm(session: session)
            case .calendar: BookingCalendar(session: session)
            case .review: review
            case .done: done
            case .failed(let why): Panel { failed(why) }
            }
        }
        .animation(.easeOut(duration: 0.2), value: session.step)
    }

    private func waiting(_ text: String) -> some View {
        HStack(spacing: 10) {
            ProgressView().controlSize(.small)
            Text(t(text)).foregroundStyle(.secondary).fixedSize(horizontal: false, vertical: true)
            Spacer(minLength: 0)
        }
        .frame(minHeight: 44).padding(.horizontal, 16).padding(.vertical, 10)
    }

    private func failed(_ why: String) -> some View {
        HStack(alignment: .top, spacing: 14) {
            Image(systemName: "exclamationmark.triangle.fill").font(.system(size: 30)).foregroundStyle(.orange)
            VStack(alignment: .leading, spacing: 6) {
                Text(t("Zakazivanje nije uspelo")).font(.title3.weight(.semibold))
                Text(t(why)).foregroundStyle(.secondary).fixedSize(horizontal: false, vertical: true)
                Button(t("Pokušaj ponovo"), action: restart).buttonStyle(SoftButtonStyle()).padding(.top, 4)
            }
            Spacer(minLength: 0)
        }
        .padding(18)
    }

    private var people: [String] {
        (session.includeSelf ? ["Vi: \(session.selfDocument.title.lowercased())"] : [])
            + session.members.map { "\($0.name): \($0.document.title.lowercased())" }
    }

    private func row(_ symbol: String, _ title: String, _ value: String) -> some View {
        HStack(alignment: .firstTextBaseline, spacing: 12) {
            Image(systemName: symbol).foregroundStyle(.secondary).frame(width: 20)
            Text(t(title)).foregroundStyle(.secondary).frame(width: 70, alignment: .leading)
            Text(t(value)).fontWeight(.medium).fixedSize(horizontal: false, vertical: true)
            Spacer(minLength: 0)
        }
        .padding(.horizontal, 16).padding(.vertical, 10)
    }

    private var when: String {
        guard let s = session.chosen else { return "" }
        return "\(BookingCalendar.dayTitle(s.day)), \(s.label)"
    }

    private var review: some View {
        VStack(alignment: .leading, spacing: 14) {
            Panel {
                row("person.2", "Ko", people.joined(separator: "\n"))
                Divider()
                row("building.columns", "Gde", session.station?.name ?? "")
                Divider()
                row("calendar", "Kada", when)
            }
            Text(t("Klikom na „Zakaži termin“ eUprava rezerviše termin i prima zahtev. Potvrdu šalje na mejl vašeg eUprava naloga."))
                .font(.callout).foregroundStyle(.secondary).fixedSize(horizontal: false, vertical: true)
            HStack(spacing: 10) {
                Button(t("Zakaži termin")) { session.book() }
                    .buttonStyle(SoftButtonStyle(prominent: true)).keyboardShortcut(.defaultAction)
                Button(t("Drugi termin")) { session.backToCalendar() }.buttonStyle(SoftButtonStyle())
            }
        }
    }

    private var done: some View {
        VStack(alignment: .leading, spacing: 14) {
            Panel {
                HStack(alignment: .top, spacing: 14) {
                    Image(systemName: "checkmark.seal.fill").font(.system(size: 34)).foregroundStyle(.green)
                    VStack(alignment: .leading, spacing: 4) {
                        Text(t("Termin je zakazan")).font(.title3.weight(.semibold))
                        Text(t("\(when) · \(session.station?.name ?? "")")).fontWeight(.medium)
                        Text(t(people.joined(separator: " · "))).foregroundStyle(.secondary).fixedSize(horizontal: false, vertical: true)
                        Text(t("eUprava šalje potvrdu na mejl i podsetnik dan pre termina. Termin možete promeniti ili otkazati na eUpravi, u „Moje aktivnosti“."))
                            .font(.callout).foregroundStyle(.secondary).fixedSize(horizontal: false, vertical: true).padding(.top, 2)
                    }
                    Spacer(minLength: 0)
                }
                .padding(18)
            }
            Button(t("Gotovo"), action: restart).buttonStyle(SoftButtonStyle())
        }
    }
}

// MARK: Who, which document, which station

private struct BookingForm: View {
    @ObservedObject var session: BookingSession
    @ObservedObject private var saved = BookingPeople.shared
    @State private var includeSelf = true
    @State private var selfDocument = Booking.Document.id
    @State private var stationKey: String? = UserDefaults.standard.string(forKey: "bookingStation")
    @State private var search = ""
    @State private var adding = false
    @State private var newName = ""
    @State private var newJMBG = ""
    @State private var newDocument = Booking.Document.id

    /// eUprava takes the applicant and up to four family members in one request.
    private var included: [Booking.Person] { saved.people.filter(\.included) }
    private var station: Booking.Station? { session.stations.first { $0.key == stationKey } }
    private var ready: Bool { station != nil && (includeSelf || !included.isEmpty) && included.count <= 4 }
    private var shownStations: [Booking.Station] {
        let q = search.trimmingCharacters(in: .whitespaces)
        guard !q.isEmpty else { return session.stations }
        let latin = Script.latin(q).lowercased()
        return session.stations.filter { Script.latin($0.name).lowercased().contains(latin) }
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            Panel {
                Toggle(isOn: $includeSelf) { Text(t("Termin za mene")).fontWeight(.medium) }
                    .toggleStyle(.checkbox)
                    .padding(.horizontal, 16).padding(.top, 14).padding(.bottom, includeSelf ? 6 : 14)
                    .frame(maxWidth: .infinity, alignment: .leading)
                if includeSelf {
                    documentPicker($selfDocument).padding(.horizontal, 16).padding(.bottom, 14).padding(.leading, 22)
                        .frame(maxWidth: .infinity, alignment: .leading)
                }
                ForEach($saved.people) { $p in
                    Divider()
                    member($p)
                }
                Divider()
                if adding { newMember } else {
                    Button { adding = true } label: { Label(t("Dodaj člana porodice"), systemImage: "plus") }
                        .buttonStyle(.link).padding(16).frame(maxWidth: .infinity, alignment: .leading)
                        .disabled(saved.people.count >= 8)
                        .help(t("Dete, supružnik ili roditelj. Podaci se čuvaju samo na ovom Mac-u, za sledeće zakazivanje."))
                }
            }
            if included.count > 4 {
                Label(t("eUprava prima najviše četiri člana porodice u jednom zahtevu."), systemImage: "exclamationmark.triangle.fill")
                    .font(.callout).foregroundStyle(.orange)
            }
            Panel {
                VStack(alignment: .leading, spacing: 10) {
                    Text(t("Policijska stanica")).fontWeight(.medium)
                    TextField(t("Pretraga: grad ili opština"), text: $search).textFieldStyle(.roundedBorder)
                    ScrollView {
                        LazyVStack(alignment: .leading, spacing: 0) {
                            ForEach(shownStations) { s in
                                Button { stationKey = s.key } label: {
                                    HStack {
                                        Text(t(s.name)).foregroundStyle(.primary)
                                        Spacer()
                                        if s.key == stationKey { Image(systemName: "checkmark").foregroundStyle(Color.brand) }
                                    }
                                    .contentShape(Rectangle()).padding(.vertical, 6).padding(.horizontal, 8)
                                    .background(RoundedRectangle(cornerRadius: 6).fill(s.key == stationKey ? Color.brand.opacity(0.12) : .clear))
                                }
                                .buttonStyle(.plain)
                            }
                        }
                    }
                    .frame(height: 200)
                    Text(t("Zahtev se podnosi u stanici po mestu prebivališta ili boravišta."))
                        .font(.caption).foregroundStyle(.secondary)
                }
                .padding(16)
            }
            Button(t("Prikaži slobodne termine")) {
                guard let station else { return }
                session.submitForm(includeSelf: includeSelf, selfDocument: selfDocument, members: included, station: station)
            }
            .buttonStyle(SoftButtonStyle(prominent: true)).keyboardShortcut(.defaultAction).disabled(!ready)
        }
    }

    private func documentPicker(_ value: Binding<Booking.Document>) -> some View {
        Picker("", selection: value) {
            ForEach(Booking.Document.allCases) { Text(t($0.title)).tag($0) }
        }
        .pickerStyle(.segmented).labelsHidden().frame(maxWidth: 320)
    }

    private func member(_ p: Binding<Booking.Person>) -> some View {
        VStack(alignment: .leading, spacing: 6) {
            HStack {
                Toggle(isOn: p.included) {
                    VStack(alignment: .leading, spacing: 1) {
                        Text(t(p.wrappedValue.name)).fontWeight(.medium)
                        Text(t("JMBG ") + String(repeating: "•", count: 9) + p.wrappedValue.jmbg.suffix(4))
                            .font(.caption.monospacedDigit()).foregroundStyle(.secondary)
                    }
                }
                .toggleStyle(.checkbox)
                Spacer()
                Button { saved.people.removeAll { $0.id == p.wrappedValue.id } } label: { Image(systemName: "trash") }
                    .buttonStyle(.borderless).foregroundStyle(.secondary)
                    .help(t("Ukloni sa spiska na ovom Mac-u"))
            }
            if p.wrappedValue.included { documentPicker(p.document).padding(.leading, 22) }
        }
        .padding(.horizontal, 16).padding(.vertical, 10)
    }

    private var newMember: some View {
        let valid = Booking.validJMBG(newJMBG)
        return VStack(alignment: .leading, spacing: 8) {
            TextField(t("Ime i prezime"), text: $newName).textFieldStyle(.roundedBorder)
            TextField(t("JMBG"), text: $newJMBG).textFieldStyle(.roundedBorder).font(.body.monospacedDigit())
                .onChangeOf(newJMBG) { _, v in
                    let d = String(v.filter(\.isNumber).prefix(13))
                    if d != v { newJMBG = d }
                }
            if newJMBG.count == 13 && !valid {
                Text(t("JMBG nije ispravan. Proverite cifre.")).font(.caption).foregroundStyle(.orange)
            }
            documentPicker($newDocument)
            HStack {
                Button(t("Sačuvaj")) {
                    saved.people.append(Booking.Person(name: newName.trimmingCharacters(in: .whitespaces), jmbg: newJMBG, document: newDocument))
                    newName = ""; newJMBG = ""; newDocument = .id; adding = false
                }
                .buttonStyle(SoftButtonStyle(prominent: true))
                .disabled(newName.trimmingCharacters(in: .whitespaces).split(separator: " ").count < 2 || !valid)
                Button(t("Otkaži")) { adding = false; newName = ""; newJMBG = "" }.buttonStyle(SoftButtonStyle())
            }
        }
        .padding(16)
    }
}

// MARK: Days and free slots

private struct BookingCalendar: View {
    @ObservedObject var session: BookingSession
    @State private var selected: Date?

    static func dayTitle(_ d: Date) -> String {
        let f = DateFormatter()
        f.locale = Locale(identifier: "sr_Latn_RS")
        f.dateFormat = "EEEE, d. MMMM"
        return f.string(from: d)
    }

    private var day: Booking.Day? { session.days.first { $0.date == selected } ?? session.days.first }

    var body: some View {
        VStack(alignment: .leading, spacing: 14) {
            Panel {
                VStack(alignment: .leading, spacing: 12) {
                    Text(t(session.station?.name ?? "")).fontWeight(.medium)
                    if session.days.isEmpty {
                        Text(t(session.loadingDays ? "Učitavam termine…" : "U ovim danima nema slobodnih termina."))
                            .foregroundStyle(.secondary)
                    } else {
                        ScrollView(.horizontal, showsIndicators: false) {
                            HStack(spacing: 8) {
                                ForEach(session.days) { d in
                                    let on = d.date == day?.date
                                    Button { selected = d.date } label: {
                                        VStack(spacing: 2) {
                                            Text(t(Self.short(d.date))).font(.caption).foregroundStyle(on ? .white : .secondary)
                                            Text("\(Calendar.current.component(.day, from: d.date))").font(.title3.weight(.semibold))
                                            Text(t("\(d.slots.count) slobodno")).font(.caption2).foregroundStyle(on ? .white : .secondary)
                                        }
                                        .frame(width: 78, height: 70)
                                        .foregroundStyle(on ? .white : .primary)
                                        .background(RoundedRectangle(cornerRadius: 10).fill(on ? Color.brand : Color.primary.opacity(0.05)))
                                    }
                                    .buttonStyle(.plain)
                                }
                            }
                        }
                        if let day {
                            Text(t(Self.dayTitle(day.date))).font(.headline).padding(.top, 4)
                            LazyVGrid(columns: [GridItem(.adaptive(minimum: 132), spacing: 8)], alignment: .leading, spacing: 8) {
                                ForEach(day.slots) { s in
                                    Button { session.choose(s) } label: { Text(s.label).monospacedDigit().lineLimit(1).fixedSize() }
                                        .buttonStyle(SoftButtonStyle())
                                }
                            }
                        }
                    }
                    HStack {
                        if session.loadingDays { ProgressView().controlSize(.small) }
                        Spacer()
                        Button(t("Sledeći dani")) {
                            let last = session.days.last?.date ?? Date()
                            selected = nil
                            session.load(from: Calendar.current.date(byAdding: .day, value: 1, to: last) ?? last)
                        }
                        .buttonStyle(SoftButtonStyle()).disabled(session.loadingDays)
                    }
                }
                .padding(16)
            }
        }
    }

    private static func short(_ d: Date) -> String {
        let f = DateFormatter()
        f.locale = Locale(identifier: "sr_Latn_RS")
        f.dateFormat = "EEE"
        return f.string(from: d)
    }
}

// MARK: What to bring

struct BookingChecklist: View {
    var body: some View {
        Panel {
            VStack(alignment: .leading, spacing: 8) {
                Label(t("Šta poneti u stanicu"), systemImage: "checklist").fontWeight(.medium)
                ForEach(["Staru ličnu kartu ili pasoš koji menjate.",
                         "Dokaz o uplati takse. Uplatnicu pravi eUprava (usluga „Plati“), tamo je i tačan iznos.",
                         "Izvod iz matične knjige venčanih, ako menjate prezime.",
                         "Za dete: dete dolazi sa roditeljem. Za prvu ličnu kartu deteta i izvod iz matične knjige rođenih i uverenje o državljanstvu."],
                        id: \.self) { line in
                    HStack(alignment: .firstTextBaseline, spacing: 8) {
                        Text("•").foregroundStyle(.secondary)
                        Text(t(line)).font(.callout).fixedSize(horizontal: false, vertical: true)
                    }
                }
                Text(t("Posle isteka lične karte zahtev za novu treba podneti u roku od 15 dana."))
                    .font(.caption).foregroundStyle(.secondary).padding(.top, 2)
            }
            .padding(16).frame(maxWidth: .infinity, alignment: .leading)
        }
    }
}
