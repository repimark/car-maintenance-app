import SwiftUI

struct GarageView: View {
    let router: Router

    private var totalSpend: Double {
        SampleData.spendByCategory.reduce(0) { $0 + $1.amount }
    }
    private var overdue: Int {
        SampleData.allReminders.filter { $0.urgency == .overdue }.count
    }
    private var soon: Int {
        SampleData.allReminders.filter { $0.urgency == .soon }.count
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            CarbonTopBar {
                Button {
                    router.showAdd()
                } label: {
                    Text("＋")
                        .font(.system(size: 18, weight: .regular))
                        .foregroundStyle(CarbonTheme.amber)
                        .frame(width: 34, height: 34)
                        .overlay(Rectangle().stroke(CarbonTheme.amber, lineWidth: 1))
                        .contentShape(Rectangle())
                }
                .buttonStyle(.plain)
            }

            // Logo
            HStack { Spacer(); CarbonLogo(); Spacer() }
                .padding(.top, 18)
                .padding(.horizontal, 18)

            Rectangle().fill(CarbonTheme.line).frame(height: 1)
                .padding(.horizontal, 18)
                .padding(.top, 12)

            // Hero: vehicle count + status line
            VStack(alignment: .leading, spacing: 0) {
                CarbonLabel("Garage status · live")
                    .padding(.bottom, 4)
                HStack(alignment: .lastTextBaseline, spacing: 6) {
                    Text("03")
                        .font(CarbonTheme.display(100, .semibold))
                        .tracking(-3)
                        .foregroundStyle(CarbonTheme.text)
                        .monospacedDigit()
                    Text("VEHICLES")
                        .font(CarbonTheme.mono(12))
                        .foregroundStyle(CarbonTheme.textDim)
                        .padding(.bottom, 14)
                }
                .lineLimit(1)

                CarbonAccentLine().padding(.top, 6)

                HStack {
                    Text("17:23 · PASADENA")
                        .font(CarbonTheme.mono(10))
                        .foregroundStyle(CarbonTheme.textDim)
                    Spacer()
                    Text(overdue > 0 ? "● \(overdue) OVERDUE" : "● ALL CLEAR")
                        .font(CarbonTheme.mono(10))
                        .foregroundStyle(overdue > 0 ? CarbonTheme.red : CarbonTheme.green)
                }
                .padding(.top, 10)
            }
            .padding(.horizontal, 18)
            .padding(.top, 20)

            // Car list
            VStack(spacing: 0) {
                ForEach(Array(SampleData.garage.enumerated()), id: \.element.id) { idx, car in
                    Button { router.openCar(car.id) } label: {
                        carRow(index: idx, car: car)
                    }
                    .buttonStyle(.plain)
                }
            }
            .padding(.top, 24)

            // Quick tiles
            HStack(spacing: 10) {
                tile(label: "Up next", value: "\(SampleData.allReminders.count)",
                     color: CarbonTheme.text,
                     sub: "\(overdue) overdue · \(soon) soon",
                     subColor: overdue > 0 ? CarbonTheme.red : CarbonTheme.textDim) {
                    router.showReminders()
                }

                tile(label: "YTD spend",
                     value: String(format: "$%.1fK", totalSpend / 1000),
                     color: CarbonTheme.amber,
                     sub: "3 vehicles · 12 mo",
                     subColor: CarbonTheme.textDim) {
                    router.showAnalytics()
                }
            }
            .padding(.horizontal, 18)
            .padding(.top, 20)
        }
    }

    private func carRow(index: Int, car: Car) -> some View {
        let progress: Double = {
            switch car.nextService.urgency {
            case .overdue: return 1.02
            case .soon:    return 0.88
            default:       return 0.32
            }
        }()
        let barColor: Color = {
            switch car.nextService.urgency {
            case .overdue: return CarbonTheme.red
            case .soon:    return CarbonTheme.amber
            default:       return CarbonTheme.text
            }
        }()
        let chipText: String = {
            switch car.nextService.urgency {
            case .overdue: return "OVERDUE"
            case .soon:    return "DUE SOON"
            default:       return "OK"
            }
        }()

        return VStack(alignment: .leading, spacing: 0) {
            HStack(alignment: .firstTextBaseline) {
                CarbonLabel("№ \(String(format: "%02d", index + 1)) · \(car.plate)")
                Spacer(minLength: 8)
                CarbonChip(chipText, tone: chipTone(for: car.nextService.urgency))
            }
            .padding(.bottom, 6)

            HStack(alignment: .bottom, spacing: 10) {
                VStack(alignment: .leading, spacing: 0) {
                    (
                        Text(car.make.uppercased() + " ").foregroundStyle(CarbonTheme.text) +
                        Text(car.model.split(separator: " ").first.map(String.init)?.uppercased() ?? "")
                            .foregroundStyle(CarbonTheme.amber)
                    )
                    .font(CarbonTheme.display(30, .semibold))
                    .tracking(0.5)
                    .lineLimit(1)
                    .truncationMode(.tail)

                    Text("\(car.year) · \(Fmt.mileage(car.mileage)) \(car.mileageUnit.uppercased())")
                        .font(CarbonTheme.mono(10))
                        .tracking(0.18)
                        .foregroundStyle(CarbonTheme.textDim)
                        .padding(.top, 4)
                }

                Spacer(minLength: 8)

                // Big k-mileage
                HStack(alignment: .lastTextBaseline, spacing: 0) {
                    Text("\(Int((Double(car.mileage) / 1000).rounded()))")
                        .font(CarbonTheme.display(30, .medium))
                        .foregroundStyle(CarbonTheme.amber)
                        .monospacedDigit()
                    Text("K")
                        .font(CarbonTheme.display(14, .medium))
                        .foregroundStyle(CarbonTheme.textDimr)
                }
            }

            HStack(spacing: 8) {
                CarbonProgressBar(
                    fraction: min(progress, 1.0),
                    color: barColor,
                    glow: car.nextService.urgency == .soon
                )
                Text(car.nextService.kind.uppercased())
                    .font(CarbonTheme.mono(9))
                    .foregroundStyle(CarbonTheme.textDim)
            }
            .padding(.top, 12)
        }
        .padding(.horizontal, 18)
        .padding(.top, 14)
        .padding(.bottom, 16)
        .frame(maxWidth: .infinity, alignment: .leading)
        .overlay(alignment: .top) {
            Rectangle().fill(CarbonTheme.line).frame(height: 1)
        }
        .overlay(alignment: .bottom) {
            if index == SampleData.garage.count - 1 {
                Rectangle().fill(CarbonTheme.line).frame(height: 1)
            }
        }
        .contentShape(Rectangle())
    }

    private func chipTone(for urgency: Urgency) -> ChipTone {
        switch urgency {
        case .overdue: return .overdue
        case .soon:    return .soon
        case .planned: return .planned
        case .ok:      return .ok
        }
    }

    private func tile(label: String, value: String, color: Color,
                      sub: String, subColor: Color,
                      action: @escaping () -> Void) -> some View {
        Button(action: action) {
            VStack(alignment: .leading, spacing: 6) {
                CarbonLabel(label)
                Text(value)
                    .font(CarbonTheme.display(38, .semibold))
                    .foregroundStyle(color)
                    .monospacedDigit()
                    .lineLimit(1)
                    .minimumScaleFactor(0.6)
                CarbonLabel(sub, color: subColor)
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding(14)
            .overlay(Rectangle().stroke(CarbonTheme.line, lineWidth: 1))
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
    }
}
