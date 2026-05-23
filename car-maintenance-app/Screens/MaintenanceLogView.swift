import SwiftUI

struct MaintenanceLogView: View {
    let carId: String?
    let router: Router

    private var car: Car? {
        if let id = carId { return SampleData.car(id) } else { return nil }
    }
    private var entries: [MaintenanceEntry] {
        if let id = carId { return SampleData.entries(for: id) }
        return SampleData.allEntries
    }
    private var totalCost: Double {
        entries.reduce(0) { $0 + $1.cost }
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            CarbonTopBar(onBack: { router.back() })

            VStack(alignment: .leading, spacing: 0) {
                CarbonLabel(car.map { "\($0.make) \($0.model)" } ?? "All vehicles")
                    .padding(.bottom, 8)
                (
                    Text("SERVICE ").foregroundStyle(CarbonTheme.text) +
                    Text("LOG").foregroundStyle(CarbonTheme.amber)
                )
                .font(CarbonTheme.display(48, .semibold))
                .tracking(0.6)

                Text("\(String(format: "%02d", entries.count)) ENTRIES · \(Fmt.money(totalCost).uppercased()) TOTAL")
                    .font(CarbonTheme.mono(10))
                    .foregroundStyle(CarbonTheme.textDim)
                    .padding(.top, 10)
            }
            .padding(.horizontal, 18)
            .padding(.top, 18)

            VStack(spacing: 0) {
                ForEach(Array(entries.enumerated()), id: \.element.id) { idx, e in
                    entryRow(e, isLast: idx == entries.count - 1)
                }
            }
            .padding(.top, 18)
        }
    }

    private func entryRow(_ e: MaintenanceEntry, isLast: Bool) -> some View {
        let shopShort = e.shop
            .split(separator: ",").first.map(String.init)?
            .split(separator: "—").first.map(String.init)?
            .trimmingCharacters(in: .whitespaces) ?? e.shop

        return HStack(alignment: .top, spacing: 12) {
            VStack(alignment: .leading, spacing: 0) {
                Text(Fmt.dayOfMonth(e.date))
                    .font(CarbonTheme.display(24, .semibold))
                    .foregroundStyle(CarbonTheme.text)
                    .monospacedDigit()
                CarbonLabel("\(Fmt.monthAbbr(e.date)) \(Fmt.yearShort(e.date))")
                    .padding(.top, 4)
            }
            .frame(width: 48, alignment: .leading)

            Rectangle().fill(CarbonTheme.line).frame(width: 1)

            VStack(alignment: .leading, spacing: 0) {
                HStack(alignment: .firstTextBaseline) {
                    Text(e.service.uppercased())
                        .font(CarbonTheme.display(18, .semibold))
                        .tracking(0.4)
                        .lineLimit(1)
                        .foregroundStyle(CarbonTheme.text)
                    Spacer(minLength: 8)
                    Text(Fmt.money(e.cost))
                        .font(CarbonTheme.display(18, .semibold))
                        .foregroundStyle(CarbonTheme.amber)
                        .monospacedDigit()
                }
                CarbonLabel({
                    let prefix = carId == nil ? "\(SampleData.car(e.carId).make) \(SampleData.car(e.carId).model) · " : ""
                    return "\(prefix)\(Fmt.mileage(e.mileage)) mi · \(e.category)"
                }())
                .padding(.top, 4)

                HStack(spacing: 6) {
                    if e.receipt { CarbonChip("RCPT") }
                    CarbonChip(shopShort)
                }
                .padding(.top, 8)
            }
            .frame(maxWidth: .infinity, alignment: .leading)
        }
        .padding(.horizontal, 18)
        .padding(.vertical, 14)
        .overlay(alignment: .top) {
            Rectangle().fill(CarbonTheme.line).frame(height: 1)
        }
        .overlay(alignment: .bottom) {
            if isLast {
                Rectangle().fill(CarbonTheme.line).frame(height: 1)
            }
        }
    }
}
