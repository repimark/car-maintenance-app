import SwiftUI

struct AddFuelView: View {
    let carId: String?
    let router: Router

    @State private var thisCar: String
    @State private var mileage: String
    @State private var gallons: String = "15.42"
    @State private var ppg: String = "5.49"
    @State private var grade: String = "93"
    @State private var full: Bool = true
    @State private var station: String = "Shell · Pasadena"

    private let grades = ["87", "89", "91", "93"]

    init(carId: String?, router: Router) {
        self.carId = carId
        self.router = router
        let initial = carId ?? "m3"
        _thisCar = State(initialValue: initial)
        _mileage = State(initialValue: String(SampleData.car(initial).mileage))
    }

    private var cost: Double {
        (Double(gallons) ?? 0) * (Double(ppg) ?? 0)
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            CarbonTopBar(onBack: { router.back() }) {
                CarbonChip("DRAFT", tone: .accent)
            }

            VStack(alignment: .leading, spacing: 0) {
                CarbonLabel("New fill").padding(.bottom, 6)
                (
                    Text("LOG ").foregroundStyle(CarbonTheme.text) +
                    Text("FUEL").foregroundStyle(CarbonTheme.amber)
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
                            Button {
                                thisCar = c.id
                                mileage = String(c.mileage)
                            } label: {
                                Text(c.model.uppercased())
                                    .font(CarbonTheme.display(13, .semibold))
                                    .tracking(0.4)
                                    .foregroundStyle(thisCar == c.id ? .black : CarbonTheme.text)
                                    .padding(.horizontal, 14)
                                    .padding(.vertical, 10)
                                    .background(thisCar == c.id ? CarbonTheme.amber : .clear)
                                    .overlay(Rectangle().stroke(
                                        thisCar == c.id ? CarbonTheme.amber : CarbonTheme.lineHi,
                                        lineWidth: 1))
                            }
                            .buttonStyle(.plain)
                        }
                    }
                }
            }
            .padding(.horizontal, 18)
            .padding(.top, 22)

            CarbonField(label: "Odometer", value: $mileage,
                        unit: "MI", mono: true, big: true, amber: true,
                        keyboard: .numberPad)

            // Gallons + price/gal side by side
            HStack(spacing: 12) {
                VStack(alignment: .leading, spacing: 5) {
                    CarbonLabel("Gallons")
                    TextField("", text: $gallons)
                        .textFieldStyle(.plain)
                        .keyboardType(.decimalPad)
                        .font(CarbonTheme.display(30, .semibold))
                        .tracking(0.2)
                        .foregroundStyle(CarbonTheme.amber)
                        .monospacedDigit()
                        .tint(CarbonTheme.amber)
                        .padding(.vertical, 4)
                        .overlay(alignment: .bottom) {
                            Rectangle().fill(CarbonTheme.amber).frame(height: 1)
                        }
                        .shadow(color: CarbonTheme.amber.opacity(0.15), radius: 12, y: 1)
                }

                VStack(alignment: .leading, spacing: 5) {
                    CarbonLabel("Price / gal")
                    HStack(alignment: .firstTextBaseline, spacing: 2) {
                        Text("$")
                            .font(CarbonTheme.display(30, .semibold))
                            .foregroundStyle(CarbonTheme.amber)
                        TextField("", text: $ppg)
                            .textFieldStyle(.plain)
                            .keyboardType(.decimalPad)
                            .font(CarbonTheme.display(30, .semibold))
                            .tracking(0.2)
                            .foregroundStyle(CarbonTheme.amber)
                            .monospacedDigit()
                            .tint(CarbonTheme.amber)
                    }
                    .padding(.vertical, 4)
                    .overlay(alignment: .bottom) {
                        Rectangle().fill(CarbonTheme.amber).frame(height: 1)
                    }
                    .shadow(color: CarbonTheme.amber.opacity(0.15), radius: 12, y: 1)
                }
            }
            .padding(.horizontal, 18)
            .padding(.top, 6)
            .padding(.bottom, 14)

            // Total preview
            HStack {
                CarbonLabel("Total", color: CarbonTheme.amber)
                Spacer()
                Text(String(format: "$%.2f", cost))
                    .font(CarbonTheme.display(26, .semibold))
                    .foregroundStyle(CarbonTheme.amber)
                    .monospacedDigit()
                    .shadow(color: CarbonTheme.amber.opacity(0.5), radius: 14)
            }
            .padding(.horizontal, 16)
            .padding(.vertical, 12)
            .background(CarbonTheme.amberSoft)
            .overlay(Rectangle().stroke(CarbonTheme.amber, lineWidth: 1))
            .padding(.horizontal, 18)
            .padding(.bottom, 14)

            // Grade
            VStack(alignment: .leading, spacing: 8) {
                CarbonLabel("Grade")
                LazyVGrid(columns: Array(repeating: GridItem(.flexible(), spacing: 6), count: 4),
                          spacing: 6) {
                    ForEach(grades, id: \.self) { g in
                        Button { grade = g } label: {
                            HStack(spacing: 1) {
                                Text(g).font(CarbonTheme.mono(11, .semibold))
                                Text("oct")
                                    .font(CarbonTheme.mono(11, .regular))
                                    .foregroundStyle(CarbonTheme.textDimr)
                            }
                            .tracking(0.18)
                            .foregroundStyle(grade == g ? CarbonTheme.amber : CarbonTheme.textDim)
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, 10)
                            .background(grade == g ? CarbonTheme.amberDim : .clear)
                            .overlay(Rectangle().stroke(grade == g ? CarbonTheme.amber : CarbonTheme.lineHi, lineWidth: 1))
                        }
                        .buttonStyle(.plain)
                    }
                }
            }
            .padding(.horizontal, 18)
            .padding(.bottom, 14)

            // Full toggle
            HStack {
                VStack(alignment: .leading, spacing: 2) {
                    Text("FILLED TO FULL")
                        .font(CarbonTheme.display(14, .semibold))
                        .tracking(0.3)
                        .foregroundStyle(CarbonTheme.text)
                    CarbonLabel("Required for MPG calc")
                }
                Spacer()
                Button { full.toggle() } label: {
                    ZStack(alignment: full ? .trailing : .leading) {
                        Rectangle()
                            .fill(full ? CarbonTheme.amber : CarbonTheme.lineHi)
                            .frame(width: 44, height: 24)
                            .shadow(color: full ? CarbonTheme.amber.opacity(0.5) : .clear, radius: 12)
                        Rectangle()
                            .fill(full ? Color.black : Color.white)
                            .frame(width: 20, height: 20)
                            .padding(.horizontal, 2)
                    }
                }
                .buttonStyle(.plain)
                .animation(.easeInOut(duration: 0.15), value: full)
            }
            .padding(14)
            .overlay(Rectangle().stroke(CarbonTheme.line, lineWidth: 1))
            .padding(.horizontal, 18)
            .padding(.bottom, 14)

            CarbonField(label: "Station", value: $station)

            // Save
            Button {
                router.back()
            } label: {
                Text(String(format: "COMMIT FILL · $%.2f", cost))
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
}
