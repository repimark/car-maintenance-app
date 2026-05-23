import SwiftUI

struct PartsView: View {
    let carId: String
    let router: Router

    private var car: Car { SampleData.car(carId) }
    private var parts: [Part] { SampleData.parts(for: carId) }

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            CarbonTopBar(onBack: { router.back() })

            VStack(alignment: .leading, spacing: 0) {
                CarbonLabel("\(car.make) \(car.model)").padding(.bottom, 8)
                (
                    Text("PARTS ").foregroundStyle(CarbonTheme.text) +
                    Text("CATALOG").foregroundStyle(CarbonTheme.amber)
                )
                .font(CarbonTheme.display(44, .semibold))
                .tracking(0.5)
            }
            .padding(.horizontal, 18)
            .padding(.top, 18)

            VStack(spacing: 0) {
                ForEach(Array(parts.enumerated()), id: \.element.id) { idx, p in
                    partRow(p, index: idx, isLast: idx == parts.count - 1)
                }
            }
            .padding(.top, 22)
        }
    }

    private func partRow(_ p: Part, index: Int, isLast: Bool) -> some View {
        let lifeColor: Color = {
            if p.remaining < 0.3 { return CarbonTheme.red }
            if p.remaining < 0.6 { return CarbonTheme.amber }
            return CarbonTheme.green
        }()

        return VStack(alignment: .leading, spacing: 0) {
            HStack(alignment: .firstTextBaseline) {
                CarbonLabel("№ \(String(format: "%02d", index + 1))")
                Spacer()
                CarbonLabel("\(Int(p.remaining * 100))% LIFE", color: lifeColor)
            }
            .padding(.bottom, 4)

            Text(p.name.uppercased())
                .font(CarbonTheme.display(20, .semibold))
                .tracking(0.3)
                .foregroundStyle(CarbonTheme.text)

            CarbonLabel("\(p.oem) · \(Fmt.date(p.installed, .mono)) · \(Fmt.mileage(p.mileage)) mi")
                .padding(.top, 5)

            CarbonProgressBar(
                fraction: p.remaining,
                color: lifeColor,
                glow: p.remaining < 0.6
            )
            .padding(.top, 10)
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
