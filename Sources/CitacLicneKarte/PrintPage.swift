import SwiftUI

extension Font {
    /// Font for everything that becomes a PDF. The system font draws Đ with the Ð glyph and Cyrillic к with
    /// the ĸ glyph, so text read out of its PDFs (search, copy, screen readers) had the wrong letter.
    static func pdf(size: CGFloat, weight: Font.Weight = .regular) -> Font { .custom("Helvetica Neue", size: size).weight(weight) }
}

/// One A4 page of the printout, laid out like the official MUP and RFZO printouts.
/// A card with many groups (an oružni list with several weapons) spans pages: `Output.pdf` splits the groups.
struct PrintPage: View {
    let doc: CardDocument
    let cyrillic: Bool
    var groups: [FieldGroup]? = nil   // nil: every group of the document
    var page = 1, pages = 1

    static let margins = EdgeInsets(top: 59, leading: 59, bottom: 40, trailing: 59)
    static let photoHeight: CGFloat = 159 + 14

    private func l(_ s: String) -> String { cyrillic ? Script.cyrillic(s) : Script.latin(s) }

    private var title: String {
        switch doc.kind {
        case .medical: return "Pregled kartice zdravstvenog osiguranja"
        case .vehicle: return "Čitač saobraćajne dozvole: štampa podataka"
        case .weapon: return "Čitač oružnog lista: štampa podataka"
        case .residencePermit: return "Čitač dozvole za boravak: štampa podataka"
        default: return "Čitač elektronske lične karte: štampa podataka"
        }
    }

    var header: some View {
        VStack(alignment: .leading, spacing: 0) {
            Rectangle().frame(height: 0.8)
            Text(l(title).uppercased())
                .font(.pdf(size: 13.5, weight: .regular))
                .padding(.vertical, 9).padding(.leading, 9)
            Rectangle().frame(height: 0.5)
        }
    }

    var footer: some View {
        VStack(alignment: .leading, spacing: 0) {
            Rectangle().frame(height: 1).padding(.top, 14)
            Text(l("Datum štampe") + ": " + Date().formatted(Date.VerbatimFormatStyle(format: "\(day: .twoDigits).\(month: .twoDigits).\(year: .defaultDigits).", timeZone: .current, calendar: .current)))
                .font(.pdf(size: 10.5)).padding(.leading, 9).padding(.top, 8)
            Spacer(minLength: 12)
            Text(l("Podaci su pročitani sa čipa dokumenta. Ovaj izveštaj nije zvanična isprava.")
                 + (pages > 1 ? " " + l("Strana") + " \(page)/\(pages)." : ""))
                .font(.pdf(size: 8)).foregroundStyle(.black.opacity(0.6))
        }
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            header
            if page == 1, let photo = doc.photo, let img = NSImage(data: photo) {
                Image(nsImage: img).resizable().aspectRatio(contentMode: .fill)
                    .frame(width: 120, height: 159).clipped()
                    .overlay(Rectangle().stroke(lineWidth: 0.5))
                    .padding(.top, 14)
            }
            ForEach(groups ?? doc.groups, id: \.self) { PrintGroup(group: $0, cyrillic: cyrillic) }
            footer
        }
        .foregroundStyle(.black)
        .padding(Self.margins)
        .frame(width: Output.pageSize.width, height: Output.pageSize.height, alignment: .topLeading)
        .background(.white)
        .environment(\.colorScheme, .light)
    }
}

struct PrintGroup: View {
    let group: FieldGroup
    let cyrillic: Bool

    private func l(_ s: String) -> String { cyrillic ? Script.cyrillic(s) : Script.latin(s) }

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            Rectangle().frame(height: 1).padding(.top, 14)
            Text(l(group.title)).font(.pdf(size: 11.1)).padding(.leading, 9).padding(.vertical, 7)
            Rectangle().frame(height: 0.5).padding(.bottom, 6)
            ForEach(group.fields, id: \.self) { f in
                HStack(alignment: .firstTextBaseline, spacing: 8) {
                    Text(l(f.label) + ":").fixedSize(horizontal: false, vertical: true).frame(width: 150, alignment: .leading)
                    // makes, models, codes and serial numbers stay as written (Script.keptFields)
                    Text(Script.keptFields.contains(f.label) ? f.value : l(f.value)).fixedSize(horizontal: false, vertical: true)
                    Spacer(minLength: 0)
                }
                .font(.pdf(size: 10.5))
                .padding(.leading, 9).padding(.vertical, 3)
            }
        }
    }
}
