import SwiftUI

struct FuelLogView: View {
    let carId: String
    let router: Router

    private var car: Car { SampleData.car(carId) }
    private var stats: FuelStats { SampleData.fuelStats(for: carId) }
    private var series: [DecoratedFill] {
        Array(stats.fills.reversed()).filter { $0.mpg != nil }   // oldest first, MPG only
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            CarbonTopBar(onBack: { router.back() }) {
                Button { router.showAddFuel() } label: {
                    Text("＋")
                        .font(.system(size: 18, weight: .regular))
                        .foregroundStyle(CarbonTheme.amber)
                        .frame(width: 34, height: 34)
                        .overlay(Rectangle().stroke(CarbonTheme.amber, lineWidth: 1))
                }
                .buttonStyle(.plain)
            }

            VStack(alignment: .leading, spacing: 0) {
                CarbonLabel("\(car.make) \(car.model)").padding(.bottom, 8)
                (
                    Text("FUEL ").foregroundStyle(CarbonTheme.text) +
                    Text("LOG").foregroundStyle(CarbonTheme.amber)
                )
                .font(CarbonTheme.display(44, .semibold))
                .tracking(0.5)
            }
            .padding(.horizontal, 18)
            .padding(.top, 18)

            // MPG hero card
            mpgHero
                .padding(.horizontal, 18)
                .padding(.top, 24)

            // Trend chart
            VStack(alignment: .leading, spacing: 12) {
                CarbonLabel("Trend · per fill")
                if !series.isEmpty {
                    MPGTrendChart(series: series.compactMap { d in d.mpg.map { ($0, d.id) } })
                        .frame(height: 118)
                } else {
                    Text("Not enough data")
                        .font(CarbonTheme.mono(10))
                        .foregroundStyle(CarbonTheme.textDimr)
                }
            }
            .padding(.horizontal, 18)
            .padding(.top, 22)

            // Fills list
            VStack(alignment: .leading, spacing: 0) {
                CarbonLabel("Fills · \(stats.fills.count) logged")
                    .padding(.horizontal, 18)
                    .padding(.top, 22)

                VStack(spacing: 0) {
                    ForEach(Array(stats.fills.enumerated()), id: \.element.id) { idx, f in
                        fillRow(f, isLast: idx == stats.fills.count - 1)
                    }
                }
                .padding(.top, 12)
            }
        }
    }

    private var mpgHero: some View {
        VStack(alignment: .leading, spacing: 0) {
            CarbonLabel("Average consumption", color: CarbonTheme.amber)
                .padding(.bottom, 6)
            HStack(alignment: .lastTextBaseline, spacing: 8) {
                Text(Fmt.mpg(stats.avgMpg))
                    .font(CarbonTheme.display(84, .semibold))
                    .tracking(-2)
                    .foregroundStyle(CarbonTheme.amber)
                    .monospacedDigit()
                    .shadow(color: CarbonTheme.amber.opacity(0.4), radius: 30)
                Text("MPG")
                    .font(CarbonTheme.mono(13))
                    .foregroundStyle(CarbonTheme.textDim)
                    .padding(.bottom, 12)
            }
            .lineLimit(1)

            Rectangle().fill(CarbonTheme.line).frame(height: 1)
                .padding(.top, 14)

            HStack(alignment: .top, spacing: 14) {
                heroStat(label: "$ / mile",
                         value: stats.costPerMile.map { String(format: "$%.3f", $0) } ?? "—")
                heroStat(label: "Gallons",
                         value: String(format: "%.0f", stats.totalGals))
                heroStat(label: "Distance",
                         value: "\(Int((Double(stats.totalMiles) / 1000).rounded()))",
                         suffix: "K")
            }
            .padding(.top, 14)
        }
        .padding(.horizontal, 18)
        .padding(.vertical, 20)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(CarbonTheme.amberSoft)
        .overlay(Rectangle().stroke(CarbonTheme.amber, lineWidth: 1))
    }

    private func heroStat(label: String, value: String, suffix: String? = nil) -> some View {
        VStack(alignment: .leading, spacing: 3) {
            CarbonLabel(label)
            HStack(alignment: .lastTextBaseline, spacing: 0) {
                Text(value)
                    .font(CarbonTheme.display(20, .semibold))
                    .foregroundStyle(CarbonTheme.text)
                    .monospacedDigit()
                if let suffix {
                    Text(suffix)
                        .font(CarbonTheme.display(12, .semibold))
                        .foregroundStyle(CarbonTheme.textDimr)
                }
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }

    private func fillRow(_ d: DecoratedFill, isLast: Bool) -> some View {
        let f = d.fill
        return HStack(alignment: .top, spacing: 12) {
            VStack(alignment: .leading, spacing: 0) {
                Text(Fmt.dayOfMonth(f.date))
                    .font(CarbonTheme.display(22, .semibold))
                    .foregroundStyle(CarbonTheme.text)
                    .monospacedDigit()
                CarbonLabel(Fmt.monthAbbr(f.date)).padding(.top, 4)
            }
            .frame(width: 44, alignment: .leading)

            Rectangle().fill(CarbonTheme.line).frame(width: 1)

            VStack(alignment: .leading, spacing: 0) {
                HStack(alignment: .firstTextBaseline) {
                    (
                        Text(String(format: "%.2f GAL ", f.gallons)).foregroundStyle(CarbonTheme.text) +
                        Text("@ ").foregroundStyle(CarbonTheme.textDim) +
                        Text(String(format: "$%.2f", f.ppg)).foregroundStyle(CarbonTheme.text)
                    )
                    .font(CarbonTheme.display(18, .semibold))
                    .tracking(0.3)
                    .monospacedDigit()
                    .lineLimit(1)

                    Spacer(minLength: 6)

                    Text(Fmt.money(f.gallons * f.ppg, decimals: 2))
                        .font(CarbonTheme.display(18, .semibold))
                        .foregroundStyle(CarbonTheme.amber)
                        .monospacedDigit()
                }
                CarbonLabel("\(f.station) · \(f.grade)oct · \(Fmt.mileage(f.mileage)) mi")
                    .padding(.top, 4)

                HStack(spacing: 6) {
                    if let mpg = d.mpg {
                        CarbonChip(String(format: "%.1f MPG", mpg), tone: .accent)
                    } else {
                        CarbonChip("PARTIAL", tone: .soon)
                    }
                    if !f.full {
                        CarbonChip("NOT FULL")
                    }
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
}

private struct MPGTrendChart: View {
    // (mpg, stable-id)
    let series: [(Double, String)]

    var body: some View {
        let mpgs = series.map { $0.0 }
        let mn = mpgs.min() ?? 0
        let mx = mpgs.max() ?? 1

        return VStack(spacing: 0) {
            Canvas { ctx, size in
                let W = size.width
                let H: CGFloat = 100
                let pad: CGFloat = 8
                let range = max(0.001, mx - mn)
                let n = max(1, series.count - 1)

                func pt(_ i: Int, _ mpg: Double) -> CGPoint {
                    let x = CGFloat(i) / CGFloat(n) * W
                    let y = H - CGFloat((mpg - mn) / range) * (H - 18) - pad
                    return CGPoint(x: x, y: y)
                }

                // Dashed gridlines
                for p in [0.0, 0.5, 1.0] {
                    var grid = Path()
                    let y = (H - 12) * (1 - p) + 6
                    grid.move(to: CGPoint(x: 0, y: y))
                    grid.addLine(to: CGPoint(x: W, y: y))
                    ctx.stroke(grid, with: .color(CarbonTheme.line),
                               style: StrokeStyle(lineWidth: 0.4, dash: [2, 4]))
                }

                guard !series.isEmpty else { return }

                // Filled area beneath line
                var area = Path()
                area.move(to: pt(0, series[0].0))
                for (i, s) in series.enumerated().dropFirst() {
                    area.addLine(to: pt(i, s.0))
                }
                area.addLine(to: CGPoint(x: W, y: H))
                area.addLine(to: CGPoint(x: 0, y: H))
                area.closeSubpath()
                ctx.fill(area, with: .linearGradient(
                    Gradient(colors: [CarbonTheme.amber.opacity(0.35),
                                      CarbonTheme.amber.opacity(0)]),
                    startPoint: CGPoint(x: 0, y: 0),
                    endPoint: CGPoint(x: 0, y: H)
                ))

                // Glowing line — draw twice (wide blur then crisp)
                var line = Path()
                line.move(to: pt(0, series[0].0))
                for (i, s) in series.enumerated().dropFirst() {
                    line.addLine(to: pt(i, s.0))
                }
                var glow = ctx
                glow.addFilter(.blur(radius: 3))
                glow.stroke(line, with: .color(CarbonTheme.amber.opacity(0.6)),
                            style: StrokeStyle(lineWidth: 2.5, lineCap: .round, lineJoin: .round))
                ctx.stroke(line, with: .color(CarbonTheme.amber),
                           style: StrokeStyle(lineWidth: 1.5, lineCap: .round, lineJoin: .round))

                // Points (ring on bg)
                for (i, s) in series.enumerated() {
                    let p = pt(i, s.0)
                    let r: CGFloat = 2.2
                    let rect = CGRect(x: p.x - r, y: p.y - r, width: r * 2, height: r * 2)
                    ctx.fill(Path(ellipseIn: rect), with: .color(CarbonTheme.bg))
                    ctx.stroke(Path(ellipseIn: rect), with: .color(CarbonTheme.amber), lineWidth: 1.2)
                }
            }
            .frame(height: 100)

            HStack {
                Text(String(format: "%.1f MPG", mn))
                    .font(CarbonTheme.mono(9))
                    .tracking(0.5)
                    .foregroundStyle(CarbonTheme.textDimr)
                Spacer()
                Text(String(format: "%.1f MPG", mx))
                    .font(CarbonTheme.mono(9))
                    .tracking(0.5)
                    .foregroundStyle(CarbonTheme.textDimr)
            }
            .padding(.top, 4)
        }
    }
}
