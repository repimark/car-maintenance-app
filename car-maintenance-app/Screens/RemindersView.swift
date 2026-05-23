import SwiftUI

struct RemindersView: View {
    let router: Router

    private var overdue: Int {
        SampleData.allReminders.filter { $0.urgency == .overdue }.count
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            CarbonTopBar(onBack: { router.back() }) {
                if overdue > 0 {
                    CarbonChip("\(overdue) OVERDUE", tone: .overdue)
                }
            }

            VStack(alignment: .leading, spacing: 0) {
                CarbonLabel("Predicted schedule").padding(.bottom, 8)
                (
                    Text("UP ").foregroundStyle(CarbonTheme.text) +
                    Text("NEXT").foregroundStyle(CarbonTheme.amber)
                )
                .font(CarbonTheme.display(44, .semibold))
                .tracking(0.5)
            }
            .padding(.horizontal, 18)
            .padding(.top, 18)

            VStack(spacing: 0) {
                ForEach(Array(SampleData.allReminders.enumerated()), id: \.element.id) { idx, r in
                    reminderRow(r, isLast: idx == SampleData.allReminders.count - 1)
                }
            }
            .padding(.top, 22)
        }
    }

    private func reminderRow(_ r: Reminder, isLast: Bool) -> some View {
        let car = SampleData.car(r.carId)
        let dot: Color = {
            switch r.urgency {
            case .overdue: return CarbonTheme.red
            case .soon:    return CarbonTheme.amber
            default:       return CarbonTheme.textDim
            }
        }()

        return HStack(alignment: .top, spacing: 12) {
            Circle()
                .fill(dot)
                .frame(width: 8, height: 8)
                .shadow(color: r.urgency != .planned ? dot.opacity(0.8) : .clear, radius: 4)
                .padding(.top, 8)
                .frame(width: 10, alignment: .leading)

            VStack(alignment: .leading, spacing: 0) {
                CarbonLabel("\(car.year) \(car.make) \(car.model)")
                Text(r.kind.uppercased())
                    .font(CarbonTheme.display(20, .semibold))
                    .tracking(0.3)
                    .foregroundStyle(CarbonTheme.text)
                    .padding(.top, 3)

                HStack(alignment: .firstTextBaseline, spacing: 8) {
                    CarbonChip(r.dueLabel, tone: tone(for: r.urgency))
                    CarbonLabel("est \(Fmt.money(r.est))")
                }
                .padding(.top, 6)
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

    private func tone(for urgency: Urgency) -> ChipTone {
        switch urgency {
        case .overdue: return .overdue
        case .soon:    return .soon
        case .planned: return .planned
        case .ok:      return .ok
        }
    }
}
