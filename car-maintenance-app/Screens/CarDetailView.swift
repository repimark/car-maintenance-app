import SwiftUI

struct CarDetailView: View {
    let carId: String
    let router: Router

    private var car: Car { SampleData.car(carId) }
    private var entries: [MaintenanceEntry] { SampleData.entries(for: carId) }
    private var totalSpent: Double { SampleData.totalSpent(for: carId) }
    private var fuel: FuelStats { SampleData.fuelStats(for: carId) }
    private var carIndex: Int {
        SampleData.garage.firstIndex(where: { $0.id == carId }) ?? 0
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            CarbonTopBar(onBack: { router.back() }) {
                CarbonChip("№ \(String(format: "%02d", carIndex + 1))", tone: .accent)
            }

            // Title block
            VStack(alignment: .leading, spacing: 0) {
                CarbonLabel("\(car.year) · \(car.plate)")
                    .padding(.bottom, 8)
                Text(car.make.uppercased())
                    .font(CarbonTheme.display(44, .semibold))
                    .tracking(0.5)
                    .foregroundStyle(CarbonTheme.text)
                Text(car.model.uppercased())
                    .font(CarbonTheme.display(34, .semibold))
                    .tracking(0.2)
                    .foregroundStyle(CarbonTheme.amber)
                    .padding(.top, 4)
                    .fixedSize(horizontal: false, vertical: true)
            }
            .padding(.horizontal, 18)
            .padding(.top, 18)

            // Odometer cluster
            odometerCard
                .padding(.horizontal, 18)
                .padding(.top, 24)

            // Service warning
            nextServiceBox
                .padding(.horizontal, 18)
                .padding(.top, 14)

            // Fuel cluster
            fuelCluster
                .padding(.top, 22)

            // Recent entries
            recentLog
                .padding(.top, 22)

            // Actions
            HStack(spacing: 10) {
                Button { router.showAdd() } label: {
                    Text("＋ ADD ENTRY")
                        .font(CarbonTheme.display(14, .semibold))
                        .tracking(0.6)
                        .foregroundStyle(.black)
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 14)
                        .background(CarbonTheme.amber)
                        .shadow(color: CarbonTheme.amber.opacity(0.4), radius: 12)
                }
                .buttonStyle(.plain)

                Button { router.showParts() } label: {
                    Text("PARTS ↗")
                        .font(CarbonTheme.display(14, .semibold))
                        .tracking(0.6)
                        .foregroundStyle(CarbonTheme.text)
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 14)
                        .overlay(Rectangle().stroke(CarbonTheme.lineHi, lineWidth: 1))
                }
                .buttonStyle(.plain)
            }
            .padding(.horizontal, 18)
            .padding(.top, 22)
        }
    }

    // MARK: - Odometer card
    private var odometerCard: some View {
        VStack(alignment: .leading, spacing: 0) {
            CarbonLabel("Odometer")
            HStack(alignment: .lastTextBaseline, spacing: 6) {
                Text(Fmt.mileage(car.mileage))
                    .font(CarbonTheme.display(64, .semibold))
                    .tracking(-1)
                    .foregroundStyle(CarbonTheme.amber)
                    .monospacedDigit()
                    .shadow(color: CarbonTheme.amber.opacity(0.35), radius: 20)
                Text(car.mileageUnit.uppercased())
                    .font(CarbonTheme.mono(11))
                    .foregroundStyle(CarbonTheme.textDim)
            }
            .lineLimit(1)
            .padding(.top, 4)

            Rectangle().fill(CarbonTheme.line).frame(height: 1)
                .padding(.top, 10)

            HStack(alignment: .top, spacing: 12) {
                miniStat(label: "Entries", value: "\(entries.count)")
                miniStat(label: "Lifetime", value: Fmt.money(totalSpent))
                miniStat(label: "Service", value: "SOON",
                         color: car.nextService.urgency == .overdue ? CarbonTheme.red : CarbonTheme.amber)
            }
            .padding(.top, 10)
        }
        .padding(.horizontal, 16)
        .padding(.top, 14)
        .padding(.bottom, 12)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(CarbonTheme.surface)
        .overlay(Rectangle().stroke(CarbonTheme.line, lineWidth: 1))
    }

    private func miniStat(label: String, value: String,
                          color: Color = CarbonTheme.text) -> some View {
        VStack(alignment: .leading, spacing: 2) {
            CarbonLabel(label)
            Text(value)
                .font(CarbonTheme.display(22, .medium))
                .foregroundStyle(color)
                .monospacedDigit()
                .lineLimit(1)
                .minimumScaleFactor(0.6)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }

    // MARK: - Next service warning
    private var nextServiceBox: some View {
        let warn = car.nextService.urgency == .overdue ? CarbonTheme.red : CarbonTheme.amber
        return VStack(alignment: .leading, spacing: 0) {
            HStack(spacing: 8) {
                CarbonPulseDot(color: warn)
                CarbonLabel(
                    car.nextService.urgency == .overdue ? "Service overdue" : "Service warning",
                    color: warn
                )
            }
            .padding(.bottom, 8)
            Text(car.nextService.kind.uppercased())
                .font(CarbonTheme.display(26, .semibold))
                .tracking(0.4)
                .foregroundStyle(CarbonTheme.text)
            Text(car.nextService.dueIn.uppercased())
                .font(CarbonTheme.mono(10))
                .foregroundStyle(CarbonTheme.textDim)
                .padding(.top, 4)
        }
        .padding(14)
        .frame(maxWidth: .infinity, alignment: .leading)
        .overlay(Rectangle().stroke(warn, lineWidth: 1))
    }

    // MARK: - Fuel cluster
    private var fuelCluster: some View {
        VStack(alignment: .leading, spacing: 0) {
            HStack(alignment: .firstTextBaseline) {
                CarbonLabel("Fuel · last \(fuel.fills.count) fills")
                Spacer()
                Button { router.showFuel() } label: {
                    Text("FUEL LOG →")
                        .font(CarbonTheme.mono(9, .semibold))
                        .tracking(0.22)
                        .foregroundStyle(CarbonTheme.amber)
                }
                .buttonStyle(.plain)
            }
            .padding(.bottom, 10)

            VStack(alignment: .leading, spacing: 0) {
                HStack(alignment: .bottom, spacing: 16) {
                    VStack(alignment: .leading, spacing: 0) {
                        CarbonLabel("Average")
                        HStack(alignment: .lastTextBaseline, spacing: 4) {
                            Text(Fmt.mpg(fuel.avgMpg))
                                .font(CarbonTheme.display(48, .semibold))
                                .tracking(-1)
                                .foregroundStyle(CarbonTheme.amber)
                                .monospacedDigit()
                                .shadow(color: CarbonTheme.amber.opacity(0.35), radius: 18)
                            Text("MPG")
                                .font(CarbonTheme.mono(11))
                                .foregroundStyle(CarbonTheme.textDim)
                        }
                        .padding(.top, 4)
                    }

                    Rectangle().fill(CarbonTheme.line).frame(width: 1, height: 60)

                    VStack(alignment: .leading, spacing: 0) {
                        CarbonLabel("$ / mile")
                        HStack(alignment: .lastTextBaseline, spacing: 4) {
                            Text(fuel.costPerMile.map { String(format: "$%.3f", $0) } ?? "—")
                                .font(CarbonTheme.display(28, .semibold))
                                .tracking(-0.5)
                                .foregroundStyle(CarbonTheme.text)
                                .monospacedDigit()
                        }
                        .padding(.top, 4)
                        CarbonLabel(String(format: "%.1f gal lifetime", fuel.totalGals))
                            .padding(.top, 4)
                    }
                }

                Rectangle().fill(CarbonTheme.line).frame(height: 1)
                    .padding(.top, 12)

                HStack {
                    if let last = fuel.fills.first {
                        CarbonLabel(String(format: "Last: %.2f gal @ $%.2f",
                                           last.fill.gallons, last.fill.ppg))
                    } else {
                        CarbonLabel("No fills yet")
                    }
                    Spacer()
                    Button { router.showAddFuel() } label: {
                        Text("＋ FILL")
                            .font(CarbonTheme.mono(9, .semibold))
                            .tracking(0.22)
                            .foregroundStyle(CarbonTheme.amber)
                            .padding(.horizontal, 12)
                            .padding(.vertical, 6)
                            .overlay(Rectangle().stroke(CarbonTheme.amber, lineWidth: 1))
                    }
                    .buttonStyle(.plain)
                }
                .padding(.top, 10)
            }
            .padding(.horizontal, 16)
            .padding(.vertical, 14)
            .background(CarbonTheme.surface)
            .overlay(Rectangle().stroke(CarbonTheme.lineHi, lineWidth: 1))
        }
        .padding(.horizontal, 18)
    }

    // MARK: - Recent log
    private var recentLog: some View {
        VStack(alignment: .leading, spacing: 0) {
            HStack(alignment: .firstTextBaseline) {
                CarbonLabel("Service log · last 3")
                Spacer()
                Button { router.showLog() } label: {
                    Text("FULL LOG →")
                        .font(CarbonTheme.mono(9, .semibold))
                        .tracking(0.22)
                        .foregroundStyle(CarbonTheme.amber)
                }
                .buttonStyle(.plain)
            }
            .padding(.bottom, 10)
            .padding(.horizontal, 18)

            VStack(spacing: 0) {
                ForEach(Array(entries.prefix(3).enumerated()), id: \.element.id) { idx, e in
                    HStack(alignment: .top, spacing: 10) {
                        VStack(alignment: .leading, spacing: 0) {
                            Text(Fmt.dayOfMonth(e.date))
                                .font(CarbonTheme.display(18, .semibold))
                                .foregroundStyle(CarbonTheme.text)
                                .monospacedDigit()
                            CarbonLabel(Fmt.monthAbbr(e.date))
                        }
                        .frame(width: 44, alignment: .leading)

                        VStack(alignment: .leading, spacing: 2) {
                            Text(e.service)
                                .font(CarbonTheme.sans(13.5, .medium))
                                .foregroundStyle(CarbonTheme.text)
                                .lineLimit(1)
                            CarbonLabel("\(Fmt.mileage(e.mileage)) mi · \(e.category)")
                        }
                        .frame(maxWidth: .infinity, alignment: .leading)

                        Text(Fmt.money(e.cost))
                            .font(CarbonTheme.display(18, .medium))
                            .foregroundStyle(CarbonTheme.amber)
                            .monospacedDigit()
                    }
                    .padding(.horizontal, 18)
                    .padding(.vertical, 12)
                    .overlay(alignment: .top) {
                        Rectangle().fill(CarbonTheme.line).frame(height: 1)
                    }
                    .overlay(alignment: .bottom) {
                        if idx == min(2, entries.count - 1) {
                            Rectangle().fill(CarbonTheme.line).frame(height: 1)
                        }
                    }
                }
            }
        }
    }
}
