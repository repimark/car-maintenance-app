import SwiftUI

struct AddEntryView: View {
    let router: Router

    @State private var carId: String = "m3"
    @State private var category: String = "Fluids"
    @State private var service: String = "Oil & filter"
    @State private var mileage: String = "24820"
    @State private var cost: String = "184.20"
    @State private var shop: String = "DIY — home garage"
    @State private var dateText: String = "18 / 05 / 2026"

    private let categories = ["Fluids","Brakes","Tires","Engine","Electrical","Inspection"]
    private let sampleParts = ["Motul 8100 5W-30 (7 qt)", "Mahle OC1284 filter"]

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            CarbonTopBar(onBack: { router.back() }) {
                CarbonChip("DRAFT", tone: .accent)
            }

            VStack(alignment: .leading, spacing: 0) {
                CarbonLabel("New entry").padding(.bottom, 6)
                (
                    Text("LOG ").foregroundStyle(CarbonTheme.text) +
                    Text("SERVICE").foregroundStyle(CarbonTheme.amber)
                )
                .font(CarbonTheme.display(44, .semibold))
                .tracking(0.5)
            }
            .padding(.horizontal, 18)
            .padding(.top, 18)

            // Vehicle chips
            VStack(alignment: .leading, spacing: 8) {
                CarbonLabel("Vehicle")
                ScrollView(.horizontal, showsIndicators: false) {
                    HStack(spacing: 6) {
                        ForEach(SampleData.garage) { c in
                            chipButton(label: c.model, active: carId == c.id) {
                                carId = c.id
                            }
                        }
                    }
                }
            }
            .padding(.horizontal, 18)
            .padding(.top, 22)

            CarbonField(label: "Date", value: $dateText, mono: true, editable: false)

            CarbonField(label: "Odometer", value: $mileage,
                        unit: "MI", mono: true, big: true, amber: true,
                        keyboard: .numberPad)

            // Category grid
            VStack(alignment: .leading, spacing: 8) {
                CarbonLabel("Category")
                LazyVGrid(columns: Array(repeating: GridItem(.flexible(), spacing: 4), count: 3),
                          spacing: 4) {
                    ForEach(categories, id: \.self) { c in
                        Button { category = c } label: {
                            Text(c.uppercased())
                                .font(CarbonTheme.mono(9.5, .medium))
                                .tracking(0.2)
                                .foregroundStyle(category == c ? CarbonTheme.amber : CarbonTheme.textDim)
                                .frame(maxWidth: .infinity, minHeight: 30)
                                .padding(.vertical, 6)
                                .background(category == c ? CarbonTheme.amberDim : .clear)
                                .overlay(Rectangle().stroke(category == c ? CarbonTheme.amber : CarbonTheme.lineHi, lineWidth: 1))
                        }
                        .buttonStyle(.plain)
                    }
                }
            }
            .padding(.horizontal, 18)
            .padding(.top, 6)
            .padding(.bottom, 16)

            CarbonField(label: "Service", value: $service)
            CarbonField(label: "Cost", value: $cost, prefix: "$",
                        mono: true, big: true, amber: true,
                        keyboard: .decimalPad)
            CarbonField(label: "Shop / mechanic", value: $shop)

            // Parts list
            VStack(alignment: .leading, spacing: 8) {
                CarbonLabel("Parts · \(sampleParts.count)")
                VStack(spacing: 0) {
                    ForEach(Array(sampleParts.enumerated()), id: \.offset) { i, p in
                        HStack(spacing: 8) {
                            Text(String(format: "%02d.", i + 1))
                                .font(CarbonTheme.mono(9))
                                .foregroundStyle(CarbonTheme.textDimr)
                                .frame(width: 20, alignment: .leading)
                                .monospacedDigit()
                            Text(p)
                                .font(CarbonTheme.sans(12.5))
                                .foregroundStyle(CarbonTheme.text)
                                .frame(maxWidth: .infinity, alignment: .leading)
                        }
                        .padding(.horizontal, 14)
                        .padding(.vertical, 11)
                        .overlay(alignment: .top) {
                            if i > 0 {
                                Rectangle().fill(CarbonTheme.line).frame(height: 1)
                            }
                        }
                    }
                    Button { } label: {
                        Text("＋ ADD PART")
                            .font(CarbonTheme.mono(10, .semibold))
                            .tracking(0.22)
                            .foregroundStyle(CarbonTheme.amber)
                            .frame(maxWidth: .infinity, alignment: .leading)
                            .padding(.horizontal, 14)
                            .padding(.vertical, 11)
                            .overlay(alignment: .top) {
                                Rectangle().fill(CarbonTheme.line).frame(height: 1)
                            }
                    }
                    .buttonStyle(.plain)
                }
                .overlay(Rectangle().stroke(CarbonTheme.line, lineWidth: 1))
            }
            .padding(.horizontal, 18)
            .padding(.top, 6)
            .padding(.bottom, 16)

            // Notes
            VStack(alignment: .leading, spacing: 8) {
                CarbonLabel("Notes")
                HStack(alignment: .top, spacing: 2) {
                    Text("Drained warm. No metal on magnetic plug. Reset SIA via OBD2.")
                        .font(CarbonTheme.sans(12.5))
                        .lineSpacing(4)
                        .foregroundStyle(CarbonTheme.text)
                        .frame(maxWidth: .infinity, alignment: .leading)
                    BlinkingCursor()
                }
                .padding(.horizontal, 14)
                .padding(.vertical, 12)
                .frame(minHeight: 60, alignment: .topLeading)
                .overlay(Rectangle().stroke(CarbonTheme.line, lineWidth: 1))
            }
            .padding(.horizontal, 18)
            .padding(.top, 6)
            .padding(.bottom, 16)

            // Save
            Button {
                router.back()
            } label: {
                Text("COMMIT · \(Fmt.money(Double(cost) ?? 0, decimals: 2))")
                    .font(CarbonTheme.display(16, .bold))
                    .tracking(0.8)
                    .foregroundStyle(.black)
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 16)
                    .background(CarbonTheme.amber)
                    .shadow(color: CarbonTheme.amber.opacity(0.4), radius: 12)
            }
            .buttonStyle(.plain)
            .padding(.horizontal, 18)
            .padding(.top, 6)
        }
    }

    private func chipButton(label: String, active: Bool, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            Text(label.uppercased())
                .font(CarbonTheme.display(13, .semibold))
                .tracking(0.4)
                .foregroundStyle(active ? .black : CarbonTheme.text)
                .padding(.horizontal, 14)
                .padding(.vertical, 10)
                .background(active ? CarbonTheme.amber : .clear)
                .overlay(Rectangle().stroke(active ? CarbonTheme.amber : CarbonTheme.lineHi, lineWidth: 1))
        }
        .buttonStyle(.plain)
    }
}

private struct BlinkingCursor: View {
    @State private var on = true
    var body: some View {
        Rectangle()
            .fill(CarbonTheme.amber)
            .frame(width: 2, height: 14)
            .shadow(color: CarbonTheme.amber, radius: 4)
            .opacity(on ? 1 : 0)
            .onAppear {
                withAnimation(.easeInOut(duration: 0.5).repeatForever()) {
                    on.toggle()
                }
            }
    }
}
