import SwiftUI

struct AnalyticsView: View {
    let router: Router

    private var total: Double {
        SampleData.spendByCategory.reduce(0) { $0 + $1.amount }
    }
    private var maxMonth: Double {
        SampleData.spendByMonth.map { $0.v }.max() ?? 1
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            CarbonTopBar(onBack: { router.back() })

            VStack(alignment: .leading, spacing: 0) {
                CarbonLabel("Last 12 months").padding(.bottom, 8)
                (
                    Text("SPEND ").foregroundStyle(CarbonTheme.text) +
                    Text("REPORT").foregroundStyle(CarbonTheme.amber)
                )
                .font(CarbonTheme.display(44, .semibold))
                .tracking(0.5)
            }
            .padding(.horizontal, 18)
            .padding(.top, 18)

            // Total
            VStack(alignment: .leading, spacing: 0) {
                CarbonLabel("Total recorded", color: CarbonTheme.amber)
                    .padding(.bottom, 6)
                Text("$\(Int(total).formatted(.number.locale(Locale(identifier: "en_US"))))")
                    .font(CarbonTheme.display(84, .semibold))
                    .tracking(-2)
                    .foregroundStyle(CarbonTheme.amber)
                    .monospacedDigit()
                    .lineLimit(1)
                    .minimumScaleFactor(0.6)
                    .shadow(color: CarbonTheme.amber.opacity(0.4), radius: 30)

                HStack(alignment: .firstTextBaseline) {
                    CarbonLabel("\(SampleData.allEntries.count) entries · 3 vehicles")
                    Spacer()
                    CarbonChip("▲ 8% YoY", tone: .ok)
                }
                .padding(.top, 14)
            }
            .padding(.horizontal, 18)
            .padding(.top, 24)
            .padding(.bottom, 18)
            .frame(maxWidth: .infinity, alignment: .leading)
            .background(CarbonTheme.amberSoft)
            .overlay(Rectangle().stroke(CarbonTheme.amber, lineWidth: 1))
            .padding(.horizontal, 18)
            .padding(.top, 24)

            // Bar chart
            VStack(alignment: .leading, spacing: 12) {
                CarbonLabel("Monthly cadence")
                MonthlyBarChart(months: SampleData.spendByMonth, maxV: maxMonth)
                    .frame(height: 130)
            }
            .padding(.horizontal, 18)
            .padding(.top, 24)

            // Category list
            VStack(alignment: .leading, spacing: 0) {
                CarbonLabel("By category").padding(.bottom, 12)
                ForEach(Array(SampleData.spendByCategory.enumerated()), id: \.element.id) { idx, c in
                    categoryRow(c, isLast: idx == SampleData.spendByCategory.count - 1)
                }
            }
            .padding(.horizontal, 18)
            .padding(.top, 22)
        }
    }

    private func categoryRow(_ c: SpendCategory, isLast: Bool) -> some View {
        let pct = (c.amount / total) * 100
        return VStack(alignment: .leading, spacing: 0) {
            HStack(alignment: .firstTextBaseline) {
                HStack(spacing: 8) {
                    Rectangle().fill(Color(hex: c.colorHex)).frame(width: 8, height: 8)
                    Text(c.name.uppercased())
                        .font(CarbonTheme.display(16, .semibold))
                        .tracking(0.3)
                        .foregroundStyle(CarbonTheme.text)
                }
                Spacer()
                HStack(alignment: .lastTextBaseline, spacing: 10) {
                    CarbonLabel(String(format: "%.1f%%", pct))
                    Text(Fmt.money(c.amount))
                        .font(CarbonTheme.display(17, .semibold))
                        .foregroundStyle(CarbonTheme.amber)
                        .monospacedDigit()
                }
            }
            .padding(.bottom, 6)

            CarbonProgressBar(
                fraction: pct / 100,
                color: Color(hex: c.colorHex),
                glow: true
            )
        }
        .padding(.vertical, 12)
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

private struct MonthlyBarChart: View {
    let months: [SpendMonth]
    let maxV: Double

    var body: some View {
        GeometryReader { geo in
            let count = max(1, months.count)
            let barW: CGFloat = 18
            let gap: CGFloat = 10
            let totalW = CGFloat(count) * (barW + gap)
            let scaleX = totalW > geo.size.width ? geo.size.width / totalW : 1
            let chartH: CGFloat = 84
            let baseY = chartH + 24

            ZStack(alignment: .topLeading) {
                // Gridlines
                ForEach(Array([0.0, 0.5, 1.0].enumerated()), id: \.offset) { _, p in
                    Path { path in
                        let y = baseY - 86 * p
                        path.move(to: CGPoint(x: 0, y: y))
                        path.addLine(to: CGPoint(x: geo.size.width, y: y))
                    }
                    .stroke(CarbonTheme.line, style: StrokeStyle(lineWidth: 0.4, dash: [2, 4]))
                }

                // Baseline (amber)
                Path { path in
                    path.move(to: CGPoint(x: 0, y: baseY))
                    path.addLine(to: CGPoint(x: geo.size.width, y: baseY))
                }
                .stroke(CarbonTheme.amber, lineWidth: 0.6)

                // Bars
                ForEach(Array(months.enumerated()), id: \.element.id) { i, m in
                    let h: CGFloat = m.v > 0 ? CGFloat(m.v / maxV) * chartH : 0
                    let isMax = m.v == maxV && m.v > 0
                    let x = (CGFloat(i) * (barW + gap) + 2) * scaleX
                    let w = barW * scaleX

                    Rectangle()
                        .fill(isMax
                              ? LinearGradient(
                                    colors: [CarbonTheme.amber, CarbonTheme.amber.opacity(0.35)],
                                    startPoint: .top, endPoint: .bottom)
                              : LinearGradient(
                                    colors: [Color.white.opacity(0.18), Color.white.opacity(0.18)],
                                    startPoint: .top, endPoint: .bottom)
                        )
                        .frame(width: w, height: h)
                        .shadow(color: isMax ? CarbonTheme.amber.opacity(0.5) : .clear, radius: 6)
                        .offset(x: x, y: baseY - h)

                    Text(m.m.uppercased())
                        .font(CarbonTheme.mono(8.5))
                        .tracking(0.5)
                        .foregroundStyle(CarbonTheme.textDim)
                        .frame(width: w, alignment: .center)
                        .offset(x: x, y: baseY + 4)
                }
            }
        }
    }
}
